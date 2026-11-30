-- 1. Last Month at a Glance:
-- For October 2026, find total orders, delivered orders, revenue and average order value (AOV). Revenue and AOV count only orders with status 'Delivered'.
-- Business Context: Gives the Analytics Manager a quick health check of last month's business before diving into deeper analysis.

SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN order_status = 'Delivered' THEN order_value END) AS revenue,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN order_value END), 2) AS average_order_value
FROM orders
-- 'YYYYMMDD' format avoids language-dependent date parsing in SQL Server
WHERE order_datetime >= '20261001'
  AND order_datetime <  '20261101';