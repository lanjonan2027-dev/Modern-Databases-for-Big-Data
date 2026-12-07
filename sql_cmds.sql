--Creating database
CREATE DATABASE LabDemo;
GO
USE LabDemo;
GO

--Unnormalized table
CREATE TABLE STUDENT_COURSE (
    RollNo INT,
    StudentName VARCHAR(50),
    CourseID VARCHAR(5),
    CourseName VARCHAR(50),
    Instructor VARCHAR(50),
    PRIMARY KEY (RollNo, CourseID)
);

INSERT INTO STUDENT_COURSE VALUES
(1,'Bob','C1','DBMS','Rao'),
(1,'Bob','C2','Java','Nair'),
(2,'Dan','C1','DBMS','Rao'),
(3,'Meena','C1','DBMS','Rao');

SELECT * FROM STUDENT_COURSE;

--Anomalies before normalization
--Insertion anomaly 

INSERT INTO STUDENT_COURSE (CourseID, CourseName, Instructor)
VALUES ('C3', 'Python', 'Kumar');

--Update anomaly

BEGIN TRAN;
UPDATE STUDENT_COURSE SET Instructor = 'Kumar'
WHERE CourseID = 'C1' AND RollNo = 1;
SELECT * FROM STUDENT_COURSE WHERE CourseID = 'C1';
ROLLBACK;

--Deletion anomaly

BEGIN TRAN;
DELETE FROM STUDENT_COURSE WHERE RollNo = 3;
SELECT * FROM STUDENT_COURSE;
ROLLBACK;



--solution
--creating three seperate tables
CREATE TABLE STUDENT (
    RollNo INT PRIMARY KEY,
    StudentName VARCHAR(50)
);

CREATE TABLE COURSE (
    CourseID VARCHAR(5) PRIMARY KEY,
    CourseName VARCHAR(50),
    Instructor VARCHAR(50)
);

CREATE TABLE ENROLLMENT (
    RollNo INT FOREIGN KEY REFERENCES STUDENT(RollNo),
    CourseID VARCHAR(5) FOREIGN KEY REFERENCES COURSE(CourseID),
    PRIMARY KEY (RollNo, CourseID)
);

--Copy the data and view it
INSERT INTO STUDENT SELECT DISTINCT RollNo, StudentName FROM STUDENT_COURSE;
INSERT INTO COURSE SELECT DISTINCT CourseID, CourseName, Instructor FROM STUDENT_COURSE;
INSERT INTO ENROLLMENT SELECT RollNo, CourseID FROM STUDENT_COURSE;

SELECT * FROM STUDENT;
SELECT * FROM COURSE;
SELECT * FROM ENROLLMENT;


--insertion anomaly solved
INSERT INTO COURSE VALUES ('C3', 'Python', 'Kumar');
SELECT * FROM COURSE;


--update anomaly solved
UPDATE COURSE SET Instructor = 'Kumar' WHERE CourseID = 'C1';

SELECT s.RollNo, s.StudentName, c.CourseID, c.CourseName, c.Instructor
FROM ENROLLMENT e
JOIN STUDENT s ON e.RollNo = s.RollNo
JOIN COURSE c ON e.CourseID = c.CourseID;


--deletion anomaly solved
DELETE FROM ENROLLMENT WHERE RollNo = 3 AND CourseID = 'C1';

SELECT * FROM STUDENT;
SELECT * FROM COURSE;
SELECT * FROM ENROLLMENT;
