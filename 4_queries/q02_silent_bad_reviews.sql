-- q02. Молчаливые низкие оценки
--
-- Выведите отзывы без текста с оценкой не выше 2, оставленные пользователями с
-- email вида «…@tmail.test»: email пользователя, название отеля, оценка и дата
-- отзыва. Текст отзыва отсутствует (NULL).
--
-- Параметры:
--   email_like = %@tmail.test
--   max_rating = 2
--
-- Вывод (колонки строго в этом порядке): user_email, hotel_name, rating,
-- reviewed_at
-- Сортировка: reviewed_at, user_email
-- Баллы: 5
--

SELECT
    u.email AS user_email,
    h.name AS hotel_name,
    r.rating,
    r.reviewed_at
FROM reviews AS r
JOIN users AS u ON u.id = r.user_id
JOIN hotels AS h ON h.id = r.hotel_id
WHERE r.review_text IS NULL
  AND r.rating <= 2
  AND u.email LIKE '%@tmail.test'
ORDER BY r.reviewed_at, u.email;
