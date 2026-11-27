-- ПРАКТИЧЕСКАЯ РАБОТА №2
-- ВАРИАНТ 16


-- =========================================================
-- ЗАДАНИЕ 1
-- Выбрать всех студентов старше 18 лет,
-- обучающихся в платных группах.
-- =========================================================

SELECT s.*
FROM students s
JOIN groups g ON s.group_number = g.group_number
WHERE AGE(CURRENT_DATE, s.birth_date) > INTERVAL '18 years'
  AND g.study_form = 'Платная';


-- =========================================================
-- ЗАДАНИЕ 2
-- Выбрать телефонные номера студентов бюджетных групп 1 курса.
-- =========================================================

SELECT s.last_name, s.first_name, s.phone
FROM students s
JOIN groups g ON s.group_number = g.group_number
WHERE g.study_form = 'Бюджетная'
  AND g.course = 1;


-- =========================================================
-- ЗАДАНИЕ 3
-- Создать таблицу с данными студентов из запроса № 1,
-- включая номера телефонов и адреса.
-- =========================================================

DROP TABLE IF EXISTS selected_students;

CREATE TABLE selected_students AS
SELECT
    s.student_id,
    s.group_number,
    s.last_name,
    s.first_name,
    s.middle_name,
    s.birth_date,
    s.phone,
    s.address
FROM students s
JOIN groups g ON s.group_number = g.group_number
WHERE AGE(CURRENT_DATE, s.birth_date) > INTERVAL '18 years'
  AND g.study_form = 'Платная';


-- =========================================================
-- ЗАДАНИЕ 4
-- Добавить в созданную таблицу студентов,
-- у которых отсутствует номер телефона.
-- Повторно уже добавленных студентов не добавляем.
-- =========================================================

INSERT INTO selected_students
    (student_id, group_number, last_name, first_name,
     middle_name, birth_date, phone, address)
SELECT
    s.student_id,
    s.group_number,
    s.last_name,
    s.first_name,
    s.middle_name,
    s.birth_date,
    s.phone,
    s.address
FROM students s
WHERE (s.phone IS NULL OR TRIM(s.phone) = '')
  AND NOT EXISTS (
      SELECT 1
      FROM selected_students ss
      WHERE ss.student_id = s.student_id
  );


-- =========================================================
-- ЗАДАНИЕ 5
-- Для студентов не из Москвы добавить к адресу
-- текст «Московская область».
-- =========================================================

UPDATE selected_students
SET address = CONCAT('Московская область, ', address)
WHERE address IS NOT NULL
  AND address NOT ILIKE '%Москва%';


-- =========================================================
-- ЗАДАНИЕ 6
-- Удалить из созданной таблицы записи студентов,
-- у которых не указан адрес.
-- =========================================================

DELETE FROM selected_students
WHERE address IS NULL OR TRIM(address) = '';


-- =========================================================
-- ЗАДАНИЕ 7
-- Посчитать количество студентов на каждом курсе.
-- =========================================================

SELECT
    g.course,
    COUNT(s.student_id) AS students_count
FROM groups g
LEFT JOIN students s ON g.group_number = s.group_number
GROUP BY g.course
ORDER BY g.course;


