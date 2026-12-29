-- ============================================================
-- ITI | Open Source Department | MySQL
-- Lab 2: Gradebook Database — Changing and Querying Data
-- Database: iti_grading_db
--
-- Prerequisite:
--   Complete Lab 1 and create/populate the required tables first.
--
-- Important:
--   Run the ALTER TABLE section once on the Lab 1 database.
--   The final DELETE query can permanently delete students and,
--   because of ON DELETE CASCADE, their related phone numbers
--   and exam results. Preview the affected rows before deleting.
-- ============================================================

USE iti_grading_db;


-- ============================================================
-- A. CHANGE THE TABLE STRUCTURE
-- ============================================================

-- 1 & 2. Add birth_date, first_name and last_name.
ALTER TABLE Student
    ADD COLUMN birth_date DATE,
    ADD COLUMN first_name VARCHAR(50),
    ADD COLUMN last_name VARCHAR(50);

-- Move the existing full name into first_name and last_name.
-- This assumes each existing name contains a first and last name.
UPDATE Student
SET
    first_name = SUBSTRING_INDEX(name, ' ', 1),
    last_name = SUBSTRING_INDEX(name, ' ', -1);

-- Remove the old full-name column after copying its values.
ALTER TABLE Student
    DROP COLUMN name;


-- 3. Re-create foreign keys with ON DELETE CASCADE.

ALTER TABLE Student
    DROP FOREIGN KEY Student_ibfk_1,
    ADD CONSTRAINT fk_student_track
        FOREIGN KEY (track_id)
        REFERENCES Track(track_id)
        ON DELETE CASCADE;

ALTER TABLE Student_Phone
    DROP FOREIGN KEY Student_Phone_ibfk_1,
    ADD CONSTRAINT fk_phone_student
        FOREIGN KEY (stud_id)
        REFERENCES Student(stud_id)
        ON DELETE CASCADE;

ALTER TABLE Track_Course
    DROP FOREIGN KEY Track_Course_ibfk_1,
    DROP FOREIGN KEY Track_Course_ibfk_2,
    ADD CONSTRAINT fk_track_course_track
        FOREIGN KEY (track_id)
        REFERENCES Track(track_id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_track_course_course
        FOREIGN KEY (course_id)
        REFERENCES Course(course_id)
        ON DELETE CASCADE;

ALTER TABLE Exam_Result
    DROP FOREIGN KEY Exam_Result_ibfk_1,
    DROP FOREIGN KEY Exam_Result_ibfk_2,
    ADD CONSTRAINT fk_exam_student
        FOREIGN KEY (stud_id)
        REFERENCES Student(stud_id)
        ON DELETE CASCADE,
    ADD CONSTRAINT fk_exam_course
        FOREIGN KEY (course_id)
        REFERENCES Course(course_id)
        ON DELETE CASCADE;


-- Optional verification of the foreign-key delete rules.
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME,
    DELETE_RULE
FROM information_schema.KEY_COLUMN_USAGE
JOIN information_schema.REFERENTIAL_CONSTRAINTS
    USING (CONSTRAINT_SCHEMA, TABLE_NAME, CONSTRAINT_NAME)
WHERE CONSTRAINT_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_NAME;


-- ============================================================
-- B. UPDATE DATA
-- ============================================================

-- 4. Update your own student record.
-- In this Lab 1 dataset, stud_id = 2 is your record.
UPDATE Student
SET
    first_name = 'Islam',
    last_name = 'Mohamed',
    birth_date = '2002-05-22'
WHERE stud_id = 2;

-- Verify the updated record.
SELECT
    stud_id,
    first_name,
    last_name,
    birth_date
FROM Student
WHERE stud_id = 2;


-- ============================================================
-- C. QUERIES
-- ============================================================

-- 5. Display all students' information.
SELECT *
FROM Student;


-- 6. Display male students only.
SELECT *
FROM Student
WHERE gender = 'Male';


-- 7. Display the number of female students.
SELECT COUNT(*) AS female_count
FROM Student
WHERE gender = 'Female';


-- 8. Display male students born before 1991-10-01.
SELECT *
FROM Student
WHERE gender = 'Male'
  AND birth_date < '1991-10-01';


-- 9. Display course names and maximum scores, sorted by max_score.
SELECT
    name,
    max_score
FROM Course
ORDER BY max_score;


-- 10. Display the course(s) with the highest maximum score.
SELECT
    name,
    max_score
FROM Course
WHERE max_score = (
    SELECT MAX(max_score)
    FROM Course
);


-- 11. Display students whose first name begins with A.
SELECT
    first_name,
    last_name
FROM Student
WHERE first_name LIKE 'A%';


-- 12. Display the number of students whose first name is Mohammed.
SELECT COUNT(*) AS mohammed_count
FROM Student
WHERE first_name = 'Mohammed';


-- 13. Display the number of male students and female students.
SELECT
    COUNT(CASE WHEN gender = 'Male' THEN 1 END) AS male_count,
    COUNT(CASE WHEN gender = 'Female' THEN 1 END) AS female_count
FROM Student;


-- 14. Display first names repeated more than twice, with their counts.
SELECT
    first_name,
    COUNT(*) AS name_count
FROM Student
GROUP BY first_name
HAVING COUNT(*) > 2;


-- ============================================================
-- D. VIEWS
-- ============================================================

-- 15. Student names with the name of each student's track.
CREATE OR REPLACE VIEW student_track_view AS
SELECT
    Student.first_name,
    Student.last_name,
    Track.name AS track_name
FROM Student
JOIN Track
    ON Student.track_id = Track.track_id;

-- View the result.
SELECT * FROM student_track_view;


-- 16. Track names with the courses in each track.
CREATE OR REPLACE VIEW track_courses_view AS
SELECT
    Track.name AS track_name,
    Course.name AS course_name
FROM Track
JOIN Track_Course
    ON Track.track_id = Track_Course.track_id
JOIN Course
    ON Track_Course.course_id = Course.course_id;

-- View the result.
SELECT * FROM track_courses_view;


-- 17. Student names with the courses they study.
CREATE OR REPLACE VIEW student_courses_view AS
SELECT
    Student.first_name,
    Student.last_name,
    Course.name AS course_name
FROM Student
JOIN Track_Course
    ON Student.track_id = Track_Course.track_id
JOIN Course
    ON Track_Course.course_id = Course.course_id;

-- View the result.
SELECT * FROM student_courses_view;


-- 18. Student names, course names and exam scores.
CREATE OR REPLACE VIEW student_exam_scores_view AS
SELECT
    Student.first_name,
    Student.last_name,
    Course.name AS course_name,
    Exam_Result.score
FROM Student
JOIN Exam_Result
    ON Student.stud_id = Exam_Result.stud_id
JOIN Course
    ON Exam_Result.course_id = Course.course_id;

-- View the result.
SELECT * FROM student_exam_scores_view;


-- ============================================================
-- E. DELETE DATA
-- ============================================================

-- 19. Delete students whose score is below 50 in a particular
-- course exam. The example course is Database Fundamentals.
--
-- First, preview the students that match the condition.
SELECT
    Student.stud_id,
    Student.first_name,
    Student.last_name,
    Course.name AS course_name,
    Exam_Result.score
FROM Student
JOIN Exam_Result
    ON Student.stud_id = Exam_Result.stud_id
JOIN Course
    ON Exam_Result.course_id = Course.course_id
WHERE Course.name = 'Database Fundamentals'
  AND Exam_Result.score < 50;

-- After checking the preview, execute the DELETE.
-- ON DELETE CASCADE will also remove related Student_Phone
-- and Exam_Result records for each deleted student.
DELETE Student
FROM Student
JOIN Exam_Result
    ON Student.stud_id = Exam_Result.stud_id
JOIN Course
    ON Exam_Result.course_id = Course.course_id
WHERE Course.name = 'Database Fundamentals'
  AND Exam_Result.score < 50;



