-- e01. Использование промокодов
--
-- Для каждого промокода выведите код, скидку в процентах, число заказов с этим
-- промокодом (независимо от оплаты и статуса заказа) и суммарную скидку:
-- ROUND(сумма по оплаченным заказам (сумма оплаты × процент / 100), 2);
-- оплаченный заказ — заказ со статусом paid, у него есть оплата. У
-- неиспользованного промокода число применений равно 0, суммарная скидка — 0;
-- если промокод применён только к неоплаченным заказам, суммарная скидка — 0.
--
-- Вывод (колонки строго в этом порядке): promo_code, discount_percent,
-- uses_count, total_discount
-- Сортировка: promo_code
-- Колонки с нулём: total_discount. Если значения нет, выведите 0 (NULL тоже
-- допустим).
--

SELECT
    pc.code AS promo_code,
    pc.discount_percent,
    COUNT(o.id) AS uses_count,
    ROUND(COALESCE(SUM(p.amount * pc.discount_percent / 100.0), 0), 2) AS total_discount
FROM promo_codes AS pc
LEFT JOIN orders AS o ON o.promo_code_id = pc.id
LEFT JOIN payments AS p ON p.order_id = o.id AND o.status = 'paid'
GROUP BY pc.id, pc.code, pc.discount_percent
ORDER BY promo_code;
