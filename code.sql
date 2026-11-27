SELECT s.*
FROM students s
JOIN groups g ON s.group_number = g.group_number
WHERE AGE(CURRENT_DATE, s.birth_date) > INTERVAL '18 years'
  AND g.study_form = 'Платная';

SELECT s.last_name, s.first_name, s.phone
FROM students s
JOIN groups g ON s.group_number = g.group_number
WHERE g.study_form = 'Бюджетная'
  AND g.course = 1;

SELECT s.student_id, s.group_number, s.last_name, s.first_name, s.middle_name, s.birth_date, s.phone, s.address
INTO selected_students
FROM students s
JOIN groups g ON s.group_number = g.group_number
WHERE AGE(CURRENT_DATE, s.birth_date) > INTERVAL '18 years'
  AND g.study_form = 'Платная';

INSERT INTO selected_students (student_id, group_number, last_name, first_name, middle_name, birth_date, phone, address)
SELECT student_id, group_number, last_name, first_name, middle_name, birth_date, phone, address
FROM students
WHERE phone IS NULL OR TRIM(phone) = '';

UPDATE selected_students
SET address = CONCAT('Московская область, ', address)
WHERE address IS NOT NULL
  AND address NOT ILIKE '%Москва%';

DELETE FROM selected_students
WHERE address IS NULL OR TRIM(address) = '';

SELECT 
    g.course,
    COUNT(s.student_id) AS students_count
FROM groups g
LEFT JOIN students s ON g.group_number = s.group_number
GROUP BY g.course
ORDER BY g.course;