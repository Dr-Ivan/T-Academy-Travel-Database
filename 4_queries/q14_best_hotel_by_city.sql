-- q14. Лучший отель города
--
-- Для каждого города выведите отель с наивысшей средней оценкой отзывов
-- (округлите среднюю до 2 знаков). Если лучших несколько с одинаковой оценкой,
-- выведите все. Сравнивайте точные средние, округляйте только при выводе;
-- отели без отзывов и города без отзывов не выводятся.
--
-- Вывод (колонки строго в этом порядке): city_name, hotel_name, avg_rating
-- Сортировка: city_name, hotel_name
-- Баллы: 15
--

WITH ranked_hotels AS (
    SELECT
        h.city_id,
        h.name AS hotel_name,
        AVG(r.rating) AS mean_rating,
        RANK() OVER (
            PARTITION BY h.city_id
            ORDER BY AVG(r.rating) DESC
        ) AS rating_rank
    FROM hotels AS h
    JOIN reviews AS r ON r.hotel_id = h.id
    GROUP BY h.city_id, h.id, h.name
)
SELECT
    c.name AS city_name,
    ranked.hotel_name,
    ROUND(ranked.mean_rating, 2) AS avg_rating
FROM ranked_hotels AS ranked
JOIN cities AS c ON c.id = ranked.city_id
WHERE ranked.rating_rank = 1
ORDER BY city_name, hotel_name;
