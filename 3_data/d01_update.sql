-- d01. Отмена неоплаченных заказов
--
-- Переведите в статус cancelled все заказы в статусе created без оплаты,
-- созданные раньше 2026-10-01. Оплаченные и более новые заказы затрагивать
-- нельзя.
--

UPDATE orders AS o
SET status = 'cancelled'
WHERE o.status = 'created'
  AND o.created_at < TIMESTAMP '2026-10-01 00:00:00'
  AND NOT EXISTS (
      SELECT DISTINCT 1
      FROM payments AS p
      WHERE p.order_id = o.id
  );
