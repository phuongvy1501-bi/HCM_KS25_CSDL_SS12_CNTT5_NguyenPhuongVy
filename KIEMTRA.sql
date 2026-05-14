-- Tạo CSDL
CREATE DATABASE QLSinhVien;
USE QLSinhVien;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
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

INSERT INTO Course VALUES
('CS101', 'C Programming', 3), 
('CS102', 'Database Management', 4),
('BA201', 'Principles of Marketing', 3), 
('ACC301', 'Financial Accounting', 3),
('CS103', 'Java Programming', 4),
('C00001', 'Database Systems', 4);

INSERT INTO Enrollment VALUES
('S00001', 'CS101', 8.5),
('S00001', 'CS102', 7.0),
('S00002', 'CS101', 9.0),
('S00002', 'CS103', 8.0),
('S00005', 'CS102', 6.5),
('S00008', 'CS101', 7.5),
('S00003', 'BA201', 8.0),
('S00006', 'BA201', 7.5),
('S00004', 'ACC301', 9.5),
('S00007', 'ACC301', 8.0),
('S00001', 'C00001', 7.5),
('S00002', 'C00001', 8.0),
('S00005', 'C00001', 6.0),
('S00008', 'C00001', 7.0);

-- Câu 1: ViewStudentBasic
CREATE VIEW ViewStudentBasic AS
SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

-- Câu 2: Index
CREATE INDEX idxFullName ON Student(FullName);

-- Câu 3: Procedure GetStudentsIT
DELIMITER //
CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT s.StudentID, s.FullName, d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //
DELIMITER ;

CALL GetStudentsIT();

-- Câu 4a:
CREATE VIEW ViewStudentCountByDept AS
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptName;

-- Câu 4b: Khoa nhiều SV nhất
SELECT * FROM ViewStudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;

-- Câu 5a: Procedure GetTopScoreStudent
DELIMITER //
CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
    SELECT s.StudentID, s.FullName, e.Score
    FROM Enrollment e
    JOIN Student s ON e.StudentID = s.StudentID
    WHERE e.CourseID = varCourseID
    ORDER BY e.Score DESC
    LIMIT 1;
END //
DELIMITER ;

-- Câu 5b: Gọi thủ tục cho môn Database Systems
CALL GetTopScoreStudent('C00001');

---------------------------------------------------
-- PHẦN C
---------------------------------------------------

-- Câu 6a: ViewITEnrollmentDB
CREATE VIEW ViewITEnrollmentDB AS
SELECT e.StudentID, e.CourseID, e.Score
FROM Enrollment e
JOIN Student s ON e.StudentID = s.StudentID
JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology'
  AND e.CourseID = 'C00001'
WITH CHECK OPTION;

-- Câu 6b: Procedure UpdateScoreITDB
DELIMITER //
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
END //
DELIMITER ;

-- Câu 6c: Gọi thủ tục kiểm tra
SET @newScore = 12.0;
CALL UpdateScoreITDB('S00001', @newScore);
SELECT @newScore;
SELECT * FROM ViewITEnrollmentDB;
