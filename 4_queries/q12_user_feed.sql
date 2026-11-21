-- q12. Лента активностей
--
-- Для пользователя с email ivan.sokolov@mail.test выведите единую ленту
-- активностей по дате: перелёты (дата вылета, номер рейса, цена билета) и
-- проживания (дата заезда, название отеля, стоимость). В колонке kind укажите
-- flight или hotel. Каждый билет и каждое проживание — отдельная строка ленты.
-- activity_at — дата и время; для проживания — полночь дня заезда.
--
-- Параметры:
--   user_email = ivan.sokolov@mail.test
--   kinds = flight, hotel
--
-- Вывод (колонки строго в этом порядке): activity_at, kind, title, amount
-- Сортировка: activity_at, kind, title, amount
-- Баллы: 10
--

WITH user_orders AS (
    SELECT o.id
    FROM orders AS o
    JOIN users AS u ON u.id = o.user_id
    WHERE u.email = 'ivan.sokolov@mail.test'
)
SELECT
    d.departure_at AS activity_at,
    'flight' AS kind,
    f.flight_no AS title,
    t.ticket_price AS amount
FROM user_orders AS o
JOIN tickets AS t ON t.order_id = o.id
JOIN flight_departures AS d ON d.id = t.departure_id
JOIN flights AS f ON f.id = d.flight_id

UNION ALL

SELECT
    CAST(s.check_in AS TIMESTAMP) AS activity_at,
    'hotel' AS kind,
    h.name AS title,
    (s.check_out - s.check_in) * h.price_per_night AS amount
FROM user_orders AS o
JOIN hotel_stays AS s ON s.order_id = o.id
JOIN hotels AS h ON h.id = s.hotel_id
ORDER BY activity_at, kind, title, amount;
