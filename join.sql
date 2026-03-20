/***************************************************************
***************************** JOIN ***************************** 
***************************************************************/


/******************** Create a Database **********************/

CREATE DATABASE IF NOT EXISTS `joins_db`;
USE `joins_db`;

CREATE TABLE tblDepartment (
    Id INT PRIMARY KEY,
    DepartmentName VARCHAR(50),
    Location VARCHAR(50),
    DepartmentHead VARCHAR(50)
);

INSERT IGNORE INTO tblDepartment 
(Id, DepartmentName, Location, DepartmentHead) 
VALUES
(1, 'IT', 'London', 'Rick'),
(2, 'Payroll', 'Delhi', 'Ron'),
(3, 'HR', 'New York', 'Christie'),
(4, 'Other Department', 'Sydney', 'Cindrella');

CREATE TABLE IF NOT EXISTS tblEmployee (
    ID INT PRIMARY KEY,
    Name VARCHAR(50),
    Gender VARCHAR(10),
    Salary INT,
    DepartmentId INT NULL,
    FOREIGN KEY (DepartmentId) REFERENCES tblDepartment(Id)
);

INSERT IGNORE INTO tblEmployee (ID, Name, Gender, Salary, DepartmentId) 
VALUES
(1, 'Tom', 'Male', 4000, 1),
(2, 'Pam', 'Female', 3000, 3),
(3, 'John', 'Male', 3500, 1),
(4, 'Sam', 'Male', 4500, 2),
(5, 'Todd', 'Male', 2800, 2),
(6, 'Ben', 'Male', 7000, 1),
(7, 'Sara', 'Female', 4800, 3),
(8, 'Valarie', 'Female', 5500, 1),
(9, 'James', 'Male', 6500, NULL),
(10, 'Russell', 'Male', 8800, NULL);

SELECT * FROM tblEmployee;

SELECT * FROM tblDepartment;


/******************** INNER JOIN  / JOIN ********************/

SELECT *
FROM 
tblEmployee
INNER JOIN
tblDepartment
ON tblDepartment.Id = tblEmployee.DepartmentId;

SELECT Name, Gender, Salary, DepartmentName
FROM 
tblEmployee
JOIN
tblDepartment
ON tblDepartment.Id = tblEmployee.DepartmentId;


/******************** OUTER LEFT JOIN / LEFT JOIN ********************/

SELECT * 
FROM 
tblEmployee
LEFT JOIN
tblDepartment
ON tblDepartment.Id = tblEmployee.DepartmentId;

SELECT Name, Gender, Salary, DepartmentName 
FROM 
tblEmployee
LEFT OUTER JOIN
tblDepartment
ON tblDepartment.Id = tblEmployee.DepartmentId;


/******************** OUTER RIGHT JOIN / RIGHT JOIN ********************/

SELECT * 
FROM 
tblEmployee E
RIGHT JOIN
tblDepartment D
ON D.Id = E.DepartmentId;

SELECT Name, Gender, Salary, DepartmentName 
FROM 
tblEmployee E
RIGHT JOIN
tblDepartment D
ON D.Id = E.DepartmentId;

/********************  FULL JOIN ********************/

SELECT *
FROM tblEmployee E
LEFT JOIN tblDepartment D
ON D.Id = E.DepartmentId
UNION
SELECT *
FROM tblEmployee E
RIGHT JOIN tblDepartment D
ON D.Id = E.DepartmentId;


SELECT Name, Gender, Salary, DepartmentName
FROM tblEmployee E
LEFT JOIN tblDepartment D
ON D.Id = E.DepartmentId
UNION
SELECT Name, Gender, Salary, DepartmentName
FROM tblEmployee E
RIGHT JOIN tblDepartment D
ON D.Id = E.DepartmentId;


/*** Retrieve only the non matching rows from the left table ***/

SELECT Name, Gender, Salary, DepartmentName
FROM
tblEmployee E
LEFT JOIN
tblDepartment D
ON E.DepartmentId = D.ID
WHERE D.ID IS NULL;


/*** Retrieve only the non matching rows from the right table ***/

SELECT Name, Gender, Salary, DepartmentName
FROM
tblEmployee E
RIGHT JOIN
tblDepartment D
ON E.DepartmentId = D.ID
WHERE E.DepartmentId IS NULL;


/* Retrieve only the non matching rows from both the left and the right tables */

SELECT Name, Gender, Salary, DepartmentName
FROM
tblEmployee E
LEFT JOIN
tblDepartment D
ON E.DepartmentId = D.ID
WHERE D.ID IS NULL
UNION
SELECT Name, Gender, Salary, DepartmentName
FROM
tblEmployee E
RIGHT JOIN
tblDepartment D
ON E.DepartmentId = D.ID
WHERE E.DepartmentId IS NULL;