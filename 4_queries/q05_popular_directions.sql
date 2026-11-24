-- q05. Популярные направления
--
-- Выведите направления (город вылета, город прилёта), на которые в октябре
-- 2026 года (по дате вылета) куплено строго больше 3 билетов только в заказах
-- в статусе paid, с числом пассажиров. Сначала самые популярные.
-- passengers_count — число билетов (каждый билет — один пассажир на одном
-- рейсе); направление — пара «город вылета → город прилёта» (аэропорты одного
-- города объединяются).
--
-- Параметры:
--   departure_month = 2026-10
--   order_status = paid
--   min_passengers_exclusive = 3
--
-- Вывод (колонки строго в этом порядке): from_city, to_city, passengers_count
-- Сортировка: passengers_count DESC, from_city, to_city
-- Баллы: 10
--

SELECT
    origin_city.name AS from_city,
    destination_city.name AS to_city,
    COUNT(*) AS passengers_count
FROM tickets AS t
JOIN orders AS o ON o.id = t.order_id
JOIN flight_departures AS d ON d.id = t.departure_id
JOIN flights AS f ON f.id = d.flight_id
JOIN airports AS origin ON origin.id = f.from_airport_id
JOIN cities AS origin_city ON origin_city.id = origin.city_id
JOIN airports AS destination ON destination.id = f.to_airport_id
JOIN cities AS destination_city ON destination_city.id = destination.city_id
WHERE o.status = 'paid'
  AND d.departure_at >= TIMESTAMP '2026-10-01 00:00:00'
  AND d.departure_at < TIMESTAMP '2026-11-01 00:00:00'
GROUP BY origin_city.id, origin_city.name, destination_city.id, destination_city.name
HAVING COUNT(*) > 3
ORDER BY passengers_count DESC, from_city, to_city;
