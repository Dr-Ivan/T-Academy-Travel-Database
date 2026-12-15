-- Вопрос: Сколько календарных дней проходит между последовательными оплатами заказов одного клиента?
--
-- Требование: запрос должен использовать оконную функцию (OVER).
-- Свои запросы не должны использовать таблицы и колонки промокодов: во втором прогоне smoke alter.sql не выполняется.
--

WITH payment_history AS (
    SELECT
        o.user_id,
        o.order_number,
        p.paid_at,
        LAG(o.order_number) OVER customer_payments AS previous_order_number,
        LAG(p.paid_at) OVER customer_payments AS previous_paid_at
    FROM orders AS o
    JOIN payments AS p ON p.order_id = o.id
    WHERE o.status = 'paid'
    WINDOW customer_payments AS (
        PARTITION BY o.user_id
        ORDER BY p.paid_at, o.order_number
    )
)
SELECT
    u.email AS user_email,
    h.previous_order_number,
    h.order_number,
    h.previous_paid_at,
    h.paid_at,
    h.paid_at::date - h.previous_paid_at::date AS days_between_payments
FROM payment_history AS h
JOIN users AS u ON u.id = h.user_id
WHERE h.previous_paid_at IS NOT NULL
ORDER BY u.email, h.paid_at, h.order_number;
