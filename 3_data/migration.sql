-- Перенесите данные из таблиц raw_* в ваши таблицы запросами INSERT ... SELECT.
-- Правила (подробно — PROJECT.md, раздел 8):
--   - никаких данных руками: ни email, ни номеров заказов, ни id в VALUES;
--     вручную можно задать только справочные значения (например, статусы);
--   - каждая сущность — ровно одна строка (DISTINCT);
--   - внешние ключи — через JOIN по натуральному ключу, а не числами 1, 2, 3;
--   - порядок вставки — по внешним ключам: сначала родители, потом дети;
--   - ничего не потерять: перенесите каждую строку выгрузки, NULL оставьте NULL;
--   - значения натуральных ключей (email, паспорт, номер рейса, IATA, названия) — как есть;
--   - таблицы raw_* не изменяйте и не удаляйте;
--   - файл выполняется целиком на чистой базе сразу после ddl.sql, без ошибок.
--

-- География аэропортов и отелей

INSERT INTO countries (name)
SELECT from_country FROM raw_flights
UNION
SELECT to_country FROM raw_flights
UNION
SELECT country FROM raw_hotels;

INSERT INTO cities (country_id, name)
SELECT country.id, src.city_name
FROM (
    SELECT from_country AS country_name, from_city AS city_name FROM raw_flights
    UNION
    SELECT to_country, to_city FROM raw_flights
    UNION
    SELECT country, city FROM raw_hotels
) AS src
JOIN countries AS country ON country.name = src.country_name;

INSERT INTO airports (city_id, iata, name)
SELECT city.id, src.iata, src.airport_name
FROM (
    SELECT from_iata AS iata, from_airport AS airport_name,
           from_city AS city_name, from_country AS country_name
    FROM raw_flights
    UNION
    SELECT to_iata, to_airport, to_city, to_country
    FROM raw_flights
) AS src
JOIN countries AS country ON country.name = src.country_name
JOIN cities AS city ON city.country_id = country.id AND city.name = src.city_name;

-- Расписание вылетов и каталог отелей

INSERT INTO airlines (name)
SELECT DISTINCT airline_name
FROM raw_flights;

INSERT INTO flights (airline_id, flight_no)
SELECT DISTINCT a.id, r.flight_no
FROM raw_flights AS r
JOIN airlines AS a ON a.name = r.airline_name;

INSERT INTO flight_departures (
    flight_id, from_airport_id, to_airport_id, departure_at, arrival_at, base_price
)
SELECT DISTINCT
    f.id, origin.id, destination.id, r.departure_at, r.arrival_at, r.base_price
FROM raw_flights AS r
JOIN flights AS f ON f.flight_no = r.flight_no
JOIN airports AS origin ON origin.iata = r.from_iata
JOIN airports AS destination ON destination.iata = r.to_iata;

INSERT INTO hotels (city_id, name, stars, price_per_night)
SELECT DISTINCT city.id, r.hotel_name, r.stars, r.price_per_night
FROM raw_hotels AS r
JOIN countries AS country ON country.name = r.country
JOIN cities AS city ON city.country_id = country.id AND city.name = r.city;

-- Пользователи, телефоны и пассажиры

INSERT INTO users (email, full_name)
SELECT user_email, user_full_name FROM raw_flight_orders
UNION
SELECT user_email, user_full_name FROM raw_hotel_orders
UNION
SELECT user_email, user_full_name FROM raw_reviews;

INSERT INTO user_phones (user_id, phone_type, phone_number)
SELECT u.id, src.phone_type, src.phone_number
FROM (
    SELECT user_email, 'main' AS phone_type, user_phone_main AS phone_number
    FROM raw_flight_orders
    UNION
    SELECT user_email, 'main', user_phone_main FROM raw_hotel_orders
    UNION
    SELECT user_email, 'extra', user_phone_extra FROM raw_flight_orders
    UNION
    SELECT user_email, 'extra', user_phone_extra FROM raw_hotel_orders
) AS src
JOIN users AS u ON u.email = src.user_email
WHERE src.phone_number IS NOT NULL;

INSERT INTO passengers (passport, full_name, birth_date)
SELECT DISTINCT passenger_passport, passenger_full_name, passenger_birth_date
FROM raw_flight_orders;

-- Один заказ и одна оплата могут повторяться в обеих выгрузках продаж.

INSERT INTO orders (user_id, order_number, created_at, status)
SELECT u.id, src.order_number, src.order_created_at, src.order_status
FROM (
    SELECT order_number, order_created_at, order_status, user_email
    FROM raw_flight_orders
    UNION
    SELECT order_number, order_created_at, order_status, user_email
    FROM raw_hotel_orders
) AS src
JOIN users AS u ON u.email = src.user_email;

INSERT INTO payments (order_id, external_id, method, paid_at, amount)
SELECT o.id, src.payment_id, src.payment_method, src.paid_at, src.payment_amount
FROM (
    SELECT order_number, payment_id, payment_method, paid_at, payment_amount
    FROM raw_flight_orders
    UNION
    SELECT order_number, payment_id, payment_method, paid_at, payment_amount
    FROM raw_hotel_orders
) AS src
JOIN orders AS o ON o.order_number = src.order_number
WHERE src.payment_id IS NOT NULL;

-- Каждая строка исходных билетов, проживаний и отзывов переносится отдельно.

INSERT INTO tickets (order_id, passenger_id, departure_id, ticket_class, ticket_price)
SELECT o.id, p.id, d.id, r.ticket_class, r.ticket_price
FROM raw_flight_orders AS r
JOIN orders AS o ON o.order_number = r.order_number
JOIN passengers AS p ON p.passport = r.passenger_passport
JOIN flights AS f ON f.flight_no = r.flight_no
JOIN flight_departures AS d
    ON d.flight_id = f.id AND d.departure_at = r.departure_at;

INSERT INTO hotel_stays (order_id, hotel_id, check_in, check_out, guests)
SELECT o.id, h.id, r.check_in, r.check_out, r.guests
FROM raw_hotel_orders AS r
JOIN orders AS o ON o.order_number = r.order_number
JOIN countries AS country ON country.name = r.hotel_country
JOIN cities AS city ON city.country_id = country.id AND city.name = r.hotel_city
JOIN hotels AS h ON h.city_id = city.id AND h.name = r.hotel_name;

INSERT INTO reviews (user_id, hotel_id, rating, review_text, reviewed_at)
SELECT u.id, h.id, r.rating, r.review_text, r.reviewed_at
FROM raw_reviews AS r
JOIN users AS u ON u.email = r.user_email
JOIN cities AS city ON city.name = r.hotel_city
JOIN hotels AS h ON h.city_id = city.id AND h.name = r.hotel_name;
