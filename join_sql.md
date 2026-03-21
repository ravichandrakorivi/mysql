# JOIN

`UNION`, `UNION ALL`, and `JOIN` are all used to combine data in SQL, but they do so in fundamentally different ways: `JOIN` combines data horizontally into new columns, while `UNION` and `UNION ALL` combine data vertically into new rows.

The core difference between `JOIN`, `LEFT JOIN`, and `RIGHT JOIN` lies in which table’s data is preserved when no match exists, with `JOIN` (INNER) returning only matched pairs, `LEFT JOIN` preserving all left-side rows, and `RIGHT JOIN` preserving all right-side rows, filling missing matches with NULL

## Correct Order

`FROM → JOIN → ON → WHERE`

## Create a Database
```
CREATE DATABASE IF NOT EXISTS `joins_db`;
USE `joins_db`;

CREATE TABLE departments_tbl (
    id INT PRIMARY KEY,
    departmentName VARCHAR(50),
    location VARCHAR(50),
    departmentHead VARCHAR(50)
);
```

```
INSERT IGNORE INTO departments_tbl 
(id, departmentName, location, departmentHead) 
VALUES
(1, 'IT', 'London', 'Rick'),
(2, 'Payroll', 'Delhi', 'Ron'),
(3, 'HR', 'New York', 'Christie'),
(4, 'Other Department', 'Sydney', 'Cindrella');
```

```
CREATE TABLE IF NOT EXISTS employees_tbl (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    gender VARCHAR(10),
    salary INT,
    departmentId INT NULL,
    FOREIGN KEY (departmentId) REFERENCES departments_tbl(id)
);
```

```
INSERT IGNORE INTO employees_tbl (id, name, gender, salary, departmentId) VALUES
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
```

```
SELECT * FROM employees_tbl E;
```

```
+----+---------+--------+--------+--------------+
| id | name    | gender | salary | departmentId |
+----+---------+--------+--------+--------------+
|  1 | Tom     | Male   |   4000 |            1 |
|  2 | Pam     | Female |   3000 |            3 |
|  3 | John    | Male   |   3500 |            1 |
|  4 | Sam     | Male   |   4500 |            2 |
|  5 | Todd    | Male   |   2800 |            2 |
|  6 | Ben     | Male   |   7000 |            1 |
|  7 | Sara    | Female |   4800 |            3 |
|  8 | Valarie | Female |   5500 |            1 |
|  9 | James   | Male   |   6500 |         NULL |
| 10 | Russell | Male   |   8800 |         NULL |
+----+---------+--------+--------+--------------+
```

```
SELECT * FROM departments_tbl;
```

```
+----+------------------+----------+----------------+
| id | departmentName   | location | departmentHead |
+----+------------------+----------+----------------+
|  1 | IT               | London   | Rick           |
|  2 | Payroll          | Delhi    | Ron            |
|  3 | HR               | New York | Christie       |
|  4 | Other Department | Sydney   | Cindrella      |
+----+------------------+----------+----------------+
```

## INNER JOIN  / JOIN 

Returns only the matching rows.

```
SELECT *
FROM 
employees_tbl E 
INNER JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+----+---------+--------+--------+--------------+----+----------------+----------+----------------+
| id | name    | gender | salary | departmentId | id | departmentName | location | departmentHead |
+----+---------+--------+--------+--------------+----+----------------+----------+----------------+
|  1 | Tom     | Male   |   4000 |            1 |  1 | IT             | London   | Rick           |
|  3 | John    | Male   |   3500 |            1 |  1 | IT             | London   | Rick           |
|  6 | Ben     | Male   |   7000 |            1 |  1 | IT             | London   | Rick           |
|  8 | Valarie | Female |   5500 |            1 |  1 | IT             | London   | Rick           |
|  4 | Sam     | Male   |   4500 |            2 |  2 | Payroll        | Delhi    | Ron            |
|  5 | Todd    | Male   |   2800 |            2 |  2 | Payroll        | Delhi    | Ron            |
|  2 | Pam     | Female |   3000 |            3 |  3 | HR             | New York | Christie       |
|  7 | Sara    | Female |   4800 |            3 |  3 | HR             | New York | Christie       |
+----+---------+--------+--------+--------------+----+----------------+----------+----------------+
```

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
INNER JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+---------+--------+--------+----------------+
| name    | gender | salary | departmentName |
+---------+--------+--------+----------------+
| Tom     | Male   |   4000 | IT             |
| John    | Male   |   3500 | IT             |
| Ben     | Male   |   7000 | IT             |
| Valarie | Female |   5500 | IT             |
| Sam     | Male   |   4500 | Payroll        |
| Todd    | Male   |   2800 | Payroll        |
| Pam     | Female |   3000 | HR             |
| Sara    | Female |   4800 | HR             |
+---------+--------+--------+----------------+
```

## OUTER LEFT JOIN / LEFT JOIN

Returns all the matching rows + the non-matching rows from the left table.

```
SELECT *
FROM 
employees_tbl E 
LEFT JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+----+---------+--------+--------+--------------+------+----------------+----------+----------------+
| id | name    | gender | salary | departmentId | id   | departmentName | location | departmentHead |
+----+---------+--------+--------+--------------+------+----------------+----------+----------------+
|  1 | Tom     | Male   |   4000 |            1 |    1 | IT             | London   | Rick           |
|  2 | Pam     | Female |   3000 |            3 |    3 | HR             | New York | Christie       |
|  3 | John    | Male   |   3500 |            1 |    1 | IT             | London   | Rick           |
|  4 | Sam     | Male   |   4500 |            2 |    2 | Payroll        | Delhi    | Ron            |
|  5 | Todd    | Male   |   2800 |            2 |    2 | Payroll        | Delhi    | Ron            |
|  6 | Ben     | Male   |   7000 |            1 |    1 | IT             | London   | Rick           |
|  7 | Sara    | Female |   4800 |            3 |    3 | HR             | New York | Christie       |
|  8 | Valarie | Female |   5500 |            1 |    1 | IT             | London   | Rick           |
|  9 | James   | Male   |   6500 |         NULL | NULL | NULL           | NULL     | NULL           |
| 10 | Russell | Male   |   8800 |         NULL | NULL | NULL           | NULL     | NULL           |
+----+---------+--------+--------+--------------+------+----------------+----------+----------------+
```

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
LEFT OUTER JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+---------+--------+--------+----------------+
| name    | gender | salary | departmentName |
+---------+--------+--------+----------------+
| Tom     | Male   |   4000 | IT             |
| Pam     | Female |   3000 | HR             |
| John    | Male   |   3500 | IT             |
| Sam     | Male   |   4500 | Payroll        |
| Todd    | Male   |   2800 | Payroll        |
| Ben     | Male   |   7000 | IT             |
| Sara    | Female |   4800 | HR             |
| Valarie | Female |   5500 | IT             |
| James   | Male   |   6500 | NULL           |
| Russell | Male   |   8800 | NULL           |
+---------+--------+--------+----------------+
```

## OUTER RIGHT JOIN / RIGHT JOIN

Returns all the matching rows + the non-matching rows from the right table.
```
SELECT *
FROM 
employees_tbl E 
RIGHT JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+------+---------+--------+--------+--------------+----+------------------+----------+----------------+
| id   | name    | gender | salary | departmentId | id | departmentName   | location | departmentHead |
+------+---------+--------+--------+--------------+----+------------------+----------+----------------+
|    1 | Tom     | Male   |   4000 |            1 |  1 | IT               | London   | Rick           |
|    3 | John    | Male   |   3500 |            1 |  1 | IT               | London   | Rick           |
|    6 | Ben     | Male   |   7000 |            1 |  1 | IT               | London   | Rick           |
|    8 | Valarie | Female |   5500 |            1 |  1 | IT               | London   | Rick           |
|    4 | Sam     | Male   |   4500 |            2 |  2 | Payroll          | Delhi    | Ron            |
|    5 | Todd    | Male   |   2800 |            2 |  2 | Payroll          | Delhi    | Ron            |
|    2 | Pam     | Female |   3000 |            3 |  3 | HR               | New York | Christie       |
|    7 | Sara    | Female |   4800 |            3 |  3 | HR               | New York | Christie       |
| NULL | NULL    | NULL   |   NULL |         NULL |  4 | Other Department | Sydney   | Cindrella      |
+------+---------+--------+--------+--------------+----+------------------+----------+----------------+
```

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
RIGHT JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+---------+--------+--------+------------------+
| name    | gender | salary | departmentName   |
+---------+--------+--------+------------------+
| Tom     | Male   |   4000 | IT               |
| John    | Male   |   3500 | IT               |
| Ben     | Male   |   7000 | IT               |
| Valarie | Female |   5500 | IT               |
| Sam     | Male   |   4500 | Payroll          |
| Todd    | Male   |   2800 | Payroll          |
| Pam     | Female |   3000 | HR               |
| Sara    | Female |   4800 | HR               |
| NULL    | NULL   |   NULL | Other Department |
+---------+--------+--------+------------------+
```

## FULL JOIN

MySQL does NOT support `FULL JOIN`. So, the workaround is to combine both `LEFT JOIN` and `RIGHT JOIN` using `UNION`.

```
SELECT *
FROM 
employees_tbl E 
LEFT JOIN
departments_tbl D
ON E.departmentID = D.id

UNION

SELECT *
FROM 
employees_tbl E 
RIGHT JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+------+---------+--------+--------+--------------+------+------------------+----------+----------------+
| id   | name    | gender | salary | departmentId | id   | departmentName   | location | departmentHead |
+------+---------+--------+--------+--------------+------+------------------+----------+----------------+
|    1 | Tom     | Male   |   4000 |            1 |    1 | IT               | London   | Rick           |
|    2 | Pam     | Female |   3000 |            3 |    3 | HR               | New York | Christie       |
|    3 | John    | Male   |   3500 |            1 |    1 | IT               | London   | Rick           |
|    4 | Sam     | Male   |   4500 |            2 |    2 | Payroll          | Delhi    | Ron            |
|    5 | Todd    | Male   |   2800 |            2 |    2 | Payroll          | Delhi    | Ron            |
|    6 | Ben     | Male   |   7000 |            1 |    1 | IT               | London   | Rick           |
|    7 | Sara    | Female |   4800 |            3 |    3 | HR               | New York | Christie       |
|    8 | Valarie | Female |   5500 |            1 |    1 | IT               | London   | Rick           |
|    9 | James   | Male   |   6500 |         NULL | NULL | NULL             | NULL     | NULL           |
|   10 | Russell | Male   |   8800 |         NULL | NULL | NULL             | NULL     | NULL           |
| NULL | NULL    | NULL   |   NULL |         NULL |    4 | Other Department | Sydney   | Cindrella      |
+------+---------+--------+--------+--------------+------+------------------+----------+----------------+
```

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
LEFT JOIN
departments_tbl D
ON E.departmentID = D.id

UNION

SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
RIGHT JOIN
departments_tbl D
ON E.departmentID = D.id;
```

```
+---------+--------+--------+------------------+
| name    | gender | salary | departmentName   |
+---------+--------+--------+------------------+
| Tom     | Male   |   4000 | IT               |
| Pam     | Female |   3000 | HR               |
| John    | Male   |   3500 | IT               |
| Sam     | Male   |   4500 | Payroll          |
| Todd    | Male   |   2800 | Payroll          |
| Ben     | Male   |   7000 | IT               |
| Sara    | Female |   4800 | HR               |
| Valarie | Female |   5500 | IT               |
| James   | Male   |   6500 | NULL             |
| Russell | Male   |   8800 | NULL             |
| NULL    | NULL   |   NULL | Other Department |
+---------+--------+--------+------------------+
```


## Retrieve only the non-matching rows from the left table

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
LEFT JOIN
departments_tbl D
ON E.departmentID = D.id
WHERE D.id IS NULL;
```

```
+---------+--------+--------+----------------+
| name    | gender | salary | departmentName |
+---------+--------+--------+----------------+
| James   | Male   |   6500 | NULL           |
| Russell | Male   |   8800 | NULL           |
+---------+--------+--------+----------------+
```

## Retrieve only the non-matching rows from the right table

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
RIGHT JOIN
departments_tbl D
ON E.departmentID = D.id
WHERE E.departmentID IS NULL;
```

```
+------+--------+--------+------------------+
| name | gender | salary | departmentName   |
+------+--------+--------+------------------+
| NULL | NULL   |   NULL | Other Department |
+------+--------+--------+------------------+
```

## Retrieve only the non-matching rows from both the left and the right tables

```
SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
LEFT JOIN
departments_tbl D
ON E.departmentID = D.id
WHERE D.id IS NULL

UNION

SELECT name, gender, salary, departmentName
FROM 
employees_tbl E 
RIGHT JOIN
departments_tbl D
ON E.departmentID = D.id
WHERE E.departmentID IS NULL;
```

```
+---------+--------+--------+------------------+
| name    | gender | salary | departmentName   |
+---------+--------+--------+------------------+
| James   | Male   |   6500 | NULL             |
| Russell | Male   |   8800 | NULL             |
| NULL    | NULL   |   NULL | Other Department |
+---------+--------+--------+------------------+
```


# Self Join

## Create a Database

```
CREATE DATABASE self_joins_db;
USE self_joins_db;
```

```
# Inline Primary Key definition
CREATE TABLE IF NOT EXISTS employees_tbl (
    employeeId INT PRIMARY KEY,
    employeeName VARCHAR(50),
    managerId INT NULL,
    FOREIGN KEY (managerId) REFERENCES employees_tbl(employeeId)
);
```

```
# Table level Primary Key definition
CREATE TABLE IF NOT EXISTS employees_tbl (
    employeeId INT,
    employeeName VARCHAR(50),
    managerId INT NULL,
    PRIMARY KEY (employeeId),
    FOREIGN KEY (managerId) REFERENCES employees_tbl(employeeId)
);
```

```
INSERT IGNORE INTO employees_tbl 
(employeeID, employeeName, managerId) 
VALUES
(8, 'Ben', NULL),   -- top-level manager first
(5, 'Lara', 8),
(2, 'Mark', 8),
(3, 'Steve', 8),
(1, 'John', 5),
(4, 'Tom', 3),
(6, 'Simon', 2),
(7, 'David', 4),
(9, 'Stacy', 2),
(10, 'Sam', 5);
```

```
SELECT * FROM employees_tbl;
```

```
+------------+--------------+-----------+
| employeeId | employeeName | managerId |
+------------+--------------+-----------+
|          1 | John         |         5 |
|          2 | Mark         |         8 |
|          3 | Steve        |         8 |
|          4 | Tom          |         3 |
|          5 | Lara         |         8 |
|          6 | Simon        |         2 |
|          7 | David        |         4 |
|          8 | Ben          |      NULL |
|          9 | Stacy        |         2 |
|         10 | Sam          |         5 |
+------------+--------------+-----------+
```

## Self Left Join

```
SELECT * FROM 
employees_tbl E
LEFT JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+------------+--------------+-----------+------------+--------------+-----------+
| employeeId | employeeName | managerId | employeeId | employeeName | managerId |
+------------+--------------+-----------+------------+--------------+-----------+
|          1 | John         |         5 |          5 | Lara         |         8 |
|          2 | Mark         |         8 |          8 | Ben          |      NULL |
|          3 | Steve        |         8 |          8 | Ben          |      NULL |
|          4 | Tom          |         3 |          3 | Steve        |         8 |
|          5 | Lara         |         8 |          8 | Ben          |      NULL |
|          6 | Simon        |         2 |          2 | Mark         |         8 |
|          7 | David        |         4 |          4 | Tom          |         3 |
|          8 | Ben          |      NULL |       NULL | NULL         |      NULL |
|          9 | Stacy        |         2 |          2 | Mark         |         8 |
|         10 | Sam          |         5 |          5 | Lara         |         8 |
+------------+--------------+-----------+------------+--------------+-----------+
```

```
SELECT 
E.employeeName AS employee,
M.employeeName AS manager
FROM 
employees_tbl E
LEFT JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| John     | Lara    |
| Mark     | Ben     |
| Steve    | Ben     |
| Tom      | Steve   |
| Lara     | Ben     |
| Simon    | Mark    |
| David    | Tom     |
| Ben      | NULL    |
| Stacy    | Mark    |
| Sam      | Lara    |
+----------+---------+
```

## Self Inner Join

```
SELECT * FROM 
employees_tbl E
JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+------------+--------------+-----------+------------+--------------+-----------+
| employeeId | employeeName | managerId | employeeId | employeeName | managerId |
+------------+--------------+-----------+------------+--------------+-----------+
|          1 | John         |         5 |          5 | Lara         |         8 |
|          2 | Mark         |         8 |          8 | Ben          |      NULL |
|          3 | Steve        |         8 |          8 | Ben          |      NULL |
|          4 | Tom          |         3 |          3 | Steve        |         8 |
|          5 | Lara         |         8 |          8 | Ben          |      NULL |
|          6 | Simon        |         2 |          2 | Mark         |         8 |
|          7 | David        |         4 |          4 | Tom          |         3 |
|          9 | Stacy        |         2 |          2 | Mark         |         8 |
|         10 | Sam          |         5 |          5 | Lara         |         8 |
+------------+--------------+-----------+------------+--------------+-----------+
```

```
SELECT 
E.employeeName AS employee,
M.employeeName AS manager
FROM 
employees_tbl E
JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| John     | Lara    |
| Mark     | Ben     |
| Steve    | Ben     |
| Tom      | Steve   |
| Lara     | Ben     |
| Simon    | Mark    |
| David    | Tom     |
| Stacy    | Mark    |
| Sam      | Lara    |
+----------+---------+
```

## IFNULL function

```
SELECT 
E.employeeName AS employee,
IFNULL(M.employeeName, 'Head of the Dept') AS manager
FROM 
employees_tbl E
LEFT JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+----------+------------------+
| employee | manager          |
+----------+------------------+
| John     | Lara             |
| Mark     | Ben              |
| Steve    | Ben              |
| Tom      | Steve            |
| Lara     | Ben              |
| Simon    | Mark             |
| David    | Tom              |
| Ben      | Head of the Dept |
| Stacy    | Mark             |
| Sam      | Lara             |
+----------+------------------+
```

## CASE Statement

```
SELECT 
E.employeeName AS employee,
CASE WHEN M.employeeName IS NULL THEN 'Head of the dept' ELSE M.employeeName END AS manager
FROM 
employees_tbl E
LEFT JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+----------+------------------+
| employee | manager          |
+----------+------------------+
| John     | Lara             |
| Mark     | Ben              |
| Steve    | Ben              |
| Tom      | Steve            |
| Lara     | Ben              |
| Simon    | Mark             |
| David    | Tom              |
| Ben      | Head of the dept |
| Stacy    | Mark             |
| Sam      | Lara             |
+----------+------------------+
```

## COALESCE function

```
SELECT 
E.employeeName AS employee,
COALESCE(M.employeeName, 'Head of the dept') AS manager
FROM 
employees_tbl E
LEFT JOIN
employees_tbl M
ON E.managerId = M.employeeId;
```

```
+----------+------------------+
| employee | manager          |
+----------+------------------+
| John     | Lara             |
| Mark     | Ben              |
| Steve    | Ben              |
| Tom      | Steve            |
| Lara     | Ben              |
| Simon    | Mark             |
| David    | Tom              |
| Ben      | Head of the dept |
| Stacy    | Mark             |
| Sam      | Lara             |
+----------+------------------+
```

# Highest Salary and Total Salary in Each Department

```
SELECT * FROM
departments_tbl D
INNER JOIN
employees_tbl E
ON 
D.id = E.departmentId;
```

```
+----+----------------+----------+----------------+----+---------+--------+--------+--------------+
| id | departmentName | location | departmentHead | id | name    | gender | salary | departmentId |
+----+----------------+----------+----------------+----+---------+--------+--------+--------------+
|  1 | IT             | London   | Rick           |  1 | Tom     | Male   |   4000 |            1 |
|  1 | IT             | London   | Rick           |  3 | John    | Male   |   3500 |            1 |
|  1 | IT             | London   | Rick           |  6 | Ben     | Male   |   7000 |            1 |
|  1 | IT             | London   | Rick           |  8 | Valarie | Female |   5500 |            1 |
|  2 | Payroll        | Delhi    | Ron            |  4 | Sam     | Male   |   4500 |            2 |
|  2 | Payroll        | Delhi    | Ron            |  5 | Todd    | Male   |   2800 |            2 |
|  3 | HR             | New York | Christie       |  2 | Pam     | Female |   3000 |            3 |
|  3 | HR             | New York | Christie       |  7 | Sara    | Female |   4800 |            3 |
+----+----------------+----------+----------------+----+---------+--------+--------+--------------+
```

```
SELECT 
D.departmentName AS dept_name,
MAX(E.salary) AS highest_salary,
COUNT(*) AS total_employees
FROM
departments_tbl D
INNER JOIN
employees_tbl E
ON 
D.id = E.departmentId
GROUP BY D.id;
```

```
+-----------+----------------+-----------------+
| dept_name | highest_salary | total_employees |
+-----------+----------------+-----------------+
| IT        |           7000 |               4 |
| Payroll   |           4500 |               2 |
| HR        |           4800 |               2 |
+-----------+----------------+-----------------+
```

# Organizational Hierarchy

```
SET @id = 10;
WITH RECURSIVE employees_cte AS (
    -- Anchor: start from given employee
    SELECT employeeId, employeeName, managerId
    FROM employees_tbl
    WHERE employeeId = @id

    UNION ALL

    -- Recursive: move up to manager
    SELECT e.employeeId, e.employeeName, e.managerId
    FROM employees_tbl e
    JOIN employees_cte c
    ON e.employeeId = c.managerId
)

SELECT 
c.employeeName AS employee,
m.employeeName AS manager
FROM employees_cte c
LEFT JOIN employees_tbl m
ON c.managerId = m.employeeId;
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Sam      | Lara    |
| Lara     | Ben     |
| Ben      | NULL    |
+----------+---------+
```


# Sequence Generation

```
USE joins_db;
CREATE TABLE numbers (n INT);

INSERT INTO numbers (n)
VALUES (1),(2),(3),(4);

SELECT * FROM numbers;
```

```
+------+
| n    |
+------+
|    1 |
|    2 |
|    3 |
|    4 |
+------+
```

```
SELECT n1.n, n2.n
FROM 
numbers n1
JOIN 
numbers n2
ON n1.n = n2.n;
```

```
+------+------+
| n    | n    |
+------+------+
|    1 |    1 |
|    2 |    2 |
|    3 |    3 |
|    4 |    4 |
+------+------+
```

```
SELECT n1.n AS sequence, n2.n AS iterator
FROM 
numbers n1
JOIN 
numbers n2
ON n1.n >= n2.n
ORDER BY n1.n;
```


```
+----------+----------+
| sequence | iterator |
+----------+----------+
|        1 |        1 |
|        2 |        1 |
|        2 |        2 |
|        3 |        1 |
|        3 |        2 |
|        3 |        3 |
|        4 |        1 |
|        4 |        2 |
|        4 |        3 |
|        4 |        4 |
+----------+----------+
```


```
SELECT n1.n AS sequence
FROM 
numbers n1
JOIN 
numbers n2
ON n1.n >= n2.n
ORDER BY n1.n;
```

```
+----------+
| sequence |
+----------+
|        1 |
|        2 |
|        2 |
|        3 |
|        3 |
|        3 |
|        4 |
|        4 |
|        4 |
|        4 |
+----------+
```


```
INSERT INTO numbers (n)
VALUES (5),(6),(7),(8), (9);
```

```
DELIMITER //
CREATE PROCEDURE generate_sequence(IN max_n INT)
BEGIN
    SELECT n1.n AS num
    FROM numbers n1
    JOIN numbers n2
        ON n2.n <= n1.n
    WHERE n1.n <= max_n
    ORDER BY n1.n;
END //

DELIMITER ;
```

```
CALL generate_sequence(3);
```

```
+------+
| num  |
+------+
|    1 |
|    2 |
|    2 |
|    3 |
|    3 |
|    3 |
+------+
```
