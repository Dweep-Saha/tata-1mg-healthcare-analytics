-- 2. Where Our Orders Come From:
-- List the top 10 cities by number of orders, with each city's % share of all orders. SUM(COUNT(*)) OVER () is evaluated before TOP 10, so the share is against all orders, not just the top 10 cities.
-- Business Context: Helps Pharmacy Ops plan warehouse capacity by showing which cities actually drive orders.

SELECT TOP 10
    ci.city_name,
    COUNT(*) AS orders,
	CONCAT(CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)), '%') AS pct_share
FROM orders AS o
JOIN customers AS cu
    ON cu.customer_id = o.customer_id
JOIN cities AS ci
    ON ci.city_id = cu.city_id
GROUP BY ci.city_name
ORDER BY orders DESC;