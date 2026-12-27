/*
ZIPPTO NIGHT OWL - STEP 4: 12 BUSINESS QUESTIONS
Database: ZipptoNightOwl
Built from the schema and validation results supplied by the user.
Analysis definitions:
- Night: hour_band = 'Night' (00:00-04:00 IST, per prepared fact table)
- Since launch: prepared fact_order_economics_since_launch table
- Delivered-order basis except where raw-data audit is explicitly requested.
READ-ONLY: This script contains SELECT statements only.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

-- Q1. Delivered orders after cleaning across all 16 weeks.
SELECT COUNT_BIG(*) AS delivered_orders_all_16_weeks
FROM dbo.fact_delivered_orders;

-- Q2. Net GMV by city since launch, ranked.
SELECT
    standardized_city,
    COUNT_BIG(*) AS delivered_orders,
    SUM(gmv) AS gross_gmv,
    SUM(refund_amount) AS refunded_gmv,
    SUM(net_gmv) AS net_gmv
FROM dbo.fact_order_economics_since_launch
GROUP BY standardized_city
ORDER BY SUM(net_gmv) DESC;

-- Q3. Night-order share since launch.
SELECT
    SUM(CASE WHEN hour_band = 'Night' THEN 1 ELSE 0 END) AS night_orders,
    COUNT_BIG(*) AS total_delivered_orders,
    CAST(100.0 * SUM(CASE WHEN hour_band = 'Night' THEN 1 ELSE 0 END)
         / NULLIF(COUNT_BIG(*), 0) AS decimal(10,2)) AS night_order_share_pct
FROM dbo.fact_order_economics_since_launch;

-- Q4. Average order value (GMV per delivered order), night vs day.
SELECT
    hour_band,
    COUNT_BIG(*) AS delivered_orders,
    SUM(gmv) AS total_gmv,
    CAST(SUM(gmv) / NULLIF(COUNT_BIG(*), 0) AS decimal(18,2)) AS average_order_value
FROM dbo.fact_order_economics_since_launch
GROUP BY hour_band
ORDER BY CASE WHEN hour_band = 'Night' THEN 1 ELSE 2 END;

-- Q5. On-time delivery percentage, night vs day.
-- On-time means delivered_minutes <= promised_minutes.
SELECT
    hour_band,
    COUNT_BIG(*) AS delivered_orders,
    SUM(CASE WHEN delivered_minutes <= promised_minutes THEN 1 ELSE 0 END) AS on_time_orders,
    CAST(100.0 * SUM(CASE WHEN delivered_minutes <= promised_minutes THEN 1 ELSE 0 END)
         / NULLIF(COUNT_BIG(*), 0) AS decimal(10,2)) AS on_time_percentage
FROM dbo.fact_delivered_orders
WHERE created_at_ist >= '2026-09-28T00:00:00'
GROUP BY hour_band
ORDER BY CASE WHEN hour_band = 'Night' THEN 1 ELSE 2 END;

-- Q6. Contribution margin per order, night vs day.
-- Night store operating costs are deducted only from Night.
-- All store-night records are included, including zero-order store-nights.
WITH order_margin AS
(
    SELECT
        hour_band,
        COUNT_BIG(*) AS delivered_orders,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM dbo.fact_order_economics_since_launch
    GROUP BY hour_band
),
night_store_cost AS
(
    SELECT SUM(night_operating_cost) AS total_night_store_cost
    FROM dbo.fact_store_night_cost
)
SELECT
    m.hour_band,
    m.delivered_orders,
    m.contribution_before_store_cost,
    CASE WHEN m.hour_band = 'Night' THEN c.total_night_store_cost ELSE 0 END
        AS allocated_night_store_cost,
    m.contribution_before_store_cost
      - CASE WHEN m.hour_band = 'Night' THEN c.total_night_store_cost ELSE 0 END
        AS final_contribution_margin,
    CAST(
        (m.contribution_before_store_cost
          - CASE WHEN m.hour_band = 'Night' THEN c.total_night_store_cost ELSE 0 END)
        / NULLIF(m.delivered_orders, 0)
        AS decimal(18,2)
    ) AS contribution_margin_per_order
FROM order_margin AS m
CROSS JOIN night_store_cost AS c
ORDER BY CASE WHEN m.hour_band = 'Night' THEN 1 ELSE 2 END;

-- Q7. City with the most negative night contribution margin per order.
WITH city_night_margin AS
(
    SELECT
        standardized_city,
        COUNT_BIG(*) AS night_orders,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM dbo.fact_order_economics_since_launch
    WHERE hour_band = 'Night'
    GROUP BY standardized_city
),
city_store_cost AS
(
    SELECT
        city AS standardized_city,
        SUM(night_operating_cost) AS night_store_cost
    FROM dbo.fact_store_night_cost
    GROUP BY city
)
SELECT
    m.standardized_city,
    m.night_orders,
    m.contribution_before_store_cost,
    COALESCE(c.night_store_cost, 0) AS night_store_cost,
    m.contribution_before_store_cost - COALESCE(c.night_store_cost, 0)
        AS final_night_contribution_margin,
    CAST(
        (m.contribution_before_store_cost - COALESCE(c.night_store_cost, 0))
        / NULLIF(m.night_orders, 0)
        AS decimal(18,2)
    ) AS contribution_margin_per_night_order
FROM city_night_margin AS m
LEFT JOIN city_store_cost AS c
    ON c.standardized_city = m.standardized_city
ORDER BY contribution_margin_per_night_order ASC;

-- Q8. Night repeat rate.
-- Denominator: customers with at least one night order since launch.
WITH customer_night_orders AS
(
    SELECT customer_id, COUNT_BIG(*) AS night_order_count
    FROM dbo.fact_order_economics_since_launch
    WHERE hour_band = 'Night'
      AND customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT
    COUNT_BIG(*) AS customers_with_at_least_one_night_order,
    SUM(CASE WHEN night_order_count >= 2 THEN 1 ELSE 0 END)
        AS customers_with_two_or_more_night_orders,
    CAST(100.0 * SUM(CASE WHEN night_order_count >= 2 THEN 1 ELSE 0 END)
         / NULLIF(COUNT_BIG(*), 0) AS decimal(10,2)) AS night_repeat_rate_pct
FROM customer_night_orders;

-- Q9. Refund rate, night vs day.
-- Refund rate = refunded GMV / gross GMV * 100.
SELECT
    hour_band,
    SUM(gmv) AS gross_gmv,
    SUM(refund_amount) AS refunded_gmv,
    CAST(100.0 * SUM(refund_amount) / NULLIF(SUM(gmv), 0)
         AS decimal(10,2)) AS refund_rate_pct
FROM dbo.fact_order_economics_since_launch
GROUP BY hour_band
ORDER BY CASE WHEN hour_band = 'Night' THEN 1 ELSE 2 END;

-- Q10. Duplicate order rows removed.
-- Calculated as the observed raw-to-deduplicated row-count difference.
SELECT
    (SELECT COUNT_BIG(*) FROM dbo.raw_orders) AS raw_rows,
    (SELECT COUNT_BIG(*) FROM dbo.stage_orders_dedup) AS deduplicated_rows,
    (SELECT COUNT_BIG(*) FROM dbo.raw_orders)
      - (SELECT COUNT_BIG(*) FROM dbo.stage_orders_dedup) AS duplicate_rows_removed;

-- Q11. Raw rows from the legacy_pos source (identified in the audit as UTC-stamped).
SELECT
    source_system,
    COUNT_BIG(*) AS raw_rows
FROM dbo.raw_orders
GROUP BY source_system
ORDER BY source_system;

-- Q12. Night orders per assigned user: free delivery vs control.
-- Each assigned customer is retained in the denominator, including customers with zero night orders.
WITH assigned_users AS
(
    SELECT customer_id, experiment_group
    FROM dbo.raw_experiment_assignment
),
night_orders_by_customer AS
(
    SELECT customer_id, COUNT_BIG(*) AS night_orders
    FROM dbo.fact_order_economics_since_launch
    WHERE hour_band = 'Night'
    GROUP BY customer_id
),
group_summary AS
(
    SELECT
        a.experiment_group,
        COUNT_BIG(*) AS assigned_users,
        SUM(COALESCE(n.night_orders, 0)) AS total_night_orders,
        CAST(1.0 * SUM(COALESCE(n.night_orders, 0))
             / NULLIF(COUNT_BIG(*), 0) AS decimal(18,4)) AS night_orders_per_assigned_user
    FROM assigned_users AS a
    LEFT JOIN night_orders_by_customer AS n
        ON n.customer_id = a.customer_id
    GROUP BY a.experiment_group
)
SELECT
    experiment_group,
    assigned_users,
    total_night_orders,
    night_orders_per_assigned_user,
    CAST(
        100.0 * (
            MAX(CASE WHEN experiment_group = 'free_delivery'
                     THEN night_orders_per_assigned_user END) OVER ()
            - MAX(CASE WHEN experiment_group = 'control'
                       THEN night_orders_per_assigned_user END) OVER ()
        )
        / NULLIF(
            MAX(CASE WHEN experiment_group = 'control'
                     THEN night_orders_per_assigned_user END) OVER (), 0
        )
        AS decimal(10,2)
    ) AS free_delivery_lift_pct_vs_control
FROM group_summary
ORDER BY experiment_group;
GO
