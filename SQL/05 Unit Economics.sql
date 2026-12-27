/*
ZIPPTO NIGHT OWL - STEP 6: UNIT ECONOMICS ANALYSIS
Database: ZipptoNightOwl
READ-ONLY SELECT queries.
Uses confirmed fact tables and store-night cost table.
Night store costs are included by operating date and city.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

-- 1. Overall unit economics: day vs night since launch.
WITH order_totals AS
(
    SELECT
        hour_band,
        COUNT_BIG(*) AS delivered_orders,
        SUM(gmv) AS gross_gmv,
        SUM(discount) AS discounts,
        SUM(delivery_fee) AS delivery_fees,
        SUM(refund_amount) AS refunded_gmv,
        SUM(net_gmv) AS net_gmv,
        SUM(net_revenue) AS net_revenue,
        SUM(rider_cost_per_order) AS rider_cost,
        SUM(packaging_cost) AS packaging_cost,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM dbo.fact_order_economics_since_launch
    GROUP BY hour_band
),
store_cost AS
(
    SELECT SUM(night_operating_cost) AS night_store_cost
    FROM dbo.fact_store_night_cost
)
SELECT
    o.hour_band,
    o.delivered_orders,
    o.gross_gmv,
    o.discounts,
    o.delivery_fees,
    o.refunded_gmv,
    o.net_gmv,
    o.net_revenue,
    o.rider_cost,
    o.packaging_cost,
    CASE WHEN o.hour_band = 'Night' THEN s.night_store_cost ELSE 0 END AS night_store_cost,
    o.contribution_before_store_cost,
    o.contribution_before_store_cost
      - CASE WHEN o.hour_band = 'Night' THEN s.night_store_cost ELSE 0 END AS final_contribution_margin,
    CAST(o.gross_gmv / NULLIF(o.delivered_orders, 0) AS decimal(18,2)) AS aov,
    CAST(
        (o.contribution_before_store_cost
          - CASE WHEN o.hour_band = 'Night' THEN s.night_store_cost ELSE 0 END)
        / NULLIF(o.delivered_orders, 0)
        AS decimal(18,2)
    ) AS contribution_margin_per_order
FROM order_totals AS o
CROSS JOIN store_cost AS s
ORDER BY CASE WHEN o.hour_band = 'Night' THEN 1 ELSE 2 END;

-- 2. Unit economics by city and hour band.
WITH order_totals AS
(
    SELECT
        standardized_city AS city,
        hour_band,
        COUNT_BIG(*) AS delivered_orders,
        SUM(gmv) AS gross_gmv,
        SUM(net_revenue) AS net_revenue,
        SUM(rider_cost_per_order) AS rider_cost,
        SUM(packaging_cost) AS packaging_cost,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM dbo.fact_order_economics_since_launch
    GROUP BY standardized_city, hour_band
),
store_cost AS
(
    SELECT city, SUM(night_operating_cost) AS night_store_cost
    FROM dbo.fact_store_night_cost
    GROUP BY city
)
SELECT
    o.city,
    o.hour_band,
    o.delivered_orders,
    o.gross_gmv,
    o.net_revenue,
    o.rider_cost,
    o.packaging_cost,
    CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_cost, 0) ELSE 0 END AS night_store_cost,
    o.contribution_before_store_cost
      - CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_cost, 0) ELSE 0 END AS final_contribution_margin,
    CAST(
        (o.contribution_before_store_cost
          - CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_cost, 0) ELSE 0 END)
        / NULLIF(o.delivered_orders, 0)
        AS decimal(18,2)
    ) AS contribution_margin_per_order
FROM order_totals AS o
LEFT JOIN store_cost AS s
    ON s.city = o.city
ORDER BY o.city, o.hour_band;

-- 3. Unit economics by hour of day.
-- Store operating costs are excluded from this hourly view because the source
-- records store costs by store and operating date, not by hour.
SELECT
    order_hour,
    hour_band,
    COUNT_BIG(*) AS delivered_orders,
    SUM(gmv) AS gross_gmv,
    SUM(net_revenue) AS net_revenue,
    SUM(rider_cost_per_order) AS rider_cost,
    SUM(packaging_cost) AS packaging_cost,
    SUM(contribution_before_store_cost) AS contribution_before_store_cost,
    CAST(SUM(contribution_before_store_cost) / NULLIF(COUNT_BIG(*), 0)
         AS decimal(18,2)) AS contribution_before_store_cost_per_order
FROM dbo.fact_order_economics_since_launch
GROUP BY order_hour, hour_band
ORDER BY order_hour;

-- 4. Weekly unit economics with night store costs deducted in the matching week.
WITH weekly_orders AS
(
    SELECT
        DATEADD(day, 1 - DATEPART(weekday, order_date), CAST(order_date AS date)) AS week_start,
        hour_band,
        COUNT_BIG(*) AS delivered_orders,
        SUM(gmv) AS gross_gmv,
        SUM(net_revenue) AS net_revenue,
        SUM(rider_cost_per_order) AS rider_cost,
        SUM(packaging_cost) AS packaging_cost,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM dbo.fact_order_economics_since_launch
    GROUP BY
        DATEADD(day, 1 - DATEPART(weekday, order_date), CAST(order_date AS date)),
        hour_band
),
weekly_store_cost AS
(
    SELECT
        DATEADD(day, 1 - DATEPART(weekday, operating_date), CAST(operating_date AS date)) AS week_start,
        SUM(night_operating_cost) AS night_store_cost
    FROM dbo.fact_store_night_cost
    GROUP BY
        DATEADD(day, 1 - DATEPART(weekday, operating_date), CAST(operating_date AS date))
)
SELECT
    o.week_start,
    o.hour_band,
    o.delivered_orders,
    o.gross_gmv,
    o.net_revenue,
    o.rider_cost,
    o.packaging_cost,
    CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_cost, 0) ELSE 0 END AS night_store_cost,
    o.contribution_before_store_cost
      - CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_cost, 0) ELSE 0 END AS final_contribution_margin,
    CAST(
        (o.contribution_before_store_cost
          - CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_cost, 0) ELSE 0 END)
        / NULLIF(o.delivered_orders, 0)
        AS decimal(18,2)
    ) AS contribution_margin_per_order
FROM weekly_orders AS o
LEFT JOIN weekly_store_cost AS s
    ON s.week_start = o.week_start
ORDER BY o.week_start, o.hour_band;

-- 5. Store-night cost coverage, including zero-order store-nights.
SELECT
    city,
    COUNT_BIG(*) AS store_night_records,
    SUM(CASE WHEN delivered_night_orders = 0 THEN 1 ELSE 0 END) AS zero_order_store_nights,
    SUM(delivered_night_orders) AS delivered_night_orders,
    SUM(night_operating_cost) AS total_night_store_cost
FROM dbo.fact_store_night_cost
GROUP BY city
ORDER BY city;
GO
