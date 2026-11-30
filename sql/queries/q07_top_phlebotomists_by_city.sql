-- 7. Top Phlebotomists by City:
-- Rank phlebotomists within each city by completed collections (collection_status = 'Collected') and return ranks 1 to 3, including ties.
-- DENSE_RANK is used so tied phlebotomists share a rank and nobody is dropped (ROW_NUMBER would silently drop one).
-- Business Context: Helps the Phlebotomy Manager pick the top 3 phlebotomists in every city for the year-end awards.

WITH perf AS (
    SELECT
        ci.city_name,
        ph.phlebotomist_name,
        SUM(CASE WHEN b.collection_status = 'Collected' THEN 1 ELSE 0 END) AS collected,
        SUM(CASE WHEN b.collection_status = 'Missed' THEN 1 ELSE 0 END) AS missed
    FROM lab_bookings AS b
    JOIN phlebotomists AS ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    JOIN cities AS ci
        ON ci.city_id = ph.city_id
    GROUP BY ci.city_name, ph.phlebotomist_id, ph.phlebotomist_name
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY city_name ORDER BY collected DESC) AS rnk
    FROM perf
)
SELECT
    city_name,
    rnk as rank_in_city,
    phlebotomist_name,
    collected,
    missed
FROM ranked
WHERE rnk <= 3
ORDER BY city_name, rnk, phlebotomist_name;