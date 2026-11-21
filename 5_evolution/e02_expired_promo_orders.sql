-- e02. Просроченные промокоды
--
-- Выведите заказы, в которых промокод применён после окончания срока его
-- действия: номер заказа, код, дата и время создания заказа и дата окончания
-- действия. valid_until — дата (DATE); промокод действует до конца дня
-- valid_until включительно, поэтому заказ, созданный в день valid_until в
-- любое время, не просрочен, а созданный на следующий день или позже —
-- просрочен.
--
-- Вывод (колонки строго в этом порядке): order_number, promo_code, created_at,
-- valid_until
-- Сортировка: order_number
--

SELECT
    o.order_number,
    pc.code AS promo_code,
    o.created_at,
    pc.valid_until
FROM orders AS o
JOIN promo_codes AS pc ON pc.id = o.promo_code_id
WHERE CAST(o.created_at AS DATE) > pc.valid_until
ORDER BY o.order_number;
