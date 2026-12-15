-- q09. Сводка по городам
--
-- Для каждого города, где был хотя бы один вылет или хотя бы одно проживание,
-- выведите число вылетов из него и число проживаний в нём (0, если нет).
-- departures_count — число рейсов по расписанию (в исходных данных —
-- raw_flights), вылетающих из аэропортов города, включая рейсы без проданных
-- билетов; stays_count — число проживаний в отелях города в любом статусе
-- заказа.
--
-- Вывод (колонки строго в этом порядке): city_name, departures_count,
-- stays_count
-- Сортировка: city_name
-- Колонки с нулём: departures_count, stays_count. Если значения нет, выведите
-- 0 (NULL тоже допустим).
-- Баллы: 10
--

SELECT
    c.name AS city_name,
    SUM(events.departures) AS departures_count,
    SUM(events.stays) AS stays_count
FROM (
    SELECT a.city_id, 1 AS departures, 0 AS stays
    FROM flight_departures AS d
    JOIN flights AS f ON f.id = d.flight_id
    JOIN airports AS a ON a.id = f.from_airport_id

    UNION ALL

    SELECT h.city_id, 0 AS departures, 1 AS stays
    FROM hotel_stays AS s
    JOIN hotels AS h ON h.id = s.hotel_id
) AS events
JOIN cities AS c ON c.id = events.city_id
GROUP BY c.id, c.name
ORDER BY city_name;
