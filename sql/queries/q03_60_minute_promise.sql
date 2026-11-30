-- 3. The 60-Minute Promise:
-- For each express city, find the % of express orders delivered after 60 minutes. 
-- DATEDIFF(MINUTE) counts clock-minute boundaries crossed, not elapsed time, so seconds are used (> 3600) to get the exact breach.
-- Business Context: Checks whether the "30-minute delivery took 2 hours" complaints are everywhere or limited to specific cities.

WITH express AS (
    SELECT
        ci.city_name,
        DATEDIFF(SECOND, o.order_datetime, o.delivered_datetime) AS secs_taken
    FROM orders AS o
    JOIN customers AS cu
        ON cu.customer_id = o.customer_id
    JOIN cities AS ci
        ON ci.city_id = cu.city_id
    WHERE o.delivery_type = 'Express'
      AND o.delivered_datetime IS NOT NULL
)
SELECT
    city_name,
    COUNT(*) AS express_orders,
    SUM(CASE WHEN secs_taken > 3600 THEN 1 ELSE 0 END) AS breached,
    CONCAT(CAST(100.0 * SUM(CASE WHEN secs_taken > 3600 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5, 2)), '%') AS breach_pct
FROM express
GROUP BY city_name
ORDER BY (100.0 * SUM(CASE WHEN secs_taken > 3600 THEN 1 ELSE 0 END) / COUNT(*)) DESC;