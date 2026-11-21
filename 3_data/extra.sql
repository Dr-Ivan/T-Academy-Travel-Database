-- Необязательный файл: добавьте свои данные под крайние случаи (пустые связи,
-- совпадения значений, граничные даты и т. п.), чтобы проверить свои запросы.
-- Используйте и одиночные INSERT, и множественные INSERT ... VALUES (...), (...).
-- Файл может остаться без операторов.

-- q04 и q08. У первой авиакомпании будут вылеты без продаж, у второй пока нет расписания.
INSERT INTO airlines (name)
VALUES ('Ладожские линии'), ('Окские авиалинии');

INSERT INTO flights (airline_id, flight_no)
VALUES (
    (SELECT id FROM airlines WHERE name = 'Ладожские линии'),
    'LD901'
);

-- q03. Два вылета на границах периода и цены, один в сентябре, один дороже лимита.
INSERT INTO flight_departures (
    flight_id, from_airport_id, to_airport_id, departure_at, arrival_at, base_price
)
SELECT
    (SELECT id FROM flights WHERE flight_no = 'LD901'),
    (SELECT id FROM airports WHERE iata = 'SVO'),
    (SELECT id FROM airports WHERE iata = 'LED'),
    v.departure_at,
    v.departure_at + INTERVAL '90 minutes',
    v.base_price
FROM (VALUES
    (TIMESTAMP '2026-09-30 08:00:00',      9000.00),
    (TIMESTAMP '2026-10-01 00:00:00',      5000.00),
    (TIMESTAMP '2026-10-15 09:00:00',     15000.01),
    (TIMESTAMP '2026-10-31 23:59:59.500', 15000.00)
) AS v(departure_at, base_price);

-- q01. В одном заказе два проживания по шесть ночей с разным числом гостей.
INSERT INTO orders (user_id, order_number, created_at, status)
VALUES (
    (SELECT id FROM users WHERE email = 'denis.smirnov@tmail.test'),
    'TP-90001', TIMESTAMP '2026-08-20 10:00:00', 'paid'
);

INSERT INTO hotel_stays (order_id, hotel_id, check_in, check_out, guests)
SELECT
    (SELECT id FROM orders WHERE order_number = 'TP-90001'),
    h.id, v.check_in, v.check_out, v.guests
FROM hotels AS h
JOIN cities AS c ON c.id = h.city_id
JOIN countries AS co ON co.id = c.country_id
CROSS JOIN (VALUES
    (DATE '2026-10-15', DATE '2026-10-21', 3),
    (DATE '2026-08-31', DATE '2026-09-06', 1)
) AS v(check_in, check_out, guests)
WHERE co.name = 'ОАЭ'
  AND c.name = 'Дубай'
  AND h.name = 'Отель Марина Тауэр';

-- Одна оплата покрывает обе брони по 6 ночей с тарифом 21500 за ночь.
INSERT INTO payments (order_id, external_id, method, paid_at, amount)
VALUES (
    (SELECT id FROM orders WHERE order_number = 'TP-90001'),
    'TRX99090001', 'card', TIMESTAMP '2026-08-20 10:05:00', 258000.00
);

-- q02. У первого отзыва текст NULL, у второго пустая строка. Обе оценки равны 2.
INSERT INTO reviews (user_id, hotel_id, rating, review_text, reviewed_at)
SELECT o.user_id, s.hotel_id, 2, v.review_text, v.reviewed_at
FROM (VALUES
    (DATE '2026-09-06', NULL, TIMESTAMP '2026-09-06 14:00:00'),
    (DATE '2026-10-21', '',   TIMESTAMP '2026-10-21 14:00:00')
) AS v(check_out, review_text, reviewed_at)
JOIN hotel_stays AS s ON s.check_out = v.check_out
JOIN orders AS o ON o.id = s.order_id
WHERE o.order_number = 'TP-90001';