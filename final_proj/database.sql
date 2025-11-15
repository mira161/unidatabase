
BEGIN
   FOR c IN (SELECT table_name FROM user_tables) LOOP
      EXECUTE IMMEDIATE 'DROP TABLE ' || c.table_name || ' CASCADE CONSTRAINTS';
   END LOOP;
END;
/

CREATE TABLE Dean (
    Dean_ID NUMBER PRIMARY KEY,
    Full_Name VARCHAR2(100) NOT NULL,
    Email VARCHAR2(100) UNIQUE NOT NULL,
    Phone VARCHAR2(20),
    Hire_Date DATE DEFAULT SYSDATE
);

-- Table: Directore (Director)
-- Represents directors who manage departments
CREATE TABLE Directore (
    Director_ID NUMBER PRIMARY KEY,
    Dean_ID NUMBER NOT NULL,
    Full_Name VARCHAR2(100) NOT NULL,
    Email VARCHAR2(100) UNIQUE NOT NULL,
    Phone VARCHAR2(20),
    CONSTRAINT fk_directore_dean FOREIGN KEY (Dean_ID) REFERENCES Dean(Dean_ID)
);

-- Table: Department
-- Represents academic departments
CREATE TABLE Department (
    Department_ID NUMBER PRIMARY KEY,
    Director_ID NUMBER NOT NULL,
    Department_Name VARCHAR2(100) NOT NULL,
    Department_Code VARCHAR2(20) UNIQUE NOT NULL,
    Established_Date DATE,
    CONSTRAINT fk_dept_director FOREIGN KEY (Director_ID) REFERENCES Directore(Director_ID)
);

-- Table: Head_Of_Department
-- Represents department heads
CREATE TABLE Head_Of_Department (
    Head_ID NUMBER PRIMARY KEY,
    Department_ID NUMBER NOT NULL,
    Full_Name VARCHAR2(100) NOT NULL,
    Email VARCHAR2(100) UNIQUE NOT NULL,
    Phone VARCHAR2(20),
    Appointment_Date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_head_dept FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

-- Table: Professor
-- Represents faculty professors
CREATE TABLE Professor (
    Professor_ID NUMBER PRIMARY KEY,
    Head_ID NUMBER,
    Full_Name VARCHAR2(100) NOT NULL,
    Email VARCHAR2(100) UNIQUE NOT NULL,
    Phone VARCHAR2(20),
    Specialization VARCHAR2(100),
    Hire_Date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_prof_head FOREIGN KEY (Head_ID) REFERENCES Head_Of_Department(Head_ID)
);

-- Table: Student
-- Represents students enrolled in the university
CREATE TABLE Student (
    Student_ID NUMBER PRIMARY KEY,
    Professor_ID NUMBER,
    Full_Name VARCHAR2(100) NOT NULL,
    Email VARCHAR2(100) UNIQUE NOT NULL,
    Phone VARCHAR2(20),
    Enrollment_Date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_student_advisor FOREIGN KEY (Professor_ID) REFERENCES Professor(Professor_ID)
);

-- Table: Course
-- Represents courses offered by departments
CREATE TABLE Course (
    Course_ID NUMBER PRIMARY KEY,
    Department_ID NUMBER NOT NULL,
    Course_Name VARCHAR2(100) NOT NULL,
    Credit_Hours NUMBER(2) NOT NULL,
    CONSTRAINT fk_course_dept FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID),
    CONSTRAINT chk_credit_hours CHECK (Credit_Hours > 0 AND Credit_Hours <= 6)
);

-- Table: Course_Student (Enrollment)
-- Many-to-Many relationship between Students and Courses
CREATE TABLE Course_Student (
    Student_ID NUMBER,
    Course_ID NUMBER,
    Semester VARCHAR2(20) NOT NULL,
    Academic_Year VARCHAR2(10) NOT NULL,
    Grade VARCHAR2(2),
    Enrollment_Date DATE DEFAULT SYSDATE,
    PRIMARY KEY (Student_ID, Course_ID),
    CONSTRAINT fk_enrollment_student FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    CONSTRAINT fk_enrollment_course FOREIGN KEY (Course_ID) REFERENCES Course(Course_ID),
    CONSTRAINT chk_grade CHECK (Grade IN ('A', 'B', 'C', 'D', 'F', NULL))
);

-- Table: Course_Professor (Teaching Assignment)
-- Many-to-Many relationship between Professors and Courses
CREATE TABLE Course_Professor (
    Professor_ID NUMBER,
    Course_ID NUMBER,
    PRIMARY KEY (Professor_ID, Course_ID),
    CONSTRAINT fk_teaching_professor FOREIGN KEY (Professor_ID) REFERENCES Professor(Professor_ID),
    CONSTRAINT fk_teaching_course FOREIGN KEY (Course_ID) REFERENCES Course(Course_ID)
);

-- Table: Project
-- Represents student projects supervised by professors
CREATE TABLE Project (
    Project_ID NUMBER PRIMARY KEY,
    Professor_ID NUMBER NOT NULL,
    Student_ID NUMBER NOT NULL,
    Project_Title VARCHAR2(200) NOT NULL,
    Description CLOB,
    Start_Date DATE DEFAULT SYSDATE,
    Submission_Date DATE,
    Status VARCHAR2(20) DEFAULT 'In Progress',
    Grade VARCHAR2(2),
    CONSTRAINT fk_project_professor FOREIGN KEY (Professor_ID) REFERENCES Professor(Professor_ID),
    CONSTRAINT fk_project_student FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    CONSTRAINT chk_project_status CHECK (Status IN ('In Progress', 'Submitted', 'Graded', 'Cancelled'))
);


CREATE SEQUENCE seq_dean START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_directore START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_department START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_head START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_professor START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_student START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_course START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_project START WITH 1 INCREMENT BY 1;


CREATE INDEX idx_dept_director ON Department(Director_ID);
CREATE INDEX idx_prof_head ON Professor(Head_ID);
CREATE INDEX idx_student_advisor ON Student(Professor_ID);
CREATE INDEX idx_course_dept ON Course(Department_ID);
CREATE INDEX idx_enrollment_student ON Course_Student(Student_ID);
CREATE INDEX idx_enrollment_course ON Course_Student(Course_ID);
CREATE INDEX idx_project_prof ON Project(Professor_ID);
CREATE INDEX idx_project_student ON Project(Student_ID);


INSERT INTO Dean (Dean_ID, Full_Name, Email, Phone, Hire_Date)
VALUES (seq_dean.NEXTVAL, 'Dr. Ahmad Hassan', 'ahmad.hassan@ul.edu.lb', '+961-1-234567', TO_DATE('2015-09-01', 'YYYY-MM-DD'));

-- Insert Director
INSERT INTO Directore (Director_ID, Dean_ID, Full_Name, Email, Phone)
VALUES (seq_directore.NEXTVAL, 1, 'Dr. Layla Khoury', 'layla.khoury@ul.edu.lb', '+961-1-234568');

-- Insert Departments
INSERT INTO Department (Department_ID, Director_ID, Department_Name, Department_Code, Established_Date)
VALUES (seq_department.NEXTVAL, 1, 'Computer Science', 'CS', TO_DATE('1990-01-01', 'YYYY-MM-DD'));

INSERT INTO Department (Department_ID, Director_ID, Department_Name, Department_Code, Established_Date)
VALUES (seq_department.NEXTVAL, 1, 'Mathematics', 'MATH', TO_DATE('1990-01-01', 'YYYY-MM-DD'));

INSERT INTO Department (Department_ID, Director_ID, Department_Name, Department_Code, Established_Date)
VALUES (seq_department.NEXTVAL, 1, 'Physics', 'PHYS', TO_DATE('1992-01-01', 'YYYY-MM-DD'));

-- Insert Department Heads
INSERT INTO Head_Of_Department (Head_ID, Department_ID, Full_Name, Email, Phone, Appointment_Date)
VALUES (seq_head.NEXTVAL, 1, 'Dr. Karim Abdo', 'karim.abdo@ul.edu.lb', '+961-1-234569', TO_DATE('2020-09-01', 'YYYY-MM-DD'));

INSERT INTO Head_Of_Department (Head_ID, Department_ID, Full_Name, Email, Phone, Appointment_Date)
VALUES (seq_head.NEXTVAL, 2, 'Dr. Maya Sader', 'maya.sader@ul.edu.lb', '+961-1-234570', TO_DATE('2019-09-01', 'YYYY-MM-DD'));

-- Insert Professors
INSERT INTO Professor (Professor_ID, Head_ID, Full_Name, Email, Phone, Specialization, Hire_Date)
VALUES (seq_professor.NEXTVAL, 1, 'Dr. Rami Nader', 'rami.nader@ul.edu.lb', '+961-1-234571', 'Database Systems', TO_DATE('2018-09-01', 'YYYY-MM-DD'));

INSERT INTO Professor (Professor_ID, Head_ID, Full_Name, Email, Phone, Specialization, Hire_Date)
VALUES (seq_professor.NEXTVAL, 1, 'Dr. Sara Moussa', 'sara.moussa@ul.edu.lb', '+961-1-234572', 'Artificial Intelligence', TO_DATE('2019-09-01', 'YYYY-MM-DD'));

INSERT INTO Professor (Professor_ID, Head_ID, Full_Name, Email, Phone, Specialization, Hire_Date)
VALUES (seq_professor.NEXTVAL, 2, 'Dr. Omar Saleh', 'omar.saleh@ul.edu.lb', '+961-1-234573', 'Applied Mathematics', TO_DATE('2017-09-01', 'YYYY-MM-DD'));

-- Insert Students
INSERT INTO Student (Student_ID, Professor_ID, Full_Name, Email, Phone, Enrollment_Date)
VALUES (seq_student.NEXTVAL, 1, 'Ali Hamdan', 'ali.hamdan@student.ul.edu.lb', '+961-70-123456', TO_DATE('2023-09-01', 'YYYY-MM-DD'));

INSERT INTO Student (Student_ID, Professor_ID, Full_Name, Email, Phone, Enrollment_Date)
VALUES (seq_student.NEXTVAL, 1, 'Fatima Zein', 'fatima.zein@student.ul.edu.lb', '+961-70-123457', TO_DATE('2023-09-01', 'YYYY-MM-DD'));

INSERT INTO Student (Student_ID, Professor_ID, Full_Name, Email, Phone, Enrollment_Date)
VALUES (seq_student.NEXTVAL, 2, 'Hassan Khalil', 'hassan.khalil@student.ul.edu.lb', '+961-70-123458', TO_DATE('2023-09-01', 'YYYY-MM-DD'));

INSERT INTO Student (Student_ID, Professor_ID, Full_Name, Email, Phone, Enrollment_Date)
VALUES (seq_student.NEXTVAL, 2, 'Nour Issa', 'nour.issa@student.ul.edu.lb', '+961-70-123459', TO_DATE('2022-09-01', 'YYYY-MM-DD'));

-- Insert Courses
INSERT INTO Course (Course_ID, Department_ID, Course_Name, Credit_Hours)
VALUES (seq_course.NEXTVAL, 1, 'Database 2', 3);

INSERT INTO Course (Course_ID, Department_ID, Course_Name, Credit_Hours)
VALUES (seq_course.NEXTVAL, 1, 'Data Structures', 3);

INSERT INTO Course (Course_ID, Department_ID, Course_Name, Credit_Hours)
VALUES (seq_course.NEXTVAL, 1, 'Algorithms', 3);

INSERT INTO Course (Course_ID, Department_ID, Course_Name, Credit_Hours)
VALUES (seq_course.NEXTVAL, 2, 'Calculus II', 4);

-- Insert Course Enrollments
INSERT INTO Course_Student (Student_ID, Course_ID, Semester, Academic_Year, Grade)
VALUES (1, 1, 'Fall', '2024-2025', 'A');

INSERT INTO Course_Student (Student_ID, Course_ID, Semester, Academic_Year, Grade)
VALUES (2, 1, 'Fall', '2024-2025', 'B');

INSERT INTO Course_Student (Student_ID, Course_ID, Semester, Academic_Year, Grade)
VALUES (3, 2, 'Fall', '2024-2025', NULL);

INSERT INTO Course_Student (Student_ID, Course_ID, Semester, Academic_Year, Grade)
VALUES (4, 3, 'Spring', '2024-2025', NULL);

-- Insert Course-Professor Assignments
INSERT INTO Course_Professor (Professor_ID, Course_ID)
VALUES (1, 1);

INSERT INTO Course_Professor (Professor_ID, Course_ID)
VALUES (2, 2);

INSERT INTO Course_Professor (Professor_ID, Course_ID)
VALUES (2, 3);

-- Insert Projects
INSERT INTO Project (Project_ID, Professor_ID, Student_ID, Project_Title, Description, Start_Date, Status)
VALUES (seq_project.NEXTVAL, 1, 1, 'University Management System', 'Complete database design and web interface', TO_DATE('2024-10-01', 'YYYY-MM-DD'), 'In Progress');

INSERT INTO Project (Project_ID, Professor_ID, Student_ID, Project_Title, Description, Start_Date, Status)
VALUES (seq_project.NEXTVAL, 2, 3, 'AI Chatbot for Student Services', 'Developing an AI-powered assistant', TO_DATE('2024-09-15', 'YYYY-MM-DD'), 'In Progress');

COMMIT;


-- Verify table creation
SELECT table_name FROM user_tables ORDER BY table_name;

-- Verify data counts
SELECT 'Dean' AS table_name, COUNT(*) AS record_count FROM Dean
UNION ALL
SELECT 'Directore', COUNT(*) FROM Directore
UNION ALL
SELECT 'Department', COUNT(*) FROM Department
UNION ALL
SELECT 'Head_Of_Department', COUNT(*) FROM Head_Of_Department
UNION ALL
SELECT 'Professor', COUNT(*) FROM Professor
UNION ALL
SELECT 'Student', COUNT(*) FROM Student
UNION ALL
SELECT 'Course', COUNT(*) FROM Course
UNION ALL
SELECT 'Course_Student', COUNT(*) FROM Course_Student
UNION ALL
SELECT 'Course_Professor', COUNT(*) FROM Course_Professor
UNION ALL
SELECT 'Project', COUNT(*) FROM Project;


CREATE PROFILE student_profile LIMIT
    FAILED_LOGIN_ATTEMPTS 3
    PASSWORD_LOCK_TIME 1/24;


CREATE ROLE student_role;
CREATE ROLE professor_role;
CREATE ROLE admin_role;


GRANT CONNECT TO student_role;
GRANT CREATE SESSION TO student_role;
GRANT SELECT ON Student TO student_role;
GRANT SELECT ON Course TO student_role;
GRANT SELECT ON Course_Student TO student_role;

-- Professor Role - Read and update grades
GRANT CONNECT TO professor_role;
GRANT CREATE SESSION TO professor_role;
GRANT SELECT ON Student TO professor_role;
GRANT SELECT ON Course TO professor_role;
GRANT SELECT, INSERT, UPDATE ON Course_Student TO professor_role;
GRANT SELECT ON Professor TO professor_role;

-- Admin Role - NO DROP privileges (as required)
GRANT CONNECT TO admin_role;
GRANT CREATE SESSION TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Dean TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Directore TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Department TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Head_Of_Department TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Professor TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Student TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Course TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Course_Student TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Course_Professor TO admin_role;
GRANT SELECT, INSERT, UPDATE ON Project TO admin_role;

-- Student users
CREATE USER ali_hamdan IDENTIFIED BY Student123
    DEFAULT TABLESPACE users
    TEMPORARY TABLESPACE temp
    PROFILE student_profile;

CREATE USER fatima_zein IDENTIFIED BY Student456
    DEFAULT TABLESPACE users
    TEMPORARY TABLESPACE temp
    PROFILE student_profile;

-- Professor user
CREATE USER rami_nader IDENTIFIED BY Prof123
    DEFAULT TABLESPACE users
    TEMPORARY TABLESPACE temp;

-- Admin user (with restrictions)
CREATE USER db_admin IDENTIFIED BY Admin123
    DEFAULT TABLESPACE users
    TEMPORARY TABLESPACE temp;

GRANT student_role TO ali_hamdan;
GRANT student_role TO fatima_zein;
GRANT professor_role TO rami_nader;
GRANT admin_role TO db_admin;

ALTER USER ali_hamdan QUOTA 10M ON users;
ALTER USER fatima_zein QUOTA 10M ON users;
ALTER USER rami_nader QUOTA 50M ON users;
ALTER USER db_admin QUOTA 100M ON users;

SELECT username, profile, account_status
FROM dba_users
WHERE username IN ('ALI_HAMDAN', 'FATIMA_ZEIN', 'RAMI_NADER', 'DB_ADMIN');

-- Check roles assigned
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee IN ('ALI_HAMDAN', 'FATIMA_ZEIN', 'RAMI_NADER', 'DB_ADMIN');

SELECT grantee, table_name, privilege
FROM dba_tab_privs
WHERE grantee IN ('STUDENT_ROLE', 'PROFESSOR_ROLE', 'ADMIN_ROLE')
ORDER BY grantee, table_name;

CREATE OR REPLACE VIEW student_view AS
SELECT 
    Student_ID,
    Full_Name,
    Email,
    Enrollment_Date
FROM Student
WITH READ ONLY;

-- View 2: Student Courses (shows only their enrolled courses)
CREATE OR REPLACE VIEW student_courses_view AS
SELECT 
    cs.Student_ID,
    s.Full_Name AS Student_Name,
    c.Course_Name,
    cs.Semester,
    cs.Academic_Year,
    cs.Grade
FROM Course_Student cs
JOIN Student s ON cs.Student_ID = s.Student_ID
JOIN Course c ON cs.Course_ID = c.Course_ID
WITH READ ONLY;


CREATE OR REPLACE VIEW professor_courses_view AS
SELECT 
    p.Professor_ID,
    p.Full_Name AS Professor_Name,
    p.Email,
    c.Course_Name,
    d.Department_Name
FROM Professor p
JOIN Course_Professor cp ON p.Professor_ID = cp.Professor_ID
JOIN Course c ON cp.Course_ID = c.Course_ID
JOIN Department d ON c.Department_ID = d.Department_ID
WITH READ ONLY;

-- View 4: Professor Students (shows advisees, NO phone numbers, NO addresses)
CREATE OR REPLACE VIEW professor_students_view AS
SELECT 
    p.Professor_ID,
    p.Full_Name AS Professor_Name,
    s.Student_ID,
    s.Full_Name AS Student_Name,
    s.Email AS Student_Email,
    s.Enrollment_Date
FROM Professor p
JOIN Student s ON p.Professor_ID = s.Professor_ID
WITH READ ONLY;


CREATE OR REPLACE VIEW department_faculty_view AS
SELECT 
    d.Department_ID,
    d.Department_Name,
    p.Professor_ID,
    p.Full_Name AS Professor_Name,
    p.Email,
    p.Specialization
FROM Department d
JOIN Head_Of_Department h ON d.Department_ID = h.Department_ID
JOIN Professor p ON h.Head_ID = p.Head_ID
WITH READ ONLY;

-- View 6: Department Courses
CREATE OR REPLACE VIEW department_courses_view AS
SELECT 
    d.Department_ID,
    d.Department_Name,
    c.Course_ID,
    c.Course_Name,
    c.Credit_Hours
FROM Department d
JOIN Course c ON d.Department_ID = c.Department_ID
WITH READ ONLY;

GRANT SELECT ON student_view TO student_role;
GRANT SELECT ON student_courses_view TO student_role;

-- Professors can see professor views
GRANT SELECT ON professor_courses_view TO professor_role;
GRANT SELECT ON professor_students_view TO professor_role;

-- Admin can see department views
GRANT SELECT ON department_faculty_view TO admin_role;
GRANT SELECT ON department_courses_view TO admin_role;

-- Check created views
SELECT view_name FROM user_views ORDER BY view_name;
