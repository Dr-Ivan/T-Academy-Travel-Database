-- q13. Первые заказы
--
-- Для каждого пользователя, сделавшего заказы, выведите его самый первый
-- заказ: email, номер заказа, дата создания. При равенстве created_at берите
-- заказ с меньшим номером.
--
-- Вывод (колонки строго в этом порядке): user_email, order_number, created_at
-- Сортировка: user_email
-- Баллы: 10
--

WITH ranked_orders AS (
    SELECT
        o.user_id,
        o.order_number,
        o.created_at,
        ROW_NUMBER() OVER (
            PARTITION BY o.user_id
            ORDER BY o.created_at, o.order_number
        ) AS order_rank
    FROM orders AS o
)
SELECT
    u.email AS user_email,
    r.order_number,
    r.created_at
FROM ranked_orders AS r
JOIN users AS u ON u.id = r.user_id
WHERE r.order_rank = 1
ORDER BY user_email;
