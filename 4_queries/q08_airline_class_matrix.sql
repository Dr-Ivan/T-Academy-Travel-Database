-- q08. Матрица авиакомпания × класс
--
-- Постройте матрицу «авиакомпания × класс билета» (economy, comfort,
-- business): для каждой пары выведите число проданных билетов, включая нули.
-- Учитываются все билеты независимо от статуса заказа.
--
-- Параметры:
--   classes = economy, comfort, business
--
-- Вывод (колонки строго в этом порядке): airline_name, ticket_class,
-- tickets_count
-- Сортировка: airline_name, ticket_class
-- Баллы: 10
--

SELECT
    a.name AS airline_name,
    classes.ticket_class,
    COUNT(t.id) AS tickets_count
FROM airlines AS a
CROSS JOIN (VALUES ('economy'), ('comfort'), ('business')) AS classes(ticket_class)
LEFT JOIN flights AS f ON f.airline_id = a.id
LEFT JOIN flight_departures AS d ON d.flight_id = f.id
LEFT JOIN tickets AS t
    ON t.departure_id = d.id AND t.ticket_class = classes.ticket_class
GROUP BY a.id, a.name, classes.ticket_class
ORDER BY airline_name, classes.ticket_class;
