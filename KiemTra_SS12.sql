CREATE DATABASE StudentDB;
USE StudentDB;

CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2),
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO Department VALUES
('D001', 'Information Technology'),
('D002', 'Business'),
('D003', 'Design');

INSERT INTO Student VALUES
('S00001', 'Nguyen Van A', 'Male', '2004-01-10', 'D001'),
('S00002', 'Tran Thi B', 'Female', '2004-03-12', 'D001'),
('S00003', 'Le Van C', 'Male', '2003-09-21', 'D002'),
('S00004', 'Pham Thi D', 'Female', '2004-11-15', 'D003');

INSERT INTO Course VALUES
('C00001', 'Database Systems', 3),
('C00002', 'Java Programming', 4),
('C00003', 'Marketing', 2);

INSERT INTO Enrollment VALUES
('S00001', 'C00001', 8.5),
('S00002', 'C00003', 9.0),
('S00003', 'C00001', 7.0),
('S00001', 'C00002', 8.0);

-- Phần A.
-- CÂU 1.
CREATE VIEW ViewStudentBasic AS
SELECT 
    s.StudentID,
    s.FullName,
    d.DeptName
FROM Student s
INNER JOIN Department d
ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

-- CÂU 2.
CREATE INDEX idxFullName
ON Student(FullName);

-- CÂU 3
DELIMITER $$
CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        s.Gender,
        s.BirthDate,
        d.DeptName
    FROM Student s
    JOIN Department d
    ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END $$
DELIMITER $$

CALL GetStudentsIT();

-- PHẦN B
-- CÂU 4a
CREATE VIEW ViewStudentCountByDept AS
SELECT 
    d.DeptName,
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s
ON d.DeptID = s.DeptID
GROUP BY d.DeptName;

-- CÂU 4b
SELECT *
FROM ViewStudentCountByDept
WHERE TotalStudents = (
    SELECT MAX(TotalStudents)
    FROM ViewStudentCountByDept
);

-- CÂU 5a
DELIMITER $$
CREATE PROCEDURE GetTopScoreStudent(
    IN varCourseID VARCHAR(6)
)
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        e.Score,
        c.CourseName
    FROM Enrollment e
    JOIN Student s
        ON e.StudentID = s.StudentID
    JOIN Course c
        ON e.CourseID = c.CourseID
    WHERE e.CourseID = varCourseID
    AND e.Score = (
        SELECT MAX(Score)
        FROM Enrollment
        WHERE CourseID = varCourseID
    );
END $$
DELIMITER ;

-- CÂU 5b
CALL GetTopScoreStudent('C00001');


-- PHẦN C
-- CÂU 6a
CREATE VIEW ViewITEnrollmentDB AS
SELECT 
    e.StudentID,
    e.CourseID,
    e.Score
FROM Enrollment e
JOIN Student s
    ON e.StudentID = s.StudentID
JOIN Department d
    ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology'
AND e.CourseID = 'C00001'
WITH CHECK OPTION;

-- CÂU 6b
DELIMITER $$
CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
END $$
DELIMITER ;

-- CÂU 6c
SET @newScore = 11;
CALL UpdateScoreITDB('S00001', @newScore);
SELECT @newScore AS FinalScore;

SELECT * FROM ViewITEnrollmentDB;