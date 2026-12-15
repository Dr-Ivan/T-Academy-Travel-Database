-- Вопрос: Сколько заказов оплачено в каждой категории (только перелёт, только проживание, обе услуги) и каковы сумма оплат и средний чек в каждой из них?
--
-- Требование: запрос должен использовать JOIN.
-- Свои запросы не должны использовать таблицы и колонки промокодов: во втором прогоне smoke alter.sql не выполняется.
--

WITH paid_orders AS (
    SELECT
        p.amount,
        EXISTS (
            SELECT 1
            FROM tickets AS t
            WHERE t.order_id = o.id
        ) AS has_flight,
        EXISTS (
            SELECT 1
            FROM hotel_stays AS s
            WHERE s.order_id = o.id
        ) AS has_stay
    FROM orders AS o
    JOIN payments AS p ON p.order_id = o.id
    WHERE o.status = 'paid'
)
SELECT
    CASE
        WHEN has_flight AND has_stay THEN 'flight_and_hotel'
        WHEN has_flight THEN 'flight_only'
        ELSE 'hotel_only'
    END AS order_type,
    COUNT(*) AS orders_count,
    SUM(amount) AS total_paid,
    ROUND(AVG(amount), 2) AS avg_order_amount
FROM paid_orders
WHERE has_flight OR has_stay
GROUP BY order_type
ORDER BY total_paid DESC, order_type;
