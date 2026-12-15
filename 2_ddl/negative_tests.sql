-- Негативные тесты: для каждого правила напишите оператор (INSERT/UPDATE/DELETE),
-- который нарушает правило; база должна отклонить его с указанным SQLSTATE.
-- Оператор пишите под маркером «-- test: ...».
-- Правила S1 и S2 обязательны, S3 — по желанию.

-- test: R01
-- Два пассажира с одним номером паспорта
-- Ожидаемый SQLSTATE: 23505
INSERT INTO passengers (passport, full_name, birth_date)
SELECT passport, full_name, birth_date
FROM passengers
ORDER BY id
LIMIT 1;

-- test: R02
-- Два пользователя с одним email
-- Ожидаемый SQLSTATE: 23505
INSERT INTO users (email, full_name)
SELECT email, full_name
FROM users
ORDER BY id
LIMIT 1;

-- test: R03
-- Билет на несуществующий рейс
-- Ожидаемый SQLSTATE: 23503
UPDATE tickets
SET departure_id = (SELECT MAX(id) + 1 FROM flight_departures)
WHERE id = (SELECT MIN(id) FROM tickets);

-- test: R04
-- Прилёт не позже вылета
-- Ожидаемый SQLSTATE: 23514
UPDATE flight_departures
SET arrival_at = departure_at
WHERE id = (SELECT MIN(id) FROM flight_departures);

-- test: R05
-- Выезд из отеля не позже заезда
-- Ожидаемый SQLSTATE: 23514
UPDATE hotel_stays
SET check_out = check_in
WHERE id = (SELECT MIN(id) FROM hotel_stays);

-- test: R06
-- Звёзды отеля вне 1..5
-- Ожидаемый SQLSTATE: 23514
UPDATE hotels
SET stars = 6
WHERE id = (SELECT MIN(id) FROM hotels);

-- test: R07
-- Оценка отзыва вне 1..5
-- Ожидаемый SQLSTATE: 23514
UPDATE reviews
SET rating = 0
WHERE id = (SELECT MIN(id) FROM reviews);

-- test: R08
-- Отрицательная или нулевая цена билета
-- Ожидаемый SQLSTATE: 23514
UPDATE tickets
SET ticket_price = 0
WHERE id = (SELECT MIN(id) FROM tickets);

-- test: R09
-- Вторая оплата одного и того же заказа
-- Ожидаемый SQLSTATE: 23505
UPDATE payments
SET order_id = (SELECT MIN(order_id) FROM payments)
WHERE order_id = (SELECT MAX(order_id) FROM payments);

-- test: R10
-- Заказ без пользователя
-- Ожидаемый SQLSTATE: 23502
UPDATE orders
SET user_id = NULL
WHERE id = (SELECT MIN(id) FROM orders);

-- test: R11
-- Статус заказа не из списка (created, paid, cancelled)
-- Ожидаемый SQLSTATE: 23514
UPDATE orders
SET status = 'pending'
WHERE id = (SELECT MIN(id) FROM orders);

-- test: R12
-- Удаление рейса, на который проданы билеты
-- Ожидаемый SQLSTATE: 23503
DELETE FROM flight_departures
WHERE id = (SELECT MIN(departure_id) FROM tickets);

-- test: S1
-- Сформулируйте своё правило:
-- В брони должен быть хотя бы один гость.
-- Ожидаемый SQLSTATE: 23514
UPDATE hotel_stays
SET guests = 0
WHERE id = (SELECT MIN(id) FROM hotel_stays);

-- test: S2
-- Сформулируйте своё правило:
-- Допустимые классы билета: economy, comfort и business.
-- Ожидаемый SQLSTATE: 23514
UPDATE tickets
SET ticket_class = 'first'
WHERE id = (SELECT MIN(id) FROM tickets);

-- test: S3
-- Сформулируйте своё правило (S3 — по желанию):
-- Цена ночи в отеле должна быть больше нуля.
-- Ожидаемый SQLSTATE: 23514
UPDATE hotels
SET price_per_night = 0
WHERE id = (SELECT MIN(id) FROM hotels);