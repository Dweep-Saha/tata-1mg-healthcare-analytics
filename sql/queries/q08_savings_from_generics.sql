-- 8. Savings from Generics:
-- By category, find items switched to a cheaper generic, the % switched, and total customer savings.
-- substituted_from_product_id holds the original branded item, so products is joined twice. 
-- LEFT JOIN keeps non-switched items in the total, and their savings are NULL so SUM ignores them. COALESCE shows 0 for categories with no switches.
-- Business Context: Gives Marketing proof for the 'Save with generics' campaign: how often customers switch and how much they save.

SELECT
    bought.category,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.substituted_from_product_id IS NOT NULL THEN 1 ELSE 0 END) AS switched_items,
    CONCAT(CAST(100.0 * SUM(CASE WHEN oi.substituted_from_product_id IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5, 2)), '%') AS switched_pct,
    COALESCE(CAST(SUM((original.selling_price - oi.unit_price) * oi.quantity) AS DECIMAL(12, 2)), 0) AS customer_savings
FROM order_items AS oi
JOIN products AS bought
    ON bought.product_id = oi.product_id
LEFT JOIN products AS original
    ON original.product_id = oi.substituted_from_product_id
WHERE oi.item_status = 'Fulfilled'
GROUP BY bought.category
ORDER BY customer_savings DESC;