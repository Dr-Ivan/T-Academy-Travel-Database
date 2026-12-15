-- d03. Удаление отзывов без проживания
--
-- Удалите отзывы пользователей, которые ни разу не жили в отеле, о котором
-- оставили отзыв (используйте DELETE с подзапросом). Заказы учитываются в
-- любом статусе заказа.
--

DELETE FROM reviews AS r
WHERE NOT EXISTS (
    SELECT DISTINCT 1
    FROM hotel_stays AS s
    JOIN orders AS o ON o.id = s.order_id
    WHERE o.user_id = r.user_id
      AND s.hotel_id = r.hotel_id
);
