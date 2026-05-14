CREATE DATABASE StudentDB;
USE StudentDB;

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
SELECT * FROM Department ;
INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');
SELECT * FROM Student;

-- Phần A : Cơ bản 
-- Câu 1 : Hiển thị StudentID,FullName và DeptName. 
-- Viết câu lệnh truy vấn toàn bộ duy liệu 
CREATE VIEW ViewStudentBasic 
AS 
SELECT S.StudentID,S.FullName,D.DeptName
From Student S
INNER JOIN Department D ON S.DeptID = D.DeptID;
SELECT * FROM VIEWStudentBasic;
-- Câu 2 : Tạo bảng Index 
CREATE INDEX idxFullName ON Student(FullName);
-- Câu 3 : Stored Procedure GetStudentsIT
DELIMITER $$ 
CREATE PROCEDURE GetStudentIT()
BEGIN 
SELECT S.*,D.DeptName
FROM Student S
INNER JOIN Department D ON S.DeptID = D.DeptID
-- WHERE D.DeptName = "Information Technology";
-- Trường hợp dùng like 
WHERE D.DeptName like 'Information Technology';
END $$
DELIMITER ;
call GetStudentIT();
-- Phần 4 :
-- a) Tạo view 
CREATE VIEW ViewStudentCountByDept
 AS 
 SELECT D.DeptName, Count(S.studentID) AS TotalStudents
 FROM Department D
 LEFT JOIN Student S ON D.DeptID = S.DeptID
 GROUP BY D.DeptName;
 -- b) Truy vấn khoa có nhiều sinh viên nhất 
 SELECT * FROM ViewStudentCountByDept
 WHERE TotalStudents = (Select MAX(TotalStudents) 
 FROM ViewStudentCountByDept);
 
 -- Câu 5 : Tìm sinh viên điểm cao nhất theo môn học 
 DELIMITER $$ 
 CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
 BEGIN 
 SELECT S.FullName,E.Score,C.CourseName
 From Student S
 JOIN Enrollment E ON S.StudentID = E.StudentID
 JOIN Course C ON E.CourseID = C.CourseID
 Where E.CourseID= varCourseID
 AND E.Score =(SELECT MAX(Score) From Enrollment
 WHERE CourseID= varCourseID);
 END $$
 DELIMITER ;
 
  -- GỌI THỦ TỤC
 CALL GetTopScoreStudent('C00001');
 
 -- Câu 6 : Quản lý cập nhật điểm nâng cao 
 CREATE VIEW ViewITEnrollmentDB AS
SELECT E.StudentID, E.CourseID, E.Score
FROM Enrollment E
JOIN Student S ON E.StudentID = S.StudentID
WHERE S.DeptID = 'IT' AND E.CourseID = 'C00001'
WITH CHECK OPTION;

DELIMITER $$
CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN

    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    -- Cập nhật thông qua View
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
END $$
DELIMITER ;

SET @myScore = 12.00;


CALL UpdateScoreITDB('S00001', @myScore);


SELECT @myScore AS FinalScore;


SELECT * FROM ViewITEnrollmentDB;
 

 






