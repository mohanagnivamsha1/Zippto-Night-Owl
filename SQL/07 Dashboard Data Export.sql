/*
ZIPPTO NIGHT OWL - STEP 8: DASHBOARD DATA EXPORT
Database: ZipptoNightOwl
Output grain: one row per order_date + city + hour_band.
Intended destination: export Results to CSV, then import into Google Sheets.
READ-ONLY: SELECT queries only.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

WITH order_base AS
(
    SELECT
        d.order_id,
        d.customer_id,
        d.standardized_city AS city,
        d.order_date,
        d.order_hour,
        d.hour_band,
        d.gmv,
        d.discount,
        d.delivery_fee,
        e.refund_amount,
        e.net_gmv,
        e.net_revenue,
        e.rider_cost_per_order,
        e.packaging_cost,
        e.contribution_before_store_cost,
        d.promised_minutes,
        d.delivered_minutes
    FROM dbo.fact_delivered_orders AS d
    INNER JOIN dbo.fact_order_economics_since_launch AS e
        ON e.order_id = d.order_id
    WHERE d.created_at_ist >= '2026-09-28T00:00:00'
),
daily_orders AS
(
    SELECT
        order_date,
        DATEADD(day, -(DATEDIFF(day, '19000101', order_date) % 7), order_date) AS week_start,
        city,
        hour_band,
        COUNT_BIG(*) AS delivered_orders,
        COUNT(DISTINCT customer_id) AS unique_customers,
        SUM(gmv) AS gross_gmv,
        SUM(discount) AS discounts,
        SUM(delivery_fee) AS delivery_fees,
        SUM(refund_amount) AS refunded_gmv,
        SUM(net_gmv) AS net_gmv,
        SUM(net_revenue) AS net_revenue,
        SUM(rider_cost_per_order) AS rider_costs,
        SUM(packaging_cost) AS packaging_costs,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost,
        SUM(CASE WHEN delivered_minutes <= promised_minutes THEN 1 ELSE 0 END) AS on_time_orders,
        SUM(CASE WHEN delivered_minutes > promised_minutes THEN 1 ELSE 0 END) AS late_orders
    FROM order_base
    GROUP BY order_date, city, hour_band
),
daily_store_cost AS
(
    SELECT
        operating_date AS order_date,
        city,
        SUM(night_operating_cost) AS night_store_costs,
        SUM(delivered_night_orders) AS store_night_orders,
        COUNT(DISTINCT store_id) AS operating_stores
    FROM dbo.fact_store_night_cost
    GROUP BY operating_date, city
)
SELECT
    o.order_date AS OrderDate,
    o.week_start AS WeekStart,
    o.city AS City,
    o.hour_band AS HourBand,
    CASE WHEN o.hour_band = 'Night' THEN '00:00–04:00 IST' ELSE 'Day (all other hours)' END AS HourBandDescription,
    o.delivered_orders AS DeliveredOrders,
    o.unique_customers AS UniqueCustomers,
    o.gross_gmv AS GrossGMV,
    o.discounts AS Discounts,
    o.delivery_fees AS DeliveryFees,
    o.refunded_gmv AS RefundedGMV,
    o.net_gmv AS NetGMV,
    o.net_revenue AS NetRevenue,
    o.rider_costs AS RiderCosts,
    o.packaging_costs AS PackagingCosts,
    CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_costs, 0) ELSE 0 END AS NightStoreCosts,
    o.contribution_before_store_cost AS ContributionBeforeStoreCost,
    o.contribution_before_store_cost
      - CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_costs, 0) ELSE 0 END AS FinalContributionMargin,
    CAST(
        (o.contribution_before_store_cost
          - CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.night_store_costs, 0) ELSE 0 END)
        / NULLIF(o.delivered_orders, 0)
        AS decimal(18,2)
    ) AS ContributionMarginPerOrder,
    o.on_time_orders AS OnTimeOrders,
    o.late_orders AS LateOrders,
    CAST(100.0 * o.on_time_orders / NULLIF(o.delivered_orders, 0) AS decimal(10,2)) AS OnTimePercentage,
    CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.store_night_orders, 0) ELSE 0 END AS StoreNightOrders,
    CASE WHEN o.hour_band = 'Night' THEN COALESCE(s.operating_stores, 0) ELSE 0 END AS OperatingStores
FROM daily_orders AS o
LEFT JOIN daily_store_cost AS s
    ON s.order_date = o.order_date
   AND s.city = o.city
ORDER BY o.order_date, o.city, o.hour_band;
GO
