-- University Course Management System

CREATE DATABASE IF NOT EXISTS university_course_management;
USE university_course_management;

-- Drop child tables first because they depend on parent tables through foreign keys.
DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS Courses;
DROP TABLE IF EXISTS Students;
DROP TABLE IF EXISTS Instructors;

-- Drop the parent table after its dependent tables are removed.
DROP TABLE IF EXISTS Departments;

-- create the student department table

CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE
);

-- create the students table

CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(60) NOT NULL,
    LastName VARCHAR(60) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    BirthDate DATE NOT NULL,
    EnrollmentDate DATE NOT NULL
);

-- create the students instructors table

CREATE TABLE Instructors (
    InstructorID INT PRIMARY KEY,
    FirstName VARCHAR(60) NOT NULL,
    LastName VARCHAR(60) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    DepartmentID INT NOT NULL,
    Salary DECIMAL(10, 2) NOT NULL CHECK (Salary >= 0),
    CONSTRAINT fk_instructors_department FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID)
);

-- create the students courses table

CREATE TABLE Courses (
    CourseID INT PRIMARY KEY,
    CourseName VARCHAR(150) NOT NULL,
    DepartmentID INT NOT NULL,
    Credits TINYINT UNSIGNED NOT NULL,
    CONSTRAINT fk_courses_department FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID)
);

-- create the students enrollments table

CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    EnrollmentDate DATE NOT NULL,
    CONSTRAINT fk_enrollments_student FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID),
    CONSTRAINT fk_enrollments_course FOREIGN KEY (CourseID)
        REFERENCES Courses(CourseID),
    CONSTRAINT uq_student_course UNIQUE (StudentID, CourseID)
);

-- Add students sample data

INSERT INTO Departments (DepartmentID, DepartmentName) VALUES
(1, 'Computer Science'),
(2, 'Mathematics');

-- Add students sample data

INSERT INTO Students (StudentID, FirstName, LastName, Email, BirthDate, EnrollmentDate) VALUES
(1, 'John', 'Doe', 'john.doe@email.com', '2000-01-15', '2022-08-01'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '1999-05-25', '2021-08-01');

-- Add students sample instructors data

INSERT INTO Instructors (InstructorID, FirstName, LastName, Email, DepartmentID, Salary) VALUES
(1, 'Alice', 'Johnson', 'alice.johnson@univ.com', 1, 72000.00),
(2, 'Bob', 'Lee', 'bob.lee@univ.com', 2, 68000.00);

-- Add students sample courses data

INSERT INTO Courses (CourseID, CourseName, DepartmentID, Credits) VALUES
(101, 'Introduction to SQL', 1, 3),
(102, 'Data Structures', 2, 4);

-- Add students sample enrollments data

INSERT INTO Enrollments (EnrollmentID, StudentID, CourseID, EnrollmentDate) VALUES
(1, 1, 101, '2022-08-01'),
(2, 2, 102, '2021-08-01');

-- 1. CRUD examples: SELECT, INSERT, UPDATE, and DELETE (the last three are
-- wrapped in a transaction and rolled back so the sample data remains intact).
SELECT * FROM Departments;
SELECT * FROM Students;
SELECT * FROM Instructors;
SELECT * FROM Courses;
SELECT * FROM Enrollments;
START TRANSACTION;
INSERT INTO Departments (DepartmentID, DepartmentName) VALUES (99, 'Temporary Department');
INSERT INTO Students (StudentID, FirstName, LastName, Email, BirthDate, EnrollmentDate)
VALUES (99, 'Sample', 'Student', 'sample.student@example.edu', '2004-01-01', CURRENT_DATE());
INSERT INTO Instructors (InstructorID, FirstName, LastName, Email, DepartmentID, Salary)
VALUES (99, 'Sample', 'Instructor', 'sample.instructor@example.edu', 99, 50000.00);
INSERT INTO Courses (CourseID, CourseName, DepartmentID, Credits)
VALUES (999, 'Temporary Course', 99, 1);
INSERT INTO Enrollments (EnrollmentID, StudentID, CourseID, EnrollmentDate)
VALUES (999, 99, 999, CURRENT_DATE());
UPDATE Students SET LastName = 'Updated' WHERE StudentID = 99;
UPDATE Instructors SET Salary = 51000.00 WHERE InstructorID = 99;
UPDATE Courses SET Credits = 2 WHERE CourseID = 999;
UPDATE Enrollments SET EnrollmentDate = DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
WHERE EnrollmentID = 999;
DELETE FROM Enrollments WHERE EnrollmentID = 999;
DELETE FROM Courses WHERE CourseID = 999;
DELETE FROM Instructors WHERE InstructorID = 99;
DELETE FROM Students WHERE StudentID = 99;
DELETE FROM Departments WHERE DepartmentID = 99;
ROLLBACK;

-- 2. Students whose university enrollment began after 2022.
SELECT StudentID, FirstName, LastName, EnrollmentDate
FROM Students
WHERE EnrollmentDate >= '2023-01-01';

-- 3. Mathematics courses, limited to five rows.
SELECT c.CourseID, c.CourseName, c.DepartmentID, c.Credits
FROM Courses AS c
JOIN Departments AS d ON d.DepartmentID = c.DepartmentID
WHERE d.DepartmentName = 'Mathematics'
ORDER BY c.CourseID
LIMIT 5;

-- 4. Course enrollment counts, retaining courses with more than five students.
SELECT c.CourseID, c.CourseName, COUNT(e.StudentID) AS StudentCount
FROM Courses AS c
LEFT JOIN Enrollments AS e ON e.CourseID = c.CourseID
GROUP BY c.CourseID, c.CourseName
HAVING COUNT(e.StudentID) > 5;

-- 5. Students enrolled in both named courses.
SELECT s.StudentID, s.FirstName, s.LastName
FROM Students AS s
JOIN Enrollments AS e ON e.StudentID = s.StudentID
JOIN Courses AS c ON c.CourseID = e.CourseID
WHERE c.CourseName IN ('Introduction to SQL', 'Data Structures')
GROUP BY s.StudentID, s.FirstName, s.LastName
HAVING COUNT(DISTINCT c.CourseName) = 2;

-- 6. Students enrolled in either named course (or both), without duplicates.
SELECT DISTINCT s.StudentID, s.FirstName, s.LastName
FROM Students AS s
JOIN Enrollments AS e ON e.StudentID = s.StudentID
JOIN Courses AS c ON c.CourseID = e.CourseID
WHERE c.CourseName IN ('Introduction to SQL', 'Data Structures');

-- 7. Average credits across all courses.
SELECT AVG(Credits) AS AverageCourseCredits FROM Courses;

-- 8. Highest instructor salary in Computer Science.
SELECT MAX(i.Salary) AS MaximumSalary
FROM Instructors AS i
JOIN Departments AS d ON d.DepartmentID = i.DepartmentID
WHERE d.DepartmentName = 'Computer Science';

-- 9. Distinct enrolled students by course department.
SELECT d.DepartmentID, d.DepartmentName, COUNT(DISTINCT e.StudentID) AS StudentCount
FROM Departments AS d
LEFT JOIN Courses AS c ON c.DepartmentID = d.DepartmentID
LEFT JOIN Enrollments AS e ON e.CourseID = c.CourseID
GROUP BY d.DepartmentID, d.DepartmentName;

-- 10. INNER JOIN: students and their enrolled courses.
SELECT s.StudentID, s.FirstName, s.LastName, c.CourseID, c.CourseName
FROM Students AS s
INNER JOIN Enrollments AS e ON e.StudentID = s.StudentID
INNER JOIN Courses AS c ON c.CourseID = e.CourseID;

-- 11. LEFT JOIN: all students, whether or not they have a course enrollment.
SELECT s.StudentID, s.FirstName, s.LastName, c.CourseID, c.CourseName
FROM Students AS s
LEFT JOIN Enrollments AS e ON e.StudentID = s.StudentID
LEFT JOIN Courses AS c ON c.CourseID = e.CourseID
ORDER BY s.StudentID, c.CourseID;

-- 12. Course(s) with more than ten enrolled students, using a subquery.
SELECT CourseID, CourseName
FROM Courses
WHERE CourseID IN (
    SELECT CourseID
    FROM Enrollments
    GROUP BY CourseID
    HAVING COUNT(DISTINCT StudentID) > 10
);

-- 13. Extract the calendar year of each student's university enrollment.
SELECT StudentID, FirstName, LastName, YEAR(EnrollmentDate) AS EnrollmentYear
FROM Students;

-- 14. Concatenate instructor first and last names.
SELECT InstructorID, CONCAT(FirstName, ' ', LastName) AS InstructorName
FROM Instructors;

-- 15. Running total of enrollment records ordered by enrollment date and ID.
SELECT EnrollmentID, StudentID, CourseID, EnrollmentDate,
       COUNT(*) OVER (ORDER BY EnrollmentDate, EnrollmentID) AS RunningEnrollmentTotal
FROM Enrollments;

-- 16. A student is Senior when enrollment was more than four years ago;
-- otherwise the student is Junior. CURRENT_DATE() makes the result time-dependent.
SELECT 
    StudentID,
    FirstName,
    LastName,
    EnrollmentDate,
    CASE
        WHEN
            EnrollmentDate < DATE_SUB(CURRENT_DATE(),
                INTERVAL 4 YEAR)
        THEN
            'Senior'
        ELSE 'Junior'
    END AS StudentLevel
FROM
    Students;
