
DROP DATABASE IF EXISTS campus_companion;
CREATE DATABASE campus_companion;
USE campus_companion;

CREATE TABLE Department (
 department_id INT AUTO_INCREMENT PRIMARY KEY,
 department_code VARCHAR(20) NOT NULL UNIQUE,
 department_name VARCHAR(100) NOT NULL,
 contact_information VARCHAR(100),
 status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

CREATE TABLE Programme (
 programme_id INT AUTO_INCREMENT PRIMARY KEY,
 programme_code VARCHAR(20) NOT NULL UNIQUE,
 programme_name VARCHAR(100) NOT NULL,
 duration_years TINYINT UNSIGNED NOT NULL CHECK (duration_years > 0),
 degree_type VARCHAR(40) NOT NULL,
 department_id INT NOT NULL,
 status VARCHAR(20) NOT NULL DEFAULT 'Active',
 FOREIGN KEY (department_id) REFERENCES Department(department_id)
);

CREATE TABLE Student (
 student_id INT AUTO_INCREMENT PRIMARY KEY,
 first_name VARCHAR(50) NOT NULL,
 middle_name VARCHAR(50),
 last_name VARCHAR(50) NOT NULL,
 date_of_birth DATE,
 gender VARCHAR(20),
 email VARCHAR(120) NOT NULL UNIQUE,
 address_line VARCHAR(180),
 city VARCHAR(60),
 state VARCHAR(60),
 postal_code VARCHAR(12),
 admission_date DATE NOT NULL,
 programme_id INT NOT NULL,
 academic_status VARCHAR(20) NOT NULL DEFAULT 'Active',
 FOREIGN KEY (programme_id) REFERENCES Programme(programme_id)
);

CREATE TABLE Student_Phone (
 student_phone_id INT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 phone_number VARCHAR(20) NOT NULL,
 phone_type VARCHAR(20) NOT NULL DEFAULT 'Personal',
 UNIQUE (student_id, phone_number),
 FOREIGN KEY (student_id) REFERENCES Student(student_id)
);

CREATE TABLE Faculty (
 faculty_id INT AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(120) NOT NULL,
 email VARCHAR(120) NOT NULL UNIQUE,
 phone_number VARCHAR(20),
 designation VARCHAR(60) NOT NULL,
 joining_date DATE,
 employment_status VARCHAR(20) NOT NULL DEFAULT 'Active',
 department_id INT NOT NULL,
 FOREIGN KEY (department_id) REFERENCES Department(department_id)
);

CREATE TABLE Administrator (
 admin_id INT AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(120) NOT NULL,
 email VARCHAR(120) NOT NULL UNIQUE,
 contact_number VARCHAR(20),
 role VARCHAR(40) NOT NULL,
 status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

CREATE TABLE Course (
 course_id INT AUTO_INCREMENT PRIMARY KEY,
 course_code VARCHAR(20) NOT NULL UNIQUE,
 course_name VARCHAR(120) NOT NULL,
 credits DECIMAL(3,1) NOT NULL CHECK (credits >= 0),
 course_type VARCHAR(30) NOT NULL,
 department_id INT NOT NULL,
 status VARCHAR(20) NOT NULL DEFAULT 'Active',
 FOREIGN KEY (department_id) REFERENCES Department(department_id)
);

CREATE TABLE Course_Offering (
 offering_id INT AUTO_INCREMENT PRIMARY KEY,
 course_id INT NOT NULL,
 academic_term VARCHAR(30) NOT NULL,
 section VARCHAR(20) NOT NULL,
 faculty_id INT NOT NULL,
 maximum_enrollment SMALLINT UNSIGNED NOT NULL CHECK (maximum_enrollment > 0),
 status VARCHAR(20) NOT NULL DEFAULT 'Planned',
 UNIQUE (course_id, academic_term, section),
 FOREIGN KEY (course_id) REFERENCES Course(course_id),
 FOREIGN KEY (faculty_id) REFERENCES Faculty(faculty_id)
);

CREATE TABLE Enrollment (
 enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 offering_id INT NOT NULL,
 enrollment_date DATE NOT NULL,
 enrollment_status VARCHAR(20) NOT NULL DEFAULT 'Active',
 final_status VARCHAR(30),
 UNIQUE (student_id, offering_id),
 CHECK (enrollment_status IN ('Active','Completed','Dropped','Withdrawn','Cancelled')),
 FOREIGN KEY (student_id) REFERENCES Student(student_id),
 FOREIGN KEY (offering_id) REFERENCES Course_Offering(offering_id)
);

CREATE TABLE Attendance_Record (
 attendance_id BIGINT AUTO_INCREMENT PRIMARY KEY,
 enrollment_id INT NOT NULL,
 class_date DATE NOT NULL,
 attendance_status VARCHAR(15) NOT NULL,
 faculty_id INT NOT NULL,
 recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE (enrollment_id, class_date),
 CHECK (attendance_status IN ('Present','Absent','Late')),
 FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id),
 FOREIGN KEY (faculty_id) REFERENCES Faculty(faculty_id)
);

CREATE TABLE Assessment (
 assessment_id INT AUTO_INCREMENT PRIMARY KEY,
 offering_id INT NOT NULL,
 assessment_name VARCHAR(100) NOT NULL,
 assessment_type VARCHAR(30) NOT NULL,
 assessment_date DATE,
 maximum_marks DECIMAL(6,2) NOT NULL CHECK (maximum_marks > 0),
 UNIQUE (offering_id, assessment_name),
 FOREIGN KEY (offering_id) REFERENCES Course_Offering(offering_id)
);

CREATE TABLE Assessment_Result (
 result_id BIGINT AUTO_INCREMENT PRIMARY KEY,
 enrollment_id INT NOT NULL,
 assessment_id INT NOT NULL,
 marks_obtained DECIMAL(6,2) NOT NULL CHECK (marks_obtained >= 0),
 grade VARCHAR(5),
 result_status VARCHAR(20) NOT NULL DEFAULT 'Recorded',
 recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE (enrollment_id, assessment_id),
 FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id),
 FOREIGN KEY (assessment_id) REFERENCES Assessment(assessment_id)
);

CREATE TABLE Leave_Application (
 leave_id INT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 from_date DATE NOT NULL,
 to_date DATE NOT NULL,
 reason TEXT NOT NULL,
 submission_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 status VARCHAR(20) NOT NULL DEFAULT 'Pending',
 reviewed_by INT NULL,
 review_date DATETIME NULL,
 remarks VARCHAR(500),
 CHECK (to_date >= from_date),
 CHECK (status IN ('Pending','Approved','Rejected','Cancelled')),
 FOREIGN KEY (student_id) REFERENCES Student(student_id),
 FOREIGN KEY (reviewed_by) REFERENCES Faculty(faculty_id)
);

CREATE TABLE Circular (
 circular_id INT AUTO_INCREMENT PRIMARY KEY,
 title VARCHAR(150) NOT NULL,
 content TEXT NOT NULL,
 publication_date DATETIME NOT NULL,
 effective_date DATE,
 issued_by INT NOT NULL,
 target_audience VARCHAR(40) NOT NULL,
 status VARCHAR(20) NOT NULL DEFAULT 'Draft',
 FOREIGN KEY (issued_by) REFERENCES Administrator(admin_id)
);

CREATE TABLE Fee_Payment (
 payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
 payment_date DATETIME NOT NULL,
 payment_mode VARCHAR(30) NOT NULL,
 transaction_reference VARCHAR(100) NOT NULL UNIQUE,
 payment_status VARCHAR(20) NOT NULL,
 fee_category VARCHAR(40) NOT NULL,
 CHECK (payment_status IN ('Pending','Successful','Failed','Refunded')),
 FOREIGN KEY (student_id) REFERENCES Student(student_id)
);

-- SAMPLE RECORDS
INSERT INTO Department VALUES (1,'CSE','Computer Science and Engineering','cse@campuscompanion.edu','Active');
INSERT INTO Programme VALUES (1,'BTECH-CSE','B.Tech Computer Science and Engineering',4,'Undergraduate',1,'Active');

INSERT INTO Student
(student_id,first_name,last_name,date_of_birth,gender,email,address_line,city,state,postal_code,admission_date,programme_id,academic_status)
VALUES
(1,'Aarav','Sharma','2006-04-12','Male','aarav.sharma@student.edu','Sector 15','Yamunanagar','Haryana','135001','2024-08-01',1,'Active'),
(2,'Riya','Verma','2006-09-18','Female','riya.verma@student.edu','Model Town','Ambala','Haryana','134003','2024-08-01',1,'Active');

INSERT INTO Student_Phone VALUES (1,1,'9876500001','Personal'),(2,2,'9876500002','Personal');
INSERT INTO Faculty VALUES (1,'Riya Mehta','riya.mehta@campuscompanion.edu','9876500010','Assistant Professor','2021-07-01','Active',1);
INSERT INTO Administrator VALUES (1,'College Administrator','admin@campuscompanion.edu','9876500099','System Admin','Active');
INSERT INTO Course VALUES (1,'DBMS301','Database Management Systems',4.0,'Core',1,'Active');
INSERT INTO Course_Offering VALUES (1,1,'2026 Odd Semester','A',1,60,'Active');
INSERT INTO Enrollment VALUES
(1,1,1,'2026-08-01','Active',NULL),
(2,2,1,'2026-08-01','Active',NULL);
INSERT INTO Attendance_Record (attendance_id,enrollment_id,class_date,attendance_status,faculty_id) VALUES
(1,1,'2026-09-01','Present',1),
(2,1,'2026-09-03','Present',1),
(3,1,'2026-09-05','Absent',1),
(4,2,'2026-09-01','Present',1);
INSERT INTO Assessment VALUES (1,1,'Internal Assessment 1','Internal','2026-09-15',30.00);
INSERT INTO Assessment_Result VALUES (1,1,1,26.00,'A','Recorded',CURRENT_TIMESTAMP);
INSERT INTO Leave_Application
(leave_id,student_id,from_date,to_date,reason,submission_date,status)
VALUES (1,2,'2026-09-20','2026-09-21','Medical appointment','2026-09-18 10:00:00','Pending');
INSERT INTO Circular VALUES
(1,'Internal Assessment Schedule','The internal assessment schedule is available on the student portal.',
 '2026-09-10 09:00:00','2026-09-12',1,'Students','Published');
INSERT INTO Fee_Payment VALUES
(1,1,25000.00,'2026-08-05 12:30:00','Online','CC-FEE-2026-0001','Successful','Tuition Fee');

-- STORED PROGRAMS
DELIMITER $$

-- CURSOR 1: Attendance summary for every student
CREATE PROCEDURE sp_show_student_attendance_summary()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_id INT;
 DECLARE v_name VARCHAR(120);
 DECLARE v_total INT;
 DECLARE v_present INT;
 DECLARE cur_students CURSOR FOR
  SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name),
         COUNT(ar.attendance_id),
         COALESCE(SUM(ar.attendance_status='Present'),0)
  FROM Student s
  LEFT JOIN Enrollment e ON e.student_id=s.student_id
  LEFT JOIN Attendance_Record ar ON ar.enrollment_id=e.enrollment_id
  GROUP BY s.student_id,s.first_name,s.last_name
  ORDER BY s.student_id;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  DROP TEMPORARY TABLE IF EXISTS tmp_attendance_summary;
  RESIGNAL;
 END;
 DROP TEMPORARY TABLE IF EXISTS tmp_attendance_summary;
 CREATE TEMPORARY TABLE tmp_attendance_summary(
  student_id INT, student_name VARCHAR(120), total_classes INT,
  present_classes INT, attendance_percentage DECIMAL(5,2)
 );
 OPEN cur_students;
 attendance_loop: LOOP
  FETCH cur_students INTO v_id,v_name,v_total,v_present;
  IF v_done=1 THEN LEAVE attendance_loop; END IF;
  INSERT INTO tmp_attendance_summary VALUES
  (v_id,v_name,v_total,v_present,
   CASE WHEN v_total=0 THEN 0 ELSE ROUND(v_present*100.0/v_total,2) END);
 END LOOP;
 CLOSE cur_students;
 SELECT * FROM tmp_attendance_summary ORDER BY student_id;
 DROP TEMPORARY TABLE IF EXISTS tmp_attendance_summary;
END$$

-- CURSOR 2: Pending leave applications
CREATE PROCEDURE sp_show_pending_leave_report()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_id INT;
 DECLARE v_name VARCHAR(120);
 DECLARE v_from DATE;
 DECLARE v_to DATE;
 DECLARE v_reason TEXT;
 DECLARE cur_leaves CURSOR FOR
  SELECT l.leave_id,CONCAT(s.first_name,' ',s.last_name),
         l.from_date,l.to_date,l.reason
  FROM Leave_Application l JOIN Student s ON s.student_id=l.student_id
  WHERE l.status='Pending'
  ORDER BY l.submission_date,l.leave_id;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  DROP TEMPORARY TABLE IF EXISTS tmp_pending_leaves;
  RESIGNAL;
 END;
 DROP TEMPORARY TABLE IF EXISTS tmp_pending_leaves;
 CREATE TEMPORARY TABLE tmp_pending_leaves(
  leave_id INT, student_name VARCHAR(120), from_date DATE,
  to_date DATE, reason TEXT
 );
 OPEN cur_leaves;
 leave_loop: LOOP
  FETCH cur_leaves INTO v_id,v_name,v_from,v_to,v_reason;
  IF v_done=1 THEN LEAVE leave_loop; END IF;
  INSERT INTO tmp_pending_leaves VALUES(v_id,v_name,v_from,v_to,v_reason);
 END LOOP;
 CLOSE cur_leaves;
 SELECT * FROM tmp_pending_leaves ORDER BY leave_id;
 DROP TEMPORARY TABLE IF EXISTS tmp_pending_leaves;
END$$

-- PROCEDURE 1: Submit leave application
CREATE PROCEDURE sp_submit_leave_application(
 IN p_student_id INT, IN p_from_date DATE, IN p_to_date DATE,
 IN p_reason TEXT, OUT p_leave_id INT, OUT p_message VARCHAR(200)
)
BEGIN
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  ROLLBACK;
  SET p_leave_id=NULL;
  SET p_message='Leave application could not be saved. Check the student ID and input values.';
 END;
 SET p_leave_id=NULL;
 SET p_message='';
 IF p_student_id IS NULL OR p_from_date IS NULL OR p_to_date IS NULL OR p_from_date>p_to_date THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Enter a valid student and leave date range.';
 END IF;
 IF p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason))=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Leave reason cannot be empty.';
 END IF;
 START TRANSACTION;
 INSERT INTO Leave_Application
 (student_id,from_date,to_date,reason,submission_date,status)
 VALUES(p_student_id,p_from_date,p_to_date,p_reason,CURRENT_TIMESTAMP,'Pending');
 SET p_leave_id=LAST_INSERT_ID();
 SET p_message='Leave application saved successfully.';
 COMMIT;
END$$

-- PROCEDURE 2: Record or update assessment result
CREATE PROCEDURE sp_record_assessment_result(
 IN p_enrollment_id INT, IN p_assessment_id INT,
 IN p_marks DECIMAL(6,2), IN p_grade VARCHAR(5), OUT p_message VARCHAR(200)
)
BEGIN
 DECLARE v_max DECIMAL(6,2) DEFAULT NULL;
 DECLARE v_assessment_offering INT DEFAULT NULL;
 DECLARE v_enrollment_offering INT DEFAULT NULL;
 DECLARE v_missing INT DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
  SET p_message='Result could not be saved. Check the IDs and marks.';
 SET p_message='';
 IF p_marks IS NULL OR p_marks<0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks cannot be negative or empty.';
 END IF;
 SELECT a.maximum_marks,a.offering_id,e.offering_id
 INTO v_max,v_assessment_offering,v_enrollment_offering
 FROM Assessment a JOIN Enrollment e ON e.enrollment_id=p_enrollment_id
 WHERE a.assessment_id=p_assessment_id;
 IF v_missing=1 OR v_max IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Enrollment or assessment was not found.';
 END IF;
 IF v_assessment_offering<>v_enrollment_offering THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assessment and enrollment must belong to the same offering.';
 END IF;
 IF p_marks>v_max THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks cannot exceed the maximum marks.';
 END IF;
 INSERT INTO Assessment_Result(enrollment_id,assessment_id,marks_obtained,grade,result_status)
 VALUES(p_enrollment_id,p_assessment_id,p_marks,p_grade,'Recorded')
 ON DUPLICATE KEY UPDATE marks_obtained=p_marks,grade=p_grade,
  result_status='Recorded',recorded_at=CURRENT_TIMESTAMP;
 SET p_message='Assessment result saved successfully.';
END$$

-- FUNCTION 1: Attendance percentage for a student in an offering
CREATE FUNCTION fn_attendance_percentage(p_student_id INT,p_offering_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
 DECLARE v_total INT DEFAULT 0;
 DECLARE v_present INT DEFAULT 0;
 IF p_student_id IS NULL OR p_offering_id IS NULL THEN RETURN 0.00; END IF;
 SELECT COUNT(ar.attendance_id),
        COALESCE(SUM(ar.attendance_status='Present'),0)
 INTO v_total,v_present
 FROM Enrollment e
 LEFT JOIN Attendance_Record ar ON ar.enrollment_id=e.enrollment_id
 WHERE e.student_id=p_student_id AND e.offering_id=p_offering_id;
 IF v_total=0 THEN RETURN 0.00; END IF;
 RETURN ROUND(v_present*100.0/v_total,2);
END$$

-- FUNCTION 2: Percentage obtained in a saved result
CREATE FUNCTION fn_assessment_percentage(p_result_id BIGINT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
 DECLARE v_marks DECIMAL(6,2) DEFAULT NULL;
 DECLARE v_max DECIMAL(6,2) DEFAULT NULL;
 DECLARE v_missing INT DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
 IF p_result_id IS NULL OR p_result_id<=0 THEN RETURN NULL; END IF;
 SELECT ar.marks_obtained,a.maximum_marks INTO v_marks,v_max
 FROM Assessment_Result ar
 JOIN Assessment a ON a.assessment_id=ar.assessment_id
 WHERE ar.result_id=p_result_id;
 IF v_missing=1 OR v_max IS NULL OR v_max=0 THEN RETURN NULL; END IF;
 RETURN ROUND(v_marks*100.0/v_max,2);
END$$

-- TRIGGER 1: Validate marks and offering before inserting a result
CREATE TRIGGER trg_assessment_result_before_insert
BEFORE INSERT ON Assessment_Result
FOR EACH ROW
BEGIN
 DECLARE v_max DECIMAL(6,2) DEFAULT NULL;
 DECLARE v_assessment_offering INT DEFAULT NULL;
 DECLARE v_enrollment_offering INT DEFAULT NULL;
 DECLARE v_missing INT DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
 SELECT maximum_marks,offering_id INTO v_max,v_assessment_offering
 FROM Assessment WHERE assessment_id=NEW.assessment_id;
 SELECT offering_id INTO v_enrollment_offering
 FROM Enrollment WHERE enrollment_id=NEW.enrollment_id;
 IF v_missing=1 OR v_max IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assessment or enrollment does not exist.';
 END IF;
 IF NEW.marks_obtained IS NULL OR NEW.marks_obtained<0 OR NEW.marks_obtained>v_max THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks must be between zero and maximum marks.';
 END IF;
 IF v_assessment_offering<>v_enrollment_offering THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assessment and enrollment must belong to the same offering.';
 END IF;
END$$

-- TRIGGER 2: Protect student/offering links in existing enrollments
CREATE TRIGGER trg_enrollment_before_update
BEFORE UPDATE ON Enrollment
FOR EACH ROW
BEGIN
 IF NOT (NEW.student_id <=> OLD.student_id)
    OR NOT (NEW.offering_id <=> OLD.offering_id) THEN
  SIGNAL SQLSTATE '45000'
   SET MESSAGE_TEXT='Student and offering cannot be changed for an existing enrollment.';
 END IF;
 IF NEW.enrollment_status NOT IN ('Active','Completed','Dropped','Withdrawn','Cancelled') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid enrollment status.';
 END IF;
END$$

DELIMITER ;

-- RELATIONSHIP CHECKS
SHOW TABLES;

SELECT s.student_id,s.first_name,s.last_name,p.programme_name,d.department_name
FROM Student s
JOIN Programme p ON p.programme_id=s.programme_id
JOIN Department d ON d.department_id=p.department_id;

SELECT e.enrollment_id,s.first_name,s.last_name,c.course_name,o.academic_term,o.section
FROM Enrollment e
JOIN Student s ON s.student_id=e.student_id
JOIN Course_Offering o ON o.offering_id=e.offering_id
JOIN Course c ON c.course_id=o.course_id;

-- DEMONSTRATE THE EIGHT PROGRAMS
CALL sp_show_student_attendance_summary();
CALL sp_show_pending_leave_report();

SET @leave_id=NULL;
SET @leave_message='';
CALL sp_submit_leave_application(1,'2026-12-20','2026-12-21','Family function',@leave_id,@leave_message);
SELECT @leave_id AS leave_id,@leave_message AS message;
SELECT * FROM Leave_Application ORDER BY leave_id;

SET @result_message='';
CALL sp_record_assessment_result(1,1,27.00,'A',@result_message);
SELECT @result_message AS message;
SELECT * FROM Assessment_Result ORDER BY result_id;

SELECT fn_attendance_percentage(1,1) AS attendance_percentage;
SELECT fn_assessment_percentage(1) AS assessment_percentage;

-- TRIGGER TESTS (intentionally invalid; uncomment and run separately).
-- This INSERT must fail because 1000 is greater than the assessment maximum of 30.
-- INSERT INTO Assessment_Result(enrollment_id,assessment_id,marks_obtained,grade)
-- VALUES(1,1,1000.00,'A');

-- This UPDATE must fail because an enrollment's student link is protected.
-- UPDATE Enrollment SET student_id=999 WHERE enrollment_id=1;

-- This valid status update should work.
-- UPDATE Enrollment SET enrollment_status='Completed' WHERE enrollment_id=2;

-- FINAL COUNTS
SELECT COUNT(*) AS department_count FROM Department;
SELECT COUNT(*) AS programme_count FROM Programme;
SELECT COUNT(*) AS student_count FROM Student;
SELECT COUNT(*) AS student_phone_count FROM Student_Phone;
SELECT COUNT(*) AS faculty_count FROM Faculty;
SELECT COUNT(*) AS administrator_count FROM Administrator;
SELECT COUNT(*) AS course_count FROM Course;
SELECT COUNT(*) AS offering_count FROM Course_Offering;
SELECT COUNT(*) AS enrollment_count FROM Enrollment;
SELECT COUNT(*) AS attendance_count FROM Attendance_Record;
SELECT COUNT(*) AS assessment_count FROM Assessment;
SELECT COUNT(*) AS result_count FROM Assessment_Result;
SELECT COUNT(*) AS leave_count FROM Leave_Application;
SELECT COUNT(*) AS circular_count FROM Circular;
SELECT COUNT(*) AS payment_count FROM Fee_Payment;
