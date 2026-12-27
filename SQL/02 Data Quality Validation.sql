/*
ZIPPTO NIGHT OWL - STEP 3: DATA QUALITY VALIDATION
Database: ZipptoNightOwl
READ-ONLY VALIDATION: This script does not modify any table.
Uses only columns confirmed in the database schema shared by the user.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

PRINT '1. ROW COUNTS THROUGH THE EXISTING PIPELINE';
SELECT 'raw_orders' AS table_name, COUNT_BIG(*) AS row_count FROM dbo.raw_orders
UNION ALL
SELECT 'stage_orders_dedup', COUNT_BIG(*) FROM dbo.stage_orders_dedup
UNION ALL
SELECT 'stage_orders_city', COUNT_BIG(*) FROM dbo.stage_orders_city
UNION ALL
SELECT 'stage_orders_ist', COUNT_BIG(*) FROM dbo.stage_orders_ist
UNION ALL
SELECT 'fact_delivered_orders', COUNT_BIG(*) FROM dbo.fact_delivered_orders
UNION ALL
SELECT 'fact_order_economics', COUNT_BIG(*) FROM dbo.fact_order_economics
UNION ALL
SELECT 'fact_order_economics_since_launch', COUNT_BIG(*) FROM dbo.fact_order_economics_since_launch
UNION ALL
SELECT 'fact_store_night_cost', COUNT_BIG(*) FROM dbo.fact_store_night_cost;

PRINT '2. RAW ORDER STATUS VALUES';
SELECT status, COUNT_BIG(*) AS row_count
FROM dbo.raw_orders
GROUP BY status
ORDER BY row_count DESC;

PRINT '3. RAW TEST FLAG VALUES';
SELECT is_test, COUNT_BIG(*) AS row_count
FROM dbo.raw_orders
GROUP BY is_test
ORDER BY row_count DESC;

PRINT '4. RAW SOURCE SYSTEM VALUES (USEFUL FOR UTC/IST AUDIT)';
SELECT source_system, COUNT_BIG(*) AS row_count
FROM dbo.raw_orders
GROUP BY source_system
ORDER BY row_count DESC;

PRINT '5. DUPLICATE ORDER IDS IN RAW DATA';
SELECT COUNT_BIG(*) AS duplicated_order_id_groups
FROM
(
    SELECT order_id
    FROM dbo.raw_orders
    WHERE order_id IS NOT NULL
    GROUP BY order_id
    HAVING COUNT_BIG(*) > 1
) AS d;

PRINT '6. ROWS REMOVED BETWEEN RAW AND DEDUP STAGE';
SELECT
    (SELECT COUNT_BIG(*) FROM dbo.raw_orders) AS raw_rows,
    (SELECT COUNT_BIG(*) FROM dbo.stage_orders_dedup) AS deduplicated_rows,
    (SELECT COUNT_BIG(*) FROM dbo.raw_orders)
      - (SELECT COUNT_BIG(*) FROM dbo.stage_orders_dedup) AS row_count_difference;

PRINT '7. RAW CITY VALUES';
SELECT city, COUNT_BIG(*) AS row_count
FROM dbo.raw_orders
GROUP BY city
ORDER BY row_count DESC;

PRINT '8. STANDARDIZED CITY VALUES';
SELECT standardized_city, COUNT_BIG(*) AS row_count
FROM dbo.fact_delivered_orders
GROUP BY standardized_city
ORDER BY row_count DESC;

PRINT '9. NULL CHECKS IN KEY RAW ORDER FIELDS';
SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END) AS null_store_id,
    SUM(CASE WHEN created_at IS NULL THEN 1 ELSE 0 END) AS null_created_at,
    SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN gmv IS NULL THEN 1 ELSE 0 END) AS null_gmv
FROM dbo.raw_orders;

PRINT '10. EXPERIMENT GROUP COUNTS';
SELECT experiment_group, COUNT_BIG(*) AS assigned_users
FROM dbo.raw_experiment_assignment
GROUP BY experiment_group
ORDER BY experiment_group;

PRINT '11. FACT TABLE HOUR BAND COUNTS';
SELECT hour_band, COUNT_BIG(*) AS delivered_orders
FROM dbo.fact_delivered_orders
GROUP BY hour_band
ORDER BY hour_band;

PRINT 'VALIDATION COMPLETE. Review all result grids before drawing conclusions.';
GO
