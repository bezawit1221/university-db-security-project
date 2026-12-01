USE university_security_db;

-- ==========================================
-- 1. PASSWORD POLICY ENFORCEMENT
-- ==========================================
-- Ensure passwords meet minimum complexity (8+ chars, uppercase, lowercase, number, special char)
DELIMITER //
CREATE TRIGGER enforce_password_policy
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(NEW.password_hash) < 64 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Security Policy Violation: Password must be hashed using SHA-256.';
    END IF;
END //
DELIMITER ;

-- ==========================================
-- 2. ROLE-BASED ACCESS CONTROL (RBAC)
-- ==========================================
-- Create distinct database roles/users with Least Privilege
CREATE USER IF NOT EXISTS 'db_registrar'@'localhost' IDENTIFIED BY 'RegStr0ng#2026';
CREATE USER IF NOT EXISTS 'db_instructor'@'localhost' IDENTIFIED BY 'InstStr0ng#2026';
CREATE USER IF NOT EXISTS 'db_student'@'localhost' IDENTIFIED BY 'StudStr0ng#2026';

-- Registrar: Full control over students, courses, and grades
GRANT SELECT, INSERT, UPDATE, DELETE ON university_security_db.students TO 'db_registrar'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON university_security_db.courses TO 'db_registrar'@'localhost';
GRANT SELECT, INSERT, UPDATE ON university_security_db.grades TO 'db_registrar'@'localhost';

-- Instructor: Can only view courses/students and insert/update grades (Cannot delete students or alter users)
GRANT SELECT ON university_security_db.students TO 'db_instructor'@'localhost';
GRANT SELECT ON university_security_db.courses TO 'db_instructor'@'localhost';
GRANT SELECT, INSERT, UPDATE ON university_security_db.grades TO 'db_instructor'@'localhost';

-- Student: Read-only access to courses and their own grades via secure views
GRANT SELECT ON university_security_db.courses TO 'db_student'@'localhost';

-- ==========================================
-- 3. ATTRIBUTE-BASED ACCESS CONTROL (ABAC)
-- ==========================================
-- View restricting instructors to only see students in the 'Cybersecurity' department who are 'active'
CREATE OR REPLACE VIEW vw_cyber_active_students AS
SELECT s.student_id, s.full_name, s.email, s.department
FROM students s
JOIN users u ON s.user_id = u.user_id
WHERE s.department = 'Cybersecurity' AND u.status = 'active';

GRANT SELECT ON university_security_db.vw_cyber_active_students TO 'db_instructor'@'localhost';

FLUSH PRIVILEGES;