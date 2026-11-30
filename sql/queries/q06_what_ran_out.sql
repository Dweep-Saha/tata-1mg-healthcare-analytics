-- 6. What Ran Out, and Where:
-- For Sep-Oct 2026, list Fever & Cold products marked Out of Stock, with orders affected and units lost, by city.
-- Show only combinations with 5 or more affected orders.
-- Business Context: Tells Supply Chain which fever medicines ran out in which cities, since customers kept reporting them as unavailable.

SELECT
    ci.city_name,
    p.product_name,
    COUNT(DISTINCT oi.order_id) AS orders_affected,
    SUM(oi.quantity) AS units_lost
FROM order_items AS oi
JOIN orders AS o
    ON o.order_id = oi.order_id
JOIN products AS p
    ON p.product_id = oi.product_id
JOIN customers AS cu
    ON cu.customer_id = o.customer_id
JOIN cities AS ci
    ON ci.city_id = cu.city_id
WHERE oi.item_status = 'Out of Stock'
  AND p.category = 'Fever & Cold'
  AND o.order_datetime >= '20260901'
  AND o.order_datetime <  '20261101'
GROUP BY ci.city_name, p.product_name
HAVING COUNT(DISTINCT oi.order_id) >= 5
ORDER BY orders_affected DESC;