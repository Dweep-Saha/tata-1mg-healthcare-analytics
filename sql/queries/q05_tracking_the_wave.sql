-- 5. Tracking the Dengue Wave:
-- Count fever-panel test bookings per city per week since Aug 2026, and flag weeks 
-- that jumped more than 50% over the previous week (ignore weeks with fewer than 15 bookings).
-- LAG compares with the city's previous available week, and the growth test is written as a multiplication to avoid division.
-- Business Context: Helps the Head of Diagnostics see where the dengue wave spread and how fast, so phlebotomists can be moved ahead of it.

WITH weekly AS (
    SELECT
        ci.city_name,
        DATEPART(ISO_WEEK, b.booking_datetime) AS iso_week,
        COUNT(*) AS bookings
    FROM lab_bookings AS b
    JOIN lab_tests AS t
        ON t.test_id = b.test_id
    JOIN phlebotomists AS ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    JOIN cities AS ci
        ON ci.city_id = ph.city_id
    WHERE t.test_category = 'Fever Panel'
      AND b.booking_datetime >= '20260801'
    GROUP BY ci.city_name, DATEPART(ISO_WEEK, b.booking_datetime)
),
wow AS (
    SELECT
        *,
        LAG(bookings) OVER (PARTITION BY city_name ORDER BY iso_week) AS prev_week
    FROM weekly
)
SELECT
    city_name,
    iso_week as current_week_number,
    prev_week as prev_week_bookings,
    bookings as current_week_bookings,
    CONCAT(CAST(100.0 * (bookings - prev_week) / prev_week AS DECIMAL(7, 1)), '%') AS week_over_week_growth_pct
FROM wow
WHERE bookings >= 15
  AND bookings - prev_week > 0.5 * prev_week
ORDER BY iso_week, city_name;