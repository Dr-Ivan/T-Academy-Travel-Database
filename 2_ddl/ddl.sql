-- Создайте схему базы данных: все таблицы, первичные и внешние ключи, ограничения
-- (UNIQUE, NOT NULL, CHECK) и типы данных по вашей ER-диаграмме.
--
-- Общее требование: оплата (payment) — отдельная сущность, а не поле заказа;
-- пассажир и пользователь — разные сущности (пассажир ≠ пользователь).
-- Правила целостности из negative_tests.sql должны обеспечиваться самой схемой.
--


-- География

CREATE TABLE countries (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL,

    CONSTRAINT uq_countries_name UNIQUE (name)
);

CREATE TABLE cities (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id INTEGER NOT NULL,
    name TEXT NOT NULL,

    CONSTRAINT uq_cities_country_name UNIQUE (country_id, name),

    -- Страну нельзя удалить, пока на нее ссылаются города.
    CONSTRAINT fk_cities_country
        FOREIGN KEY (country_id)
        REFERENCES countries (id)
        ON DELETE RESTRICT
);

CREATE TABLE airports (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_id INTEGER NOT NULL,
    iata VARCHAR(3) NOT NULL,
    name TEXT NOT NULL,

    CONSTRAINT uq_airports_iata UNIQUE (iata),

    -- Город нельзя удалить, пока в нем есть аэропорты.
    CONSTRAINT fk_airports_city
        FOREIGN KEY (city_id)
        REFERENCES cities (id)
        ON DELETE RESTRICT
);

-- Авиаперевозки

CREATE TABLE airlines (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL,

    CONSTRAINT uq_airlines_name UNIQUE (name)
);

CREATE TABLE flights (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    airline_id INTEGER NOT NULL,
    flight_no TEXT NOT NULL,

    CONSTRAINT uq_flights_flight_no UNIQUE (flight_no),

    -- Авиакомпанию нельзя удалить, пока существуют ее рейсы.
    CONSTRAINT fk_flights_airline
        FOREIGN KEY (airline_id)
        REFERENCES airlines (id)
        ON DELETE RESTRICT
);

CREATE TABLE flight_departures (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    flight_id INTEGER NOT NULL,
    from_airport_id INTEGER NOT NULL,
    to_airport_id INTEGER NOT NULL,
    departure_at TIMESTAMP NOT NULL,
    arrival_at TIMESTAMP NOT NULL,
    base_price NUMERIC(12, 2) NOT NULL,

    CONSTRAINT uq_flight_departures_flight_departure
        UNIQUE (flight_id, departure_at),

    CONSTRAINT chk_flight_departures_arrival
        CHECK (arrival_at > departure_at),

    CONSTRAINT chk_flight_departures_base_price
        CHECK (base_price > 0),

    -- Рейс сохраняется, пока существуют его конкретные вылеты.
    CONSTRAINT fk_flight_departures_flight
        FOREIGN KEY (flight_id)
        REFERENCES flights (id)
        ON DELETE RESTRICT,

    -- Аэропорты сохраняются, пока используются в расписании.
    CONSTRAINT fk_flight_departures_from_airport
        FOREIGN KEY (from_airport_id)
        REFERENCES airports (id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_flight_departures_to_airport
        FOREIGN KEY (to_airport_id)
        REFERENCES airports (id)
        ON DELETE RESTRICT
);

-- Пользователи

CREATE TABLE users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email TEXT NOT NULL,
    full_name TEXT NOT NULL,

    CONSTRAINT uq_users_email UNIQUE (email)
);

CREATE TABLE user_phones (
    user_id INTEGER NOT NULL,
    phone_type TEXT NOT NULL,
    phone_number TEXT NOT NULL,

    CONSTRAINT pk_user_phones PRIMARY KEY (user_id, phone_type),
    CONSTRAINT chk_user_phones_phone_type
        CHECK (phone_type IN ('main', 'extra')),

    -- Телефоны относятся к профилю и удаляются вместе с пользователем.
    CONSTRAINT fk_user_phones_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE
);


-- Пассажиры

CREATE TABLE passengers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    passport TEXT NOT NULL,
    full_name TEXT NOT NULL,
    birth_date DATE NOT NULL,

    CONSTRAINT uq_passengers_passport UNIQUE (passport)
);

-- Заказы

CREATE TABLE orders (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    order_number TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    status TEXT NOT NULL DEFAULT 'created',

    CONSTRAINT uq_orders_order_number UNIQUE (order_number),
    CONSTRAINT chk_orders_status
        CHECK (status IN ('created', 'paid', 'cancelled')),

    -- Заказ должен сохранять ссылку на покупателя.
    CONSTRAINT fk_orders_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT
);

-- Оплаты

CREATE TABLE payments (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    external_id TEXT NOT NULL,
    method TEXT NOT NULL,
    paid_at TIMESTAMP NOT NULL,
    amount NUMERIC(12, 2) NOT NULL,

    CONSTRAINT uq_payments_order UNIQUE (order_id),
    CONSTRAINT uq_payments_external_id UNIQUE (external_id),
    CONSTRAINT chk_payments_amount CHECK (amount > 0),

    -- Оплата относится к одному заказу и удаляется вместе с ним.
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders (id)
        ON DELETE CASCADE
);


-- Билеты

CREATE TABLE tickets (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    passenger_id INTEGER NOT NULL,
    departure_id INTEGER NOT NULL,
    ticket_class TEXT NOT NULL,
    ticket_price NUMERIC(12, 2) NOT NULL,

    CONSTRAINT chk_tickets_ticket_class
        CHECK (ticket_class IN ('economy', 'comfort', 'business')),
    CONSTRAINT chk_tickets_ticket_price CHECK (ticket_price > 0),

    -- Билет входит в заказ и удаляется вместе с ним.
    CONSTRAINT fk_tickets_order
        FOREIGN KEY (order_id)
        REFERENCES orders (id)
        ON DELETE CASCADE,

    -- Пока существует билет, он должен указывать на пассажира и конкретный вылет.
    CONSTRAINT fk_tickets_passenger
        FOREIGN KEY (passenger_id)
        REFERENCES passengers (id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_tickets_departure
        FOREIGN KEY (departure_id)
        REFERENCES flight_departures (id)
        ON DELETE RESTRICT
);

-- Отели

CREATE TABLE hotels (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    stars SMALLINT NOT NULL,
    price_per_night NUMERIC(12, 2) NOT NULL,

    CONSTRAINT uq_hotels_city_name UNIQUE (city_id, name),
    CONSTRAINT chk_hotels_stars CHECK (stars BETWEEN 1 AND 5),
    CONSTRAINT chk_hotels_price_per_night CHECK (price_per_night > 0),

    -- Город сохраняется, пока в нем есть отели.
    CONSTRAINT fk_hotels_city
        FOREIGN KEY (city_id)
        REFERENCES cities (id)
        ON DELETE RESTRICT
);

-- Проживания

CREATE TABLE hotel_stays (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    hotel_id INTEGER NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    guests INTEGER NOT NULL,

    CONSTRAINT chk_hotel_stays_dates CHECK (check_out > check_in),
    CONSTRAINT chk_hotel_stays_guests CHECK (guests > 0),

    -- Бронь входит в заказ и удаляется вместе с ним.
    CONSTRAINT fk_hotel_stays_order
        FOREIGN KEY (order_id)
        REFERENCES orders (id)
        ON DELETE CASCADE,

    -- Бронь должна сохранять ссылку на отель.
    CONSTRAINT fk_hotel_stays_hotel
        FOREIGN KEY (hotel_id)
        REFERENCES hotels (id)
        ON DELETE RESTRICT
);

--  Отзывы

CREATE TABLE reviews (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    hotel_id INTEGER NOT NULL,
    rating SMALLINT NOT NULL,
    review_text TEXT,
    reviewed_at TIMESTAMP NOT NULL,

    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),

    -- У отзыва должны сохраняться автор и отель, который он оценил.
    CONSTRAINT fk_reviews_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_reviews_hotel
        FOREIGN KEY (hotel_id)
        REFERENCES hotels (id)
        ON DELETE RESTRICT
);
