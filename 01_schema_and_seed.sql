CREATE DATABASE IF NOT EXISTS university_security_db;
USE university_security_db;

-- 1. Users Table (Authentication & RBAC/ABAC)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('registrar', 'instructor', 'student') NOT NULL,
    department VARCHAR(50) NOT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Students Table (Contains Sensitive FIN/National ID)
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    national_fin VARBINARY(255) NOT NULL,
    department VARCHAR(50) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 3. Courses Table
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    course_title VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL
);

-- 4. Grades Table (Integrity Constraints)
CREATE TABLE grades (
    grade_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    score DECIMAL(5,2) NOT NULL CHECK (score >= 0 AND score <= 100),
    letter_grade CHAR(2),
    updated_by INT NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE,
    FOREIGN KEY (updated_by) REFERENCES users(user_id)
);

-- Sample Seed Data
INSERT INTO users (username, password_hash, role, department, status) VALUES
('reg_admin', SHA2('RegAdmin@2026!', 256), 'registrar', 'Administration', 'active'),
('inst_abebe', SHA2('AbebeSec#2026', 256), 'instructor', 'Cybersecurity', 'active'),
('stud_bezawit', SHA2('BezaPass$2026', 256), 'student', 'Cybersecurity', 'active');

INSERT INTO students (user_id, full_name, email, national_fin, department) VALUES
(3, 'Bezawit Asmare', 'bezawit@uni.edu.et', AES_ENCRYPT('FIN-9876543210', 'UniSecretKey2026'), 'Cybersecurity');

INSERT INTO courses (course_code, course_title, department) VALUES
('CYB301', 'Database Security', 'Cybersecurity'),
('CYB302', 'Network Defense', 'Cybersecurity');

INSERT INTO grades (student_id, course_id, score, letter_grade, updated_by) VALUES
(1, 1, 92.50, 'A', 2);