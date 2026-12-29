-- ============================================================
-- ITI | Open Source Department | MySQL
-- Lab 1: Gradebook Database — ERD & Mapping
-- Database: iti_grading_db
--
-- Description:
--   Design and create the Gradebook Database based on the
--   provided business requirements and ER diagram.
--
-- Prerequisite:
--   No previous lab is required.
--
-- Contents:
--   1. Create the database.
--   2. Create tables with appropriate data types.
--   3. Define primary keys and foreign keys.
--   4. Insert sample data into all tables.
--   5. Verify the database structure and inserted data.
--
-- Important:
--   Run this script on a fresh database.
--   If the database and tables already exist, some CREATE
--   statements may fail unless the existing objects are removed.
-- ============================================================

CREATE DATABASE iti_grading_db;
USE iti_grading_db;



CREATE TABLE Track (
    track_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (track_id)
);

CREATE TABLE Course (
    course_id INT AUTO_INCREMENT,
    name VARCHAR(120) NOT NULL,
    description TEXT,
    max_score DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    PRIMARY KEY (course_id),
    CHECK (max_score > 0 AND max_score <= 100)
);

CREATE TABLE Student (
    stud_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    gender ENUM('Male', 'Female') NOT NULL,
    email VARCHAR(150) NOT NULL,
    address VARCHAR(255) NOT NULL,
    track_id INT NOT NULL,
    PRIMARY KEY (stud_id),
    FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

CREATE TABLE Student_Phone (
    stud_id INT NOT NULL,
    phone_number VARCHAR(25) NOT NULL,
    PRIMARY KEY (stud_id, phone_number),
    FOREIGN KEY (stud_id) REFERENCES Student(stud_id)
);

CREATE TABLE Track_Course (
    track_id INT NOT NULL,
    course_id INT NOT NULL,
    PRIMARY KEY (track_id, course_id),
    FOREIGN KEY (track_id) REFERENCES Track(track_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);

CREATE TABLE Exam_Result (
    result_id INT AUTO_INCREMENT,
    exam_date DATE NOT NULL,
    score DECIMAL(5,2) NOT NULL,
    stud_id INT NOT NULL,
    course_id INT NOT NULL,
    PRIMARY KEY (result_id),
    CHECK (score >= 0 AND score <= 100),
    FOREIGN KEY (stud_id) REFERENCES Student(stud_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);

-- INSERT DATA

INSERT INTO Track (name)
VALUES
    ('Open Source'),
    ('.NET');

INSERT INTO Course (name, description, max_score)
VALUES
    ('Database Fundamentals', 'Database concepts and SQL', 100),
    ('Programming Fundamentals', 'Programming basics', 100),
    ('Web Development', 'HTML, CSS and JavaScript', 100),
    ('Linux Fundamentals', 'Linux commands and administration', 100),
    ('Software Engineering', 'Software development principles', 100);

INSERT INTO Student (name, gender, email, address, track_id)
VALUES
    ('Ahmed Hassan', 'Male', 'ahmed.hassan@example.com', 'Assiut', 1),
    ('Mona Ali', 'Female', 'mona.ali@example.com', 'Minya', 1),
    ('Omar Khaled', 'Male', 'omar.khaled@example.com', 'Cairo', 2),
    ('Salma Mostafa', 'Female', 'salma.mostafa@example.com', 'Sohag', 2),
    ('Youssef Ibrahim', 'Male', 'youssef.ibrahim@example.com', 'Assiut', 1);

INSERT INTO Student_Phone (stud_id, phone_number)
VALUES
    (1, '01011111111'),
    (1, '01111111111'),
    (2, '01022222222'),
    (2, '01222222222'),
    (3, '01033333333'),
    (4, '01044444444'),
    (4, '01144444444'),
    (5, '01055555555');

INSERT INTO Track_Course (track_id, course_id)
VALUES
    (1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
    (2, 1), (2, 2), (2, 3), (2, 4), (2, 5);

INSERT INTO Exam_Result (exam_date, score, stud_id, course_id)
VALUES
    ('2026-12-10', 85, 1, 1),
    ('2026-12-11', 90, 1, 2),
    ('2026-12-12', 78, 2, 1),
    ('2026-12-13', 95, 2, 3),
    ('2026-12-14', 88, 3, 1),
    ('2026-12-15', 76, 3, 4),
    ('2026-12-16', 92, 4, 2),
    ('2026-12-17', 81, 4, 5),
    ('2026-12-18', 89, 5, 3),
    ('2026-12-19', 94, 5, 5);
