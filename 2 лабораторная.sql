-- Лабораторная работа № 2 «Создание запросов»
-- Вариант 16
-- СУБД: PostgreSQL
--
-- Используемые таблицы:
-- students(student_id, group_number, last_name, first_name, middle_name,
--          birth_date, phone, address)
-- groups(group_number, study_form, course)
--
-- В groups.study_form используются значения: 'Платная' и 'Бюджетная'.
-- Запускайте скрипт по порядку. В начале удаляется только созданная этой
-- работой таблица selected_students, чтобы скрипт можно было выполнить повторно.


-- =========================================================
-- ЗАДАНИЕ 1
-- Выбрать всех студентов старше 18 лет, обучающихся в платных группах.
-- =========================================================

SELECT
    s.student_id,
    s.last_name,
    s.first_name,
    s.middle_name,
    s.birth_date,
    s.group_number,
    g.course,
    s.phone,
    s.address
FROM students AS s
JOIN groups AS g
    ON g.group_number = s.group_number
WHERE g.study_form = 'Платная'
  AND s.birth_date <= CURRENT_DATE - INTERVAL '18 years'
ORDER BY s.last_name, s.first_name;


-- =========================================================
-- ЗАДАНИЕ 2
-- Выбрать телефонные номера всех студентов бюджетных групп 1 курса.
-- =========================================================

SELECT
    s.phone
FROM students AS s
JOIN groups AS g
    ON g.group_number = s.group_number
WHERE g.study_form = 'Бюджетная'
  AND g.course = 1
  AND s.phone IS NOT NULL
ORDER BY s.phone;


-- =========================================================
-- ЗАДАНИЕ 3
-- Создать таблицу на основе запроса № 1,
-- добавив в неё номера телефонов и адреса студентов.
-- =========================================================

DROP TABLE IF EXISTS selected_students;

CREATE TABLE selected_students AS
SELECT
    s.student_id,
    s.last_name,
    s.first_name,
    s.middle_name,
    s.birth_date,
    s.group_number,
    g.course,
    g.study_form,
    s.phone,
    s.address
FROM students AS s
JOIN groups AS g
    ON g.group_number = s.group_number
WHERE g.study_form = 'Платная'
  AND s.birth_date <= CURRENT_DATE - INTERVAL '18 years';


-- Проверка содержимого созданной таблицы
SELECT *
FROM selected_students
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 4
-- Добавить в созданную таблицу студентов,
-- у которых отсутствует номер телефона.
-- Проверка NOT EXISTS предотвращает повторное добавление студента.
-- =========================================================

INSERT INTO selected_students (
    student_id,
    last_name,
    first_name,
    middle_name,
    birth_date,
    group_number,
    course,
    study_form,
    phone,
    address
)
SELECT
    s.student_id,
    s.last_name,
    s.first_name,
    s.middle_name,
    s.birth_date,
    s.group_number,
    g.course,
    g.study_form,
    s.phone,
    s.address
FROM students AS s
JOIN groups AS g
    ON g.group_number = s.group_number
WHERE s.phone IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM selected_students AS ss
      WHERE ss.student_id = s.student_id
  );


-- Проверка результата задания № 4
SELECT *
FROM selected_students
WHERE phone IS NULL
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 5
-- Для всех студентов не из Москвы добавить к адресу
-- текст «Московская область».
-- =========================================================

UPDATE selected_students
SET address = 'Московская область, ' || address
WHERE address IS NOT NULL
  AND address NOT ILIKE '%Москва%'
  AND address NOT ILIKE '%Московская область%';


-- Проверка результата задания № 5
SELECT student_id, last_name, first_name, address
FROM selected_students
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 6
-- Удалить из созданной таблицы записи студентов,
-- у которых не указан адрес.
-- =========================================================

DELETE FROM selected_students
WHERE address IS NULL
   OR BTRIM(address) = '';


-- Проверка результата задания № 6
SELECT *
FROM selected_students
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 7
-- Посчитать количество студентов на каждом курсе.
-- Используется агрегатная функция COUNT() и группировка GROUP BY.
-- =========================================================

SELECT
    g.course AS course,
    COUNT(s.student_id) AS students_count
FROM students AS s
JOIN groups AS g
    ON g.group_number = s.group_number
GROUP BY g.course
ORDER BY g.course;


-- =========================================================
-- ДОПОЛНИТЕЛЬНО: итоговая проверка созданной таблицы
-- =========================================================

SELECT
    COUNT(*) AS total_records_in_selected_students
FROM selected_students;
