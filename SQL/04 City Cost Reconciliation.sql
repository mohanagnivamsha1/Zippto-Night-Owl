/*
ZIPPTO NIGHT OWL - STEP 5: CITY-LEVEL NIGHT COST RECONCILIATION
Database: ZipptoNightOwl
READ-ONLY diagnostic queries. No data is modified.
Purpose:
1. Reconcile city night orders and contribution before store cost.
2. Reconcile store-night costs by city.
3. Confirm zero-order store-night records are included in fixed costs.
4. Inspect source-system timestamp samples; source_system alone does not prove timezone.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

PRINT '1. NIGHT ORDERS AND CONTRIBUTION BEFORE STORE COST BY CITY';
SELECT
    standardized_city,
    COUNT_BIG(*) AS night_orders,
    SUM(contribution_before_store_cost) AS contribution_before_store_cost
FROM dbo.fact_order_economics_since_launch
WHERE hour_band = 'Night'
GROUP BY standardized_city
ORDER BY standardized_city;

PRINT '2. STORE-NIGHT COSTS BY CITY';
SELECT
    city,
    COUNT_BIG(*) AS store_night_records,
    SUM(CASE WHEN delivered_night_orders = 0 THEN 1 ELSE 0 END) AS zero_order_store_nights,
    SUM(delivered_night_orders) AS delivered_night_orders_in_cost_table,
    SUM(night_operating_cost) AS total_night_store_cost
FROM dbo.fact_store_night_cost
GROUP BY city
ORDER BY city;

PRINT '3. CITY-LEVEL RECONCILIATION';
WITH night_orders AS
(
    SELECT
        standardized_city AS city,
        COUNT_BIG(*) AS night_orders,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM dbo.fact_order_economics_since_launch
    WHERE hour_band = 'Night'
    GROUP BY standardized_city
),
store_costs AS
(
    SELECT
        city,
        COUNT_BIG(*) AS store_night_records,
        SUM(CASE WHEN delivered_night_orders = 0 THEN 1 ELSE 0 END) AS zero_order_store_nights,
        SUM(night_operating_cost) AS night_store_cost
    FROM dbo.fact_store_night_cost
    GROUP BY city
)
SELECT
    n.city,
    n.night_orders,
    n.contribution_before_store_cost,
    COALESCE(s.store_night_records, 0) AS store_night_records,
    COALESCE(s.zero_order_store_nights, 0) AS zero_order_store_nights,
    COALESCE(s.night_store_cost, 0) AS night_store_cost,
    n.contribution_before_store_cost - COALESCE(s.night_store_cost, 0) AS final_night_contribution,
    CAST(
        (n.contribution_before_store_cost - COALESCE(s.night_store_cost, 0))
        / NULLIF(n.night_orders, 0)
        AS decimal(18,2)
    ) AS final_contribution_per_night_order
FROM night_orders AS n
LEFT JOIN store_costs AS s
    ON s.city = n.city
ORDER BY final_contribution_per_night_order;

PRINT '4. TOTAL STORE-NIGHT COST CHECK';
SELECT
    COUNT_BIG(*) AS store_night_records,
    SUM(CASE WHEN delivered_night_orders = 0 THEN 1 ELSE 0 END) AS zero_order_store_nights,
    SUM(night_operating_cost) AS total_night_store_cost
FROM dbo.fact_store_night_cost;

PRINT '5. RAW SOURCE SYSTEM AND SAMPLE TIMESTAMP STRINGS';
SELECT TOP (20)
    source_system,
    created_at
FROM dbo.raw_orders
WHERE source_system = 'legacy_pos'
ORDER BY created_at;

PRINT '6. RAW SOURCE SYSTEM COUNTS';
SELECT source_system, COUNT_BIG(*) AS raw_rows
FROM dbo.raw_orders
GROUP BY source_system
ORDER BY source_system;
GO
