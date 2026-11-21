-- q03. Московские рейсы октября
--
-- Выведите рейсы, вылетающие из московских аэропортов (SVO, DME, VKO) за
-- период с 1 по 31 октября 2026 года включительно с базовой ценой от 5000 до
-- 15000 включительно: номер рейса, время вылета, IATA вылета и прилёта,
-- базовая цена.
--
-- Параметры:
--   iata = SVO, DME, VKO
--   date_from = 2026-10-01
--   date_to = 2026-10-31
--   price_min = 5000
--   price_max = 15000
--
-- Вывод (колонки строго в этом порядке): flight_no, departure_at, from_iata,
-- to_iata, base_price
-- Сортировка: departure_at, flight_no
-- Баллы: 5
--

SELECT
    f.flight_no,
    d.departure_at,
    origin.iata AS from_iata,
    destination.iata AS to_iata,
    d.base_price
FROM flight_departures AS d
JOIN flights AS f ON f.id = d.flight_id
JOIN airports AS origin ON origin.id = d.from_airport_id
JOIN airports AS destination ON destination.id = d.to_airport_id
WHERE origin.iata IN ('SVO', 'DME', 'VKO')
  AND d.departure_at >= TIMESTAMP '2026-10-01 00:00:00'
  AND d.departure_at < TIMESTAMP '2026-11-01 00:00:00'
  AND d.base_price BETWEEN 5000 AND 15000
ORDER BY d.departure_at, f.flight_no;
