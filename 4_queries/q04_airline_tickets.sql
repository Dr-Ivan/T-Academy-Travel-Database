-- q04. Билеты по авиакомпаниям
--
-- Для каждой авиакомпании выведите название, число проданных билетов и среднюю
-- цену билета (округлите до 2 знаков). Авиакомпании без билетов тоже должны
-- попасть в результат. Учитываются все билеты независимо от статуса заказа. У
-- авиакомпании без билетов tickets_count = 0, avg_ticket_price = NULL.
--
-- Вывод (колонки строго в этом порядке): airline_name, tickets_count,
-- avg_ticket_price
-- Сортировка: airline_name
-- Баллы: 10
--

SELECT
    a.name AS airline_name,
    COUNT(t.id) AS tickets_count,
    ROUND(AVG(t.ticket_price), 2) AS avg_ticket_price
FROM airlines AS a
LEFT JOIN flights AS f ON f.airline_id = a.id
LEFT JOIN flight_departures AS d ON d.flight_id = f.id
LEFT JOIN tickets AS t ON t.departure_id = d.id
GROUP BY a.id, a.name
ORDER BY airline_name;
