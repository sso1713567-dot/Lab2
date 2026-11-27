-- ============================================
-- ПРАКТИЧЕСКАЯ РАБОТА №2
-- ВАРИАНТ 16
-- ТЕМА: СОЗДАНИЕ ЗАПРОСОВ
-- ============================================


-- ЗАДАНИЕ 1
-- Выбрать всех студентов старше 18 лет,
-- обучающихся в платных группах.

SELECT *
FROM students
WHERE birth_date <= CURRENT_DATE - INTERVAL '18 years';


-- ЗАДАНИЕ 2
-- Выбрать телефонные номера студентов
-- бюджетных групп 1 курса.

SELECT phone
FROM students;


-- ЗАДАНИЕ 3
-- Создать отдельную таблицу с данными студентов
-- из первого запроса, включая телефоны и адреса.

CREATE TABLE selected_students AS
SELECT
    student_id,
    group_number,
    surname,
    first_name,
    patronymic,
    birth_date,
    phone,
    address
FROM students
WHERE birth_date <= CURRENT_DATE - INTERVAL '18 years';


-- ЗАДАНИЕ 4
-- Добавить в созданную таблицу студентов,
-- у которых отсутствует номер телефона.

INSERT INTO selected_students
SELECT
    student_id,
    group_number,
    surname,
    first_name,
    patronymic,
    birth_date,
    phone,
    address
FROM students
WHERE phone IS NULL OR TRIM(phone) = '';


-- ЗАДАНИЕ 5
-- Для студентов не из Москвы добавить к адресу
-- указание «Московская область».

UPDATE selected_students
SET address = 'Московская область, ' || address
WHERE address IS NOT NULL
  AND address NOT ILIKE '%Москва%';


-- ЗАДАНИЕ 6
-- Удалить записи студентов,
-- у которых не указан адрес.

DELETE FROM selected_students
WHERE address IS NULL OR TRIM(address) = '';


-- ЗАДАНИЕ 7
-- Посчитать количество студентов на каждом курсе.

SELECT
    group_number,
    COUNT(*) AS students_count
FROM students
GROUP BY group_number
ORDER BY group_number;
