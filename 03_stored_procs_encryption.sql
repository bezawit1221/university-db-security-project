USE university_security_db;

-- ==========================================
-- 1. SQL INJECTION DEFENSE (STORED PROCEDURES)
-- ==========================================
-- Safe Login Procedure using Parameterized Inputs
DELIMITER //
CREATE PROCEDURE sp_secure_login(
    IN p_username VARCHAR(50),
    IN p_password_plain VARCHAR(100)
)
BEGIN
    SELECT user_id, username, role, department, status
    FROM users
    WHERE username = p_username
      AND password_hash = SHA2(p_password_plain, 256)
      AND status = 'active';
END //

-- Safe Grade Update Procedure (ABAC + Parameterized Query)
CREATE PROCEDURE sp_update_grade(
    IN p_instructor_id INT,
    IN p_student_id INT,
    IN p_course_id INT,
    IN p_score DECIMAL(5,2),
    IN p_letter CHAR(2)
)
BEGIN
    DECLARE v_inst_dept VARCHAR(50);
    DECLARE v_stud_dept VARCHAR(50);

    -- Check instructor department and active status (ABAC check)
    SELECT department INTO v_inst_dept
    FROM users
    WHERE user_id = p_instructor_id AND role = 'instructor' AND status = 'active';

    -- Check student department
    SELECT department INTO v_stud_dept
    FROM students
    WHERE student_id = p_student_id;

    IF v_inst_dept IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Access Denied: Unauthorized or inactive instructor.';
    ELSEIF v_inst_dept <> v_stud_dept THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABAC Violation: Instructor cannot modify grades outside their department.';
    ELSE
        INSERT INTO grades (student_id, course_id, score, letter_grade, updated_by)
        VALUES (p_student_id, p_course_id, p_score, p_letter, p_instructor_id)
        ON DUPLICATE KEY UPDATE
            score = p_score,
            letter_grade = p_letter,
            updated_by = p_instructor_id;
    END IF;
END //
DELIMITER ;

-- ==========================================
-- 2. DATA ENCRYPTION & TDE VERIFICATION
-- ==========================================
-- Procedure to securely decrypt National FIN only for authorized Registrar
DELIMITER //
CREATE PROCEDURE sp_view_decrypted_student_fin(
    IN p_requester_id INT,
    IN p_student_id INT,
    IN p_secret_key VARCHAR(50)
)
BEGIN
    DECLARE v_role VARCHAR(20);

    SELECT role INTO v_role FROM users WHERE user_id = p_requester_id AND status = 'active';

    IF v_role = 'registrar' THEN
        SELECT student_id, full_name, email,
               CAST(AES_DECRYPT(national_fin, p_secret_key) AS CHAR) AS decrypted_fin
        FROM students
        WHERE student_id = p_student_id;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Access Denied: Only active Registrars can decrypt National FIN.';
    END IF;
END //
DELIMITER ;

-- Check InnoDB File-Per-Table & Encryption Status (TDE Readiness Check)
SHOW VARIABLES LIKE 'innodb_file_per_table';