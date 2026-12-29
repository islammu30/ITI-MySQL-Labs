-- ============================================================
-- ITI | Open Source Department | MySQL
-- Lab 3: Gradebook Database
-- Topics: Transactions, Built-in Functions, Joins & Partitioning
-- Database: iti_grading_db
--
-- Prerequisite:
--   Complete Lab 1 and Lab 2 first.
--
-- Notes:
--   1. Run this script section by section, not blindly from top to bottom.
--   2. Q2 is intentionally rolled back.
--   3. Q3 commits only the first two exam results.
--   4. Q4 demonstrates that DDL (CREATE TABLE) causes an implicit commit.
--   5. Q17 removes the selected partition and all rows inside it.
--   6. MariaDB partitioned tables have restrictions; the partitioning
--      column is included in the primary key, and no foreign keys are used.
-- ============================================================


USE iti_grading_db;


-- ============================================================
-- PART 1: TRANSACTIONS
-- ============================================================

-- ------------------------------------------------------------
-- Q1. Insert a new student and exam results as one transaction,
--     then COMMIT the transaction.
-- ------------------------------------------------------------

START TRANSACTION;

INSERT INTO Student
    (gender, email, address, track_id, birth_date, first_name, last_name)
VALUES
    ('Male', 'ali.lab@example.com', 'Assiut', 1, '2002-06-15', 'Ali', 'Mohamed');

SET @new_student_id = LAST_INSERT_ID();

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES
    ('2026-12-29', 85, @new_student_id, 1),
    ('2026-12-29', 90, @new_student_id, 2);

COMMIT;

-- Verify Q1:
SELECT *
FROM Student
WHERE email = 'ali.lab@example.com';

SELECT *
FROM Exam_Result
WHERE stud_id = @new_student_id;


-- ------------------------------------------------------------
-- Q2. Repeat the previous operation, but ROLLBACK it.
--     The student and exam results should not be saved.
-- ------------------------------------------------------------

START TRANSACTION;

INSERT INTO Student
    (gender, email, address, track_id, birth_date, first_name, last_name)
VALUES
    ('Male', 'omar.rollback@example.com', 'Assiut', 1, '2001-08-10', 'Omar', 'Ahmed');

SET @rollback_student_id = LAST_INSERT_ID();

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES
    ('2026-12-29', 75, @rollback_student_id, 1),
    ('2026-12-29', 88, @rollback_student_id, 2);

ROLLBACK;

-- Verify Q2: both queries should return an empty result.
SELECT *
FROM Student
WHERE email = 'omar.rollback@example.com';

SELECT *
FROM Exam_Result
WHERE stud_id = @rollback_student_id;


-- ------------------------------------------------------------
-- Q3. Insert three exam results, create a SAVEPOINT after the
--     second result, roll back to it, then COMMIT.
--     Only the first two exam results should be saved.
-- ------------------------------------------------------------

START TRANSACTION;

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES ('2026-12-20', 80, 2, 1);

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES ('2026-12-21', 90, 2, 2);

SAVEPOINT after_second;

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES ('2026-12-22', 70, 2, 3);

ROLLBACK TO SAVEPOINT after_second;

COMMIT;

-- Verify Q3: the first two inserted results should exist.
SELECT *
FROM Exam_Result
WHERE stud_id = 2
  AND exam_date IN ('2026-12-20', '2026-12-21', '2026-12-22')
ORDER BY exam_date;


-- ------------------------------------------------------------
-- Q4. Demonstrate autocommit and the implicit commit caused by
--     a DDL statement (CREATE TABLE).
-- ------------------------------------------------------------

-- First attempt: UPDATE followed by ROLLBACK.
SET autocommit = 0;

UPDATE Exam_Result
SET score = 60
WHERE result_id = 1;

ROLLBACK;

-- Verify: the score should return to its value before the UPDATE.
SELECT result_id, score
FROM Exam_Result
WHERE result_id = 1;


-- Second attempt: UPDATE, then CREATE TABLE, then ROLLBACK.
-- CREATE TABLE causes an implicit COMMIT in MariaDB/MySQL.
-- Therefore, the UPDATE is committed before ROLLBACK is executed.

UPDATE Exam_Result
SET score = 60
WHERE result_id = 1;

CREATE TABLE IF NOT EXISTS transaction_test (
    id INT PRIMARY KEY,
    name VARCHAR(50)
);

ROLLBACK;

-- Verify: the UPDATE remains committed because CREATE TABLE
-- implicitly committed the transaction.
SELECT result_id, score
FROM Exam_Result
WHERE result_id = 1;

-- Restore the original score from the Lab 1 sample data.
-- The original score of result_id = 1 was 85.
UPDATE Exam_Result
SET score = 85
WHERE result_id = 1;

COMMIT;

-- Return to the default autocommit behavior.
SET autocommit = 1;


-- ============================================================
-- PART 2: BUILT-IN FUNCTIONS
-- ============================================================

-- ------------------------------------------------------------
-- Q5. Display the exam date as day, month name, and year.
--     Example: 08 February 2026.
-- ------------------------------------------------------------

SELECT
    DATE_FORMAT(exam_date, '%d %M %Y') AS formatted_exam_date
FROM Exam_Result;


-- ------------------------------------------------------------
-- Q6. Display each student's full name in uppercase and age.
-- ------------------------------------------------------------

SELECT
    UPPER(CONCAT(first_name, ' ', last_name)) AS full_name,
    TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS age
FROM Student;


-- ------------------------------------------------------------
-- Q7. Display students' names, rounded exam scores, and birth year.
-- ------------------------------------------------------------

SELECT
    CONCAT(Student.first_name, ' ', Student.last_name) AS student_name,
    ROUND(Exam_Result.score) AS rounded_score,
    YEAR(Student.birth_date) AS birth_year
FROM Student
JOIN Exam_Result
    ON Student.stud_id = Exam_Result.stud_id;


-- ------------------------------------------------------------
-- Q8. Add a new exam result using NOW() for the date column.
--     exam_date is DATE, so the time part is not stored.
-- ------------------------------------------------------------

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES (NOW(), 95, 2, 1);

-- Verify Q8:
SELECT *
FROM Exam_Result
WHERE stud_id = 2
ORDER BY result_id DESC
LIMIT 1;


-- ------------------------------------------------------------
-- Q9. Display each exam score with Pass or Fail (pass mark = 50).
-- ------------------------------------------------------------

SELECT
    result_id,
    score,
    IF(score >= 50, 'Pass', 'Fail') AS exam_status
FROM Exam_Result;


-- ============================================================
-- PART 3: JOINS
-- ============================================================

-- ------------------------------------------------------------
-- Q10. Display each student's name with their track name.
-- ------------------------------------------------------------

SELECT
    CONCAT(Student.first_name, ' ', Student.last_name) AS student_name,
    Track.name AS track_name
FROM Student
JOIN Track
    ON Student.track_id = Track.track_id;


-- ------------------------------------------------------------
-- Q11. Display every track and its number of students,
--      including tracks that have no students.
-- ------------------------------------------------------------

SELECT
    Track.name AS track_name,
    COUNT(Student.stud_id) AS student_count
FROM Track
LEFT JOIN Student
    ON Track.track_id = Student.track_id
GROUP BY Track.track_id, Track.name;


-- ------------------------------------------------------------
-- Q12. Display student name, course name, and exam score,
--      sorted by student name.
-- ------------------------------------------------------------

SELECT
    CONCAT(Student.first_name, ' ', Student.last_name) AS student_name,
    Course.name AS course_name,
    Exam_Result.score
FROM Student
JOIN Exam_Result
    ON Student.stud_id = Exam_Result.stud_id
JOIN Course
    ON Exam_Result.course_id = Course.course_id
ORDER BY Student.first_name, Student.last_name;


-- ------------------------------------------------------------
-- Q13. Display students who have not taken any exam yet.
-- ------------------------------------------------------------

SELECT
    Student.stud_id,
    Student.first_name,
    Student.last_name
FROM Student
LEFT JOIN Exam_Result
    ON Student.stud_id = Exam_Result.stud_id
WHERE Exam_Result.result_id IS NULL;


-- ------------------------------------------------------------
-- Q14. Display the courses of one track (Open Source) and
--      the average score of each course for students in that track.
-- ------------------------------------------------------------

SELECT
    Track.name AS track_name,
    Course.name AS course_name,
    AVG(Exam_Result.score) AS average_score
FROM Track
JOIN Track_Course
    ON Track.track_id = Track_Course.track_id
JOIN Course
    ON Track_Course.course_id = Course.course_id
LEFT JOIN Student
    ON Student.track_id = Track.track_id
LEFT JOIN Exam_Result
    ON Exam_Result.stud_id = Student.stud_id
   AND Exam_Result.course_id = Course.course_id
WHERE Track.name = 'Open Source'
GROUP BY Track.track_id, Track.name, Course.course_id, Course.name;


-- ============================================================
-- PART 4: PARTITIONING
-- ============================================================

-- ------------------------------------------------------------
-- Q15. Create exams_archive with the same data columns as
--      Exam_Result, partitioned by exam year, then copy the data.
--
--      The primary key includes exam_date because MariaDB requires
--      every unique key to include the partitioning column.
-- ------------------------------------------------------------

CREATE TABLE exams_archive (
    result_id INT NOT NULL,
    exam_date DATE NOT NULL,
    score DECIMAL(5,2),
    stud_id INT,
    course_id INT,
    PRIMARY KEY (result_id, exam_date)
)
PARTITION BY RANGE (YEAR(exam_date)) (
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION p2026 VALUES LESS THAN (2027),
    PARTITION p2027 VALUES LESS THAN (2028),
    PARTITION pmax VALUES LESS THAN MAXVALUE
);

INSERT INTO exams_archive (result_id, exam_date, score, stud_id, course_id)
SELECT result_id, exam_date, score, stud_id, course_id
FROM Exam_Result;

-- Verify Q15:
SELECT * FROM exams_archive;


-- ------------------------------------------------------------
-- Q16. Display only the rows stored in partition p2025.
-- ------------------------------------------------------------

SELECT *
FROM exams_archive PARTITION (p2025);


-- ------------------------------------------------------------
-- Q17. Drop the oldest partition and check which rows were removed.
--      DROP PARTITION permanently removes all rows in that partition.
-- ------------------------------------------------------------

ALTER TABLE exams_archive
DROP PARTITION p2024;

-- Verify the remaining rows:
SELECT * FROM exams_archive;


-- ------------------------------------------------------------
-- Q18. Create a table partitioned by LIST on track_id.
--      Then try inserting a student whose track_id is not listed.
--      The INSERT is expected to fail because track_id = 3 has
--      no matching partition.
--
--      This demonstration table has no foreign key because
--      partitioned MariaDB/InnoDB tables do not support foreign keys.
-- ------------------------------------------------------------

CREATE TABLE students_by_track (
    stud_id INT NOT NULL,
    track_id INT NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    PRIMARY KEY (stud_id, track_id)
)
PARTITION BY LIST (track_id) (
    PARTITION p_open_source VALUES IN (1),
    PARTITION p_dotnet VALUES IN (2)
);

-- Valid examples:
INSERT INTO students_by_track (stud_id, track_id, first_name, last_name)
VALUES
    (1, 1, 'Ahmed', 'Hassan'),
    (2, 2, 'Omar', 'Khaled');

-- Expected error: no partition accepts track_id = 3.
-- Run this statement separately to observe the error.
INSERT INTO students_by_track (stud_id, track_id, first_name, last_name)
VALUES (100, 3, 'Test', 'Student');

-- Verify the rows accepted by the defined partitions:
SELECT * FROM students_by_track;


-- ============================================================
-- END OF LAB 3
-- ============================================================
