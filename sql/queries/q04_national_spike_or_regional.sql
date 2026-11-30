-- 4. National Spike or Regional?:
-- Compare Fever & Cold sales in Sep-Oct 2026 with Sep-Oct 2025, by region, with YoY growth %. Count only fulfilled items on delivered orders.
-- Business Context: Helps the Fever & Cold Category Manager see whether the seasonal spike is nationwide or limited to specific regions.

WITH season AS (
    SELECT
        ci.region,
        SUM(CASE WHEN YEAR(o.order_datetime) = 2025 THEN oi.quantity * oi.unit_price ELSE 0 END) AS raw_sales_2025,
        SUM(CASE WHEN YEAR(o.order_datetime) = 2026 THEN oi.quantity * oi.unit_price ELSE 0 END) AS raw_sales_2026
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    JOIN products AS p
        ON p.product_id = oi.product_id
    JOIN customers AS cu
        ON cu.customer_id = o.customer_id
    JOIN cities AS ci
        ON ci.city_id = cu.city_id
    WHERE p.category = 'Fever & Cold'
      AND oi.item_status = 'Fulfilled'
      AND o.order_status = 'Delivered'
      AND MONTH(o.order_datetime) IN (9, 10)
      AND YEAR(o.order_datetime) IN (2025, 2026)
    GROUP BY ci.region
)
SELECT
    region,
    CAST(raw_sales_2025 AS DECIMAL(10, 2)) AS sales_2025,
    CAST(raw_sales_2026 AS DECIMAL(10, 2)) AS sales_2026,
    CONCAT(CAST(100.0 * (raw_sales_2026 - raw_sales_2025) / NULLIF(raw_sales_2025, 0) AS DECIMAL(7, 1)), '%') AS YoY_growth_pct
FROM season
ORDER BY (raw_sales_2026 - raw_sales_2025) * 1.0 / NULLIF(raw_sales_2025, 0) DESC;