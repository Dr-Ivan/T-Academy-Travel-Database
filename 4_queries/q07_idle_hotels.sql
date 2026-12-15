-- q07. Отели без заездов
--
-- Выведите отели, в которых не было ни одного заезда с 1 по 30 сентября 2026
-- года включительно: название отеля и город. Отели вообще без проживаний тоже
-- входят.
--
-- Параметры:
--   check_in_from = 2026-09-01
--   check_in_to = 2026-09-30
--
-- Вывод (колонки строго в этом порядке): hotel_name, city_name
-- Сортировка: hotel_name
-- Баллы: 10
--

SELECT
    h.name AS hotel_name,
    c.name AS city_name
FROM hotels AS h
JOIN cities AS c ON c.id = h.city_id
WHERE NOT EXISTS (
    SELECT 1
    FROM hotel_stays AS s
    WHERE s.hotel_id = h.id
      AND s.check_in BETWEEN DATE '2026-09-01' AND DATE '2026-09-30'
)
ORDER BY hotel_name;
