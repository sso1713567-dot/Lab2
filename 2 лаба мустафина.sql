-- ЛАБОРАТОРНАЯ РАБОТА № 2 «СОЗДАНИЕ ЗАПРОСОВ»
-- ВАРИАНТ 16
-- СУБД: PostgreSQL
--
-- ВАЖНО:
-- По предоставленному скриншоту подтверждены таблицы public.students и
-- public.groups, связь по group_number, а также поля:
-- students.student_id, students.surname, students.first_name,
-- students.group_number, groups.group_number, groups.curator.
--
-- Названия полей даты рождения, телефона, адреса, курса и формы обучения
-- на скриншоте НЕ видны. В коде ниже использованы распространённые имена:
-- students.birth_date, students.phone, students.address,
-- groups.course, groups.study_form.
-- Если в вашей базе эти поля названы иначе, замените ИМЕНА ПОЛЕЙ
-- в соответствующих местах. Значения формы обучения предполагаются
-- 'Платная' и 'Бюджетная'.
--
-- Скрипт не изменяет исходные таблицы students и groups.
-- Он создаёт/пересоздаёт только таблицу public.variant16_students.


-- =========================================================
-- ЗАДАНИЕ 1
-- Выбрать всех студентов старше 18 лет,
-- обучающихся в платных группах.
-- =========================================================

SELECT
    s.student_id,
    s.surname,
    s.first_name,
    s.group_number,
    s.birth_date
FROM public.students AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE g.study_form = 'Платная'
  AND s.birth_date < CURRENT_DATE - INTERVAL '18 years'
ORDER BY s.surname, s.first_name;


-- =========================================================
-- ЗАДАНИЕ 2
-- Выбрать телефонные номера всех студентов
-- бюджетных групп 1 курса.
-- =========================================================

SELECT
    s.phone
FROM public.students AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE g.study_form = 'Бюджетная'
  AND g.course = 1
  AND s.phone IS NOT NULL
ORDER BY s.phone;


-- =========================================================
-- ЗАДАНИЕ 3
-- Создать таблицу с данными запроса № 1,
-- добавив номера телефонов и адреса студентов.
-- =========================================================

DROP TABLE IF EXISTS public.variant16_students;

CREATE TABLE public.variant16_students AS
SELECT
    s.student_id,
    s.surname,
    s.first_name,
    s.group_number,
    s.birth_date,
    s.phone,
    s.address
FROM public.students AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE g.study_form = 'Платная'
  AND s.birth_date < CURRENT_DATE - INTERVAL '18 years';


-- Проверка созданной таблицы
SELECT *
FROM public.variant16_students
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 4
-- Добавить в созданную таблицу студентов,
-- у которых отсутствует номер телефона.
-- Добавляем студентов из исходной таблицы, которых ещё нет
-- в целевой таблице, чтобы не создавать дубликаты.
-- =========================================================

INSERT INTO public.variant16_students (
    student_id,
    surname,
    first_name,
    group_number,
    birth_date,
    phone,
    address
)
SELECT
    s.student_id,
    s.surname,
    s.first_name,
    s.group_number,
    s.birth_date,
    s.phone,
    s.address
FROM public.students AS s
WHERE s.phone IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM public.variant16_students AS v
      WHERE v.student_id = s.student_id
  );


-- Проверка добавленных студентов без телефона
SELECT *
FROM public.variant16_students
WHERE phone IS NULL
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 5
-- Для всех студентов не из Москвы добавить к адресу
-- текст «Московская область».
-- =========================================================

UPDATE public.variant16_students
SET address = 'Московская область, ' || address
WHERE address IS NOT NULL
  AND address NOT ILIKE '%Москва%'
  AND address NOT ILIKE '%Московская область%';


-- Проверка изменённых адресов
SELECT student_id, surname, first_name, address
FROM public.variant16_students
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 6
-- Удалить из созданной таблицы записи студентов,
-- у которых не указан адрес.
-- =========================================================

DELETE FROM public.variant16_students
WHERE address IS NULL
   OR BTRIM(address) = '';


-- Проверка после удаления
SELECT *
FROM public.variant16_students
ORDER BY student_id;


-- =========================================================
-- ЗАДАНИЕ 7
-- Посчитать количество студентов на каждом курсе.
-- Используются COUNT() и GROUP BY.
-- =========================================================

SELECT
    g.course AS course,
    COUNT(s.student_id) AS student_count
FROM public.students AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
GROUP BY g.course
ORDER BY g.course;


-- =========================================================
-- ДОПОЛНИТЕЛЬНАЯ ПРОВЕРКА
-- Количество записей в созданной таблице после заданий 4–6.
-- =========================================================

SELECT COUNT(*) AS total_students
FROM public.variant16_students;
