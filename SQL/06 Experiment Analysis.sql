/*
ZIPPTO NIGHT OWL - STEP 7: EXPERIMENT ANALYSIS
Database: ZipptoNightOwl
READ-ONLY SELECT queries.
Experiment denominator: all assigned customers, including customers with zero night orders.
Outcome: night orders from 2026-09-28 onward.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

-- 1. Assignment counts and duplicate/null assignment checks.
SELECT
    experiment_group,
    COUNT_BIG(*) AS assignment_rows,
    COUNT(DISTINCT customer_id) AS distinct_assigned_customers,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_ids
FROM dbo.raw_experiment_assignment
GROUP BY experiment_group
ORDER BY experiment_group;

-- 2. Check whether any customer has more than one assignment row.
SELECT TOP (50)
    customer_id,
    COUNT_BIG(*) AS assignment_rows,
    COUNT(DISTINCT experiment_group) AS distinct_groups
FROM dbo.raw_experiment_assignment
GROUP BY customer_id
HAVING COUNT_BIG(*) > 1
ORDER BY assignment_rows DESC, customer_id;

-- 3. Main experiment readout: assigned users, converters, orders, frequency, AOV and margin.
-- Per-user metrics include zero-order assigned customers.
WITH assignment AS
(
    SELECT customer_id, experiment_group
    FROM dbo.raw_experiment_assignment
    WHERE customer_id IS NOT NULL
),
user_outcomes AS
(
    SELECT
        a.customer_id,
        a.experiment_group,
        COUNT(e.order_id) AS night_orders,
        SUM(e.gmv) AS night_gmv,
        SUM(e.net_revenue) AS night_net_revenue,
        SUM(e.rider_cost_per_order) AS night_rider_cost,
        SUM(e.packaging_cost) AS night_packaging_cost,
        SUM(e.contribution_before_store_cost) AS contribution_before_store_cost
    FROM assignment AS a
    LEFT JOIN dbo.fact_order_economics_since_launch AS e
        ON e.customer_id = a.customer_id
       AND e.hour_band = 'Night'
    GROUP BY a.customer_id, a.experiment_group
),
group_summary AS
(
    SELECT
        experiment_group,
        COUNT_BIG(*) AS assigned_users,
        SUM(CASE WHEN night_orders > 0 THEN 1 ELSE 0 END) AS users_with_night_orders,
        SUM(night_orders) AS total_night_orders,
        SUM(night_gmv) AS total_night_gmv,
        SUM(night_net_revenue) AS total_night_net_revenue,
        SUM(night_rider_cost) AS total_night_rider_cost,
        SUM(night_packaging_cost) AS total_night_packaging_cost,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost,
        AVG(CAST(night_orders AS float)) AS mean_night_orders_per_user,
        VAR(CAST(night_orders AS float)) AS variance_night_orders_per_user
    FROM user_outcomes
    GROUP BY experiment_group
)
SELECT
    experiment_group,
    assigned_users,
    users_with_night_orders,
    CAST(100.0 * users_with_night_orders / NULLIF(assigned_users, 0) AS decimal(10,2))
        AS night_order_conversion_pct,
    total_night_orders,
    CAST(1.0 * total_night_orders / NULLIF(assigned_users, 0) AS decimal(18,4))
        AS night_orders_per_assigned_user,
    CAST(total_night_gmv / NULLIF(total_night_orders, 0) AS decimal(18,2))
        AS night_aov,
    total_night_net_revenue,
    total_night_rider_cost,
    total_night_packaging_cost,
    contribution_before_store_cost,
    CAST(mean_night_orders_per_user AS decimal(18,6)) AS mean_orders_per_user,
    CAST(variance_night_orders_per_user AS decimal(18,6)) AS variance_orders_per_user
FROM group_summary
ORDER BY experiment_group;

-- 4. Difference in night orders per assigned user and approximate 95% CI.
-- This is a user-level difference in means, using sample variance across assigned users.
WITH assignment AS
(
    SELECT customer_id, experiment_group
    FROM dbo.raw_experiment_assignment
    WHERE customer_id IS NOT NULL
),
user_outcomes AS
(
    SELECT
        a.customer_id,
        a.experiment_group,
        COUNT(e.order_id) AS night_orders
    FROM assignment AS a
    LEFT JOIN dbo.fact_order_economics_since_launch AS e
        ON e.customer_id = a.customer_id
       AND e.hour_band = 'Night'
    GROUP BY a.customer_id, a.experiment_group
),
stats AS
(
    SELECT
        experiment_group,
        COUNT_BIG(*) AS n,
        AVG(CAST(night_orders AS float)) AS mean_orders,
        VAR(CAST(night_orders AS float)) AS sample_variance
    FROM user_outcomes
    GROUP BY experiment_group
),
pivoted AS
(
    SELECT
        MAX(CASE WHEN experiment_group = 'free_delivery' THEN n END) AS n_treatment,
        MAX(CASE WHEN experiment_group = 'control' THEN n END) AS n_control,
        MAX(CASE WHEN experiment_group = 'free_delivery' THEN mean_orders END) AS mean_treatment,
        MAX(CASE WHEN experiment_group = 'control' THEN mean_orders END) AS mean_control,
        MAX(CASE WHEN experiment_group = 'free_delivery' THEN sample_variance END) AS var_treatment,
        MAX(CASE WHEN experiment_group = 'control' THEN sample_variance END) AS var_control
    FROM stats
)
SELECT
    n_treatment,
    n_control,
    mean_treatment,
    mean_control,
    mean_treatment - mean_control AS absolute_difference,
    100.0 * (mean_treatment - mean_control) / NULLIF(mean_control, 0) AS relative_lift_pct,
    SQRT(var_treatment / NULLIF(n_treatment, 0) + var_control / NULLIF(n_control, 0)) AS standard_error,
    (mean_treatment - mean_control)
      - 1.96 * SQRT(var_treatment / NULLIF(n_treatment, 0) + var_control / NULLIF(n_control, 0))
        AS approximate_95pct_ci_lower,
    (mean_treatment - mean_control)
      + 1.96 * SQRT(var_treatment / NULLIF(n_treatment, 0) + var_control / NULLIF(n_control, 0))
        AS approximate_95pct_ci_upper
FROM pivoted;

-- 5. Weekly night-order frequency by experiment group (novelty/trend diagnostic).
SELECT
    DATEADD(day, -(DATEDIFF(day, '19000101', e.order_date) % 7), e.order_date) AS week_start_monday,
    a.experiment_group,
    COUNT_BIG(*) AS night_orders,
    COUNT(DISTINCT a.customer_id) AS assigned_customers_with_night_orders
FROM dbo.raw_experiment_assignment AS a
JOIN dbo.fact_order_economics_since_launch AS e
    ON e.customer_id = a.customer_id
WHERE e.hour_band = 'Night'
GROUP BY
    DATEADD(day, -(DATEDIFF(day, '19000101', e.order_date) % 7), e.order_date),
    a.experiment_group
ORDER BY week_start_monday, a.experiment_group;
GO
