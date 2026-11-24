-- q11. Летал и жил
--
-- Для пользователя с email anna.volkova@tmail.test выведите города, куда он
-- летал (город прилёта билетов его заказов) и где при этом жил
-- (flew_and_stayed), и города, куда летал, но не жил (flew_only). Заказы
-- учитываются в любом статусе заказа.
--
-- Параметры:
--   user_email = anna.volkova@tmail.test
--   categories = flew_and_stayed, flew_only
--
-- Вывод (колонки строго в этом порядке): city_name, category
-- Сортировка: category, city_name
-- Баллы: 10
--

WITH user_orders AS (
    SELECT o.id
    FROM orders AS o
    JOIN users AS u ON u.id = o.user_id
    WHERE u.email = 'anna.volkova@tmail.test'
),
arrival_cities AS (
    SELECT DISTINCT a.city_id
    FROM user_orders AS o
    JOIN tickets AS t ON t.order_id = o.id
    JOIN flight_departures AS d ON d.id = t.departure_id
    JOIN flights AS f ON f.id = d.flight_id
    JOIN airports AS a ON a.id = f.to_airport_id
),
stay_cities AS (
    SELECT DISTINCT h.city_id
    FROM user_orders AS o
    JOIN hotel_stays AS s ON s.order_id = o.id
    JOIN hotels AS h ON h.id = s.hotel_id
)
SELECT
    c.name AS city_name,
    CASE
        WHEN s.city_id IS NULL THEN 'flew_only'
        ELSE 'flew_and_stayed'
    END AS category
FROM arrival_cities AS a
JOIN cities AS c ON c.id = a.city_id
LEFT JOIN stay_cities AS s ON s.city_id = a.city_id
ORDER BY category, city_name;
