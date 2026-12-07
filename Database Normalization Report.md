# Significance of Database Normalization: A Demonstration using MS SQL Server

Dec 7, 2026 · @Lan

## 1. Aim and Tools Used

**Aim:** To demonstrate the significance of database normalization by showing the insertion, update and deletion anomalies in an unnormalized table, and how splitting it into normalized tables removes them.

**Tools used:**

- Microsoft SQL Server (Developer Edition)
- SQL Server Management Studio (SSMS)
- Windows laptop

## 2. Installation and Setup

**2.1 Installing SQL Server.** SQL Server Developer Edition was downloaded from the Microsoft website and installed using the standard setup. It installs as the default instance, so the server name is `localhost`.



**2.2 Installing SSMS.** SQL Server Management Studio (SSMS) was downloaded from Microsoft and installed, and the laptop was restarted. SSMS is the window used to type and run SQL commands. On first launch it shows a sign-in page, which was skipped using "Skip and add accounts later".



**2.3 Connecting to the server.** The following settings were used in the Connect to Server box:

| Setting | Value |
| --- | --- |
| Server name | localhost |
| Authentication | Windows Authentication |
| Trust server certificate | Ticked (under Options) |


**2.4 Creating the database.** A new query window was opened and the database was created and selected:

```sql
CREATE DATABASE LabDemo;
GO
USE LabDemo;
GO
```

The database LabDemo was chosen in the database dropdown on the toolbar so that every query runs against it.



## 3. Theory

**Normalization** is the process of organizing data into smaller, related tables to remove redundancy and avoid anomalies. It is done by applying rules called normal forms.

**Anomalies** are problems caused by redundant data in one large table:

- **Insertion anomaly:** new data cannot be added unless unrelated data is also present.
- **Update anomaly:** the same fact is stored in many rows, so changing it in only some rows leaves inconsistent data.
- **Deletion anomaly:** deleting one record also destroys other, unrelated information.

**Normal forms used:**

| Normal form | Rule |
| --- | --- |
| 1NF | Every column holds a single value, with no repeating groups. |
| 2NF | No partial dependency: every non-key column depends on the whole primary key. |
| 3NF | No transitive dependency: non-key columns depend only on the key. |

## 4. Unnormalized Table and Its Anomalies

**4.1 The table.** One table, STUDENT\_COURSE, stores student and course details together. Its primary key is (RollNo, CourseID).

```sql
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
```

| RollNo | StudentName | CourseID | CourseName | Instructor |
| --- | --- | --- | --- | --- |
| 1 | Bob | C1 | DBMS | Rao |
| 1 | Bob | C2 | Java | Nair |
| 2 | Dan | C1 | DBMS | Rao |
| 3 | Meena | C1 | DBMS | Rao |


**Observation:** Student names repeat for each course, and course details (DBMS, Rao) repeat for each student. This redundancy causes the anomalies below.

**4.2 Insertion anomaly.** A new course, C3 Python, is added with no student:

```sql
INSERT INTO STUDENT_COURSE (CourseID, CourseName, Instructor)
VALUES ('C3', 'Python', 'Kumar');
```

SQL Server gives an error because RollNo is part of the primary key and cannot be NULL.


*Figure caption: A course cannot be added without a student.*

**4.3 Update anomaly.** The instructor of DBMS is changed for only one row. BEGIN TRAN starts a trial run and ROLLBACK undoes it, so the data stays unchanged after the demonstration.

```sql
BEGIN TRAN;
UPDATE STUDENT_COURSE SET Instructor = 'Kumar'
WHERE CourseID = 'C1' AND RollNo = 1;
SELECT * FROM STUDENT_COURSE WHERE CourseID = 'C1';
ROLLBACK;
```

The result shows the same course, DBMS, with two different instructors (Kumar and Rao), so the data is inconsistent.


*Figure caption: Updating one row leaves the same course with two different instructors.*

**4.4 Deletion anomaly.** The only enrollment of student Meena is deleted:

```sql
BEGIN TRAN;
DELETE FROM STUDENT_COURSE WHERE RollNo = 3;
SELECT * FROM STUDENT_COURSE;
ROLLBACK;
```

Only 3 rows remain. Meena has disappeared completely, so the student's details were lost along with the enrollment.


*Figure caption: Deleting an enrollment also deletes the student's information.*

## 5. Normalization (the Solution)

The single table is split into three tables so that each fact is stored once.

| Table | Columns | Key |
| --- | --- | --- |
| STUDENT | RollNo, StudentName | RollNo (primary) |
| COURSE | CourseID, CourseName, Instructor | CourseID (primary) |
| ENROLLMENT | RollNo, CourseID | (RollNo, CourseID) primary; both are foreign keys |

**5.1 Creating the tables**

```sql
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
```


**5.2 Copying the existing data**

```sql
INSERT INTO STUDENT SELECT DISTINCT RollNo, StudentName FROM STUDENT_COURSE;
INSERT INTO COURSE SELECT DISTINCT CourseID, CourseName, Instructor FROM STUDENT_COURSE;
INSERT INTO ENROLLMENT SELECT RollNo, CourseID FROM STUDENT_COURSE;
```

**5.3 Viewing the result**

```sql
SELECT * FROM STUDENT;
SELECT * FROM COURSE;
SELECT * FROM ENROLLMENT;
```

Each student and each course now appears exactly once. The ENROLLMENT table only links them.


**5.4 Normal forms satisfied.** All columns hold single values (1NF). Student details depend only on RollNo and course details depend only on CourseID, so there is no partial dependency (2NF). Every non-key column depends only on its table's key (3NF).

## 6. Anomalies Solved

**6.1 Insertion anomaly solved.** The course C3 Python is added to the COURSE table with no student:

```sql
INSERT INTO COURSE VALUES ('C3', 'Python', 'Kumar');
SELECT * FROM COURSE;
```

The insert succeeds and the new row appears in the table.


*Figure caption: After normalization, a course can be added without any student.*

**6.2 Update anomaly solved.** The instructor of DBMS is stored in one row only, so one update changes it everywhere:

```sql
UPDATE COURSE SET Instructor = 'Kumar' WHERE CourseID = 'C1';

SELECT s.RollNo, s.StudentName, c.CourseID, c.CourseName, c.Instructor
FROM ENROLLMENT e
JOIN STUDENT s ON e.RollNo = s.RollNo
JOIN COURSE c ON e.CourseID = c.CourseID;
```

Every DBMS row now shows Kumar, so nothing is inconsistent.


*Figure caption: After normalization, one update changes the instructor everywhere.*

**6.3 Deletion anomaly solved.** Meena's enrollment in C1 is deleted:

```sql
DELETE FROM ENROLLMENT WHERE RollNo = 3 AND CourseID = 'C1';

SELECT * FROM STUDENT;
SELECT * FROM COURSE;
SELECT * FROM ENROLLMENT;
```

Meena is still in STUDENT, DBMS is still in COURSE, and only her link in ENROLLMENT is gone.


*Figure caption: After normalization, deleting an enrollment does not remove the student or the course.*

**Summary of results**

| Anomaly | Before normalization | After normalization |
| --- | --- | --- |
| Insertion | Course cannot be added without a student (error) | Course added to COURSE alone |
| Update | Two instructors for one course | One update fixes every row |
| Deletion | Deleting an enrollment loses the student | Student and course stay in their own tables |

## 7. Conclusion

Normalization splits one large table into smaller related tables, so each fact is stored only once. The demonstration showed that this removes the insertion, update and deletion anomalies, reduces redundancy and keeps the data consistent.

The trade-off is that data from several tables must be combined with joins, so read-heavy systems sometimes denormalize on purpose for speed.
