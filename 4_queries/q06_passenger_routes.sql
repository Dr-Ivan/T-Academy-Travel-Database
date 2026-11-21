-- q06. Маршруты пассажира
--
-- Выведите все билеты пассажира с паспортом 4510 123456 в порядке вылета:
-- время вылета, номер рейса, IATA и город вылета, IATA и город прилёта, класс
-- билета. Паспорт указан в том формате, в котором он хранится в исходных
-- данных raw.
--
-- Параметры:
--   passport = 4510 123456
--
-- Вывод (колонки строго в этом порядке): departure_at, flight_no, from_iata,
-- from_city, to_iata, to_city, ticket_class
-- Сортировка: departure_at
-- Баллы: 10
--

SELECT
    d.departure_at,
    f.flight_no,
    origin.iata AS from_iata,
    origin_city.name AS from_city,
    destination.iata AS to_iata,
    destination_city.name AS to_city,
    t.ticket_class
FROM passengers AS p
JOIN tickets AS t ON t.passenger_id = p.id
JOIN flight_departures AS d ON d.id = t.departure_id
JOIN flights AS f ON f.id = d.flight_id
JOIN airports AS origin ON origin.id = d.from_airport_id
JOIN cities AS origin_city ON origin_city.id = origin.city_id
JOIN airports AS destination ON destination.id = d.to_airport_id
JOIN cities AS destination_city ON destination_city.id = destination.city_id
WHERE p.passport = '4510 123456'
ORDER BY d.departure_at;
