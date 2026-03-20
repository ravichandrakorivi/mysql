# MySQL Simple Notes

## 1. What is MySQL?

**MySQL** is an open-source **Relational Database Management System
(RDBMS)** that uses **SQL (Structured Query Language)** to store and
manage data.

It follows a **client-server architecture**.

    Application / Client
            ↓
         MySQL Server
            ↓
          Database

MySQL is widely used in:
- Web applications 
- Backend services 
- Data storage systems

------------------------------------------------------------------------

## 2. Key Components of MySQL

### MySQL Server

The **core database engine** that stores and manages data.

Responsibilities: 
- Stores databases 
- Executes SQL queries
- Manages users and permissions 
- Handles transactions

### MySQL Clients

Programs used to interact with the MySQL server.

Examples:

  | Tool            | Purpose                     |
  | :-------------- | :-------------------------- |
  | mysql           | Classic command-line client |
  | mysqlsh         | Advanced MySQL shell        |
  | MySQL Workbench | Graphical user interface    |

------------------------------------------------------------------------

## 3. MySQL Architecture

    Client Applications
          ↓
    MySQL Client Programs
          ↓
    MySQL Server
          ↓
    Databases
          ↓
    Tables
          ↓
    Rows (Records)

------------------------------------------------------------------------

## 4. MySQL Data Hierarchy

  | Level     | Description           |
  | :-------- | :-------------------- |
  | Database  | Collection of tables  |
  | Table     | Collection of rows    |
  | Row       | A record              |
  | Column    | Attribute of a record |

Example:

    Database: company
    Table: employees
    Row: employee record
    Column: name, id, salary

------------------------------------------------------------------------

## 5. Connecting to MySQL

    mysql -u root -p

Options:

  | Option |   Meaning           |
  | :----- | ------------------- |
  | -u     | Username            |
  | -p     | Prompt for password |

Example:

    mysql -u root -h 127.0.0.1 -P 3306 -p

------------------------------------------------------------------------

## 6. Basic MySQL Commands

### Show Databases

``` sql
SHOW DATABASES;
```

### Create Database

``` sql
CREATE DATABASE company;
```

### Use Database

``` sql
USE company;
```

### Show Tables

``` sql
SHOW TABLES;
```

### Create Table

``` sql
CREATE TABLE employees(
    id INT PRIMARY KEY,
    name VARCHAR(50),
    salary INT
);
```

### Insert Data

``` sql
INSERT INTO employees VALUES (1, 'Alice', 50000);
```

### Retrieve Data

``` sql
SELECT * FROM employees;
```

### Update Data

``` sql
UPDATE employees
SET salary = 60000
WHERE id = 1;
```

### Delete Data

``` sql
DELETE FROM employees
WHERE id = 1;
```

------------------------------------------------------------------------

## 7. Important MySQL Data Types

  | Data Type  | Description          |
  | :--------- | :------------------- |
  | INT        | Integer numbers      |
  | VARCHAR(n) | Variable-length text |
  | CHAR(n)    | Fixed-length text    |
  | DATE       | Date value           |
  | DATETIME   | Date and time        |
  | FLOAT      | Decimal numbers      |

Example:

``` sql
CREATE TABLE products(
    id INT,
    name VARCHAR(100),
    price FLOAT
);
```

------------------------------------------------------------------------

## 8. MySQL Client Tools

### mysql (Classic Client)

Used for running SQL queries.

    mysql -u root -h 127.0.0.1 -P 3306 -p

### mysqlsh (MySQL Shell)

Advanced client supporting:

-   SQL
-   Python
-   JavaScript

Switch modes:

    \sql
    \py
    \js

### MySQL Workbench

Graphical interface for:

-   Writing queries
-   Designing schemas
-   Managing users
-   Visualizing databases

------------------------------------------------------------------------

## 9. Start and Stop MySQL Server (Windows)

Start MySQL:

    net start mysql80

Stop MySQL:

    net stop mysql80

------------------------------------------------------------------------

## 10. Exit MySQL

    exit;

or

    quit;

------------------------------------------------------------------------

## 11. Summary

MySQL is a **relational database system** used to store and manage
structured data.

Key points:

-   Uses SQL for querying
-   Works on client--server architecture
-   Stores data in tables
-   Supports transactions and user management
-   Widely used in modern applications

------------------------------------------------------------------------

# Important Topics








CREATE DATABASE IF NOT EXISTS `interviews`;

USE `interviews`;

CREATE TABLE `dailySales` (
    `id` INT AUTO_INCREMENT,
    `sale_date` DATE NOT NULL,
    `amount` INT NOT NULL 
);

INSERT INTO `dailySales` (`sale_date`, `amount`)
VALUES
('2024-01-01', 100),
('2024-01-02', 150),
('2024-01-03', 75),
('2024-01-04', 200),
('2024-01-05', 50),

SELECT * FROM `dailySales`;
```
------------------------------------------------------------------------

### Running Total

```
SELECT `sale_date`, `amount`, 
SUM(`amount`) OVER (ORDER BY `sale_date`) AS `running_total` 
FROM `dailySales` ORDER BY `sale_date`;
```

### 2-Row Moving Average

```
SELECT `sale_date`, `amount`, 
AVG(`amount`) OVER (ORDER BY `sale_date` ROWS BETWEEN 1 PRECEDING AND CURRENT ROW)  AS `moving_average` 
FROM `dailySales` ORDER BY `sale_date`;
```

### 3-Row Moving Average

```
SELECT `sale_date`, `amount`, 
AVG(`amount`) OVER (ORDER BY `sale_date` ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)  AS `moving_average` 
FROM `dailySales` ORDER BY `sale_date`;
```

### Running Total & Moving Average
```
SELECT `sale_date`, `amount`, 
SUM(`amount`) OVER (ORDER BY `sale_date`) AS `running_total`,
AVG(`amount`) OVER (ORDER BY `sale_date` ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS `moving_average`
FROM `dailySales` ORDER BY `sale_date`;
```

### Company DB

```
CREATE DATABASE `company_db`;
USE `company_db`;

CREATE TABLE `departments` (
    `dept_id` TINYINT NOT NULL UNIQUE,
    `dept_name` VARCHAR(4) NOT NULL
);

CREATE TABLE `employees` (
    `id` INT AUTO_INCREMENT,
    `name` VARCHAR(16) NOT NULL,
    `did` TINYINT NOT NULL,
    `salary` INT NOT NULL,
    `mgr_id` TINYINT,
    `hire_date` DATE NOT NULL,
    PRIMARY KEY(`id`),
    FOREIGN KEY(`did`) REFERENCES `departments`(`dept_id`)
);

INSERT INTO `departments` (`dept_id`, `dept_name`)
VALUES
(10, 'eng'),
(20, 'sls'),
(30, 'mrkt');

INSERT INTO `employees` (`name`, `did`, `salary`, `mgr_id`, `hire_date`)
VALUES
('alice', 10, 90000, NULL, '2025-01-15'),
('bob', 20, 60000, 1, '2016-03-10'),
('charl', 10, 70000, 1, '2017-07-01'),
('david', 30, 80000, 2, '2018-09-20'),
('eva', 20, 75000, 2, '2019-11-11'),
('dim', 30, 60000, 2, '2020-12-12');


SELECT `did`, `dept_name`, MAX(`salary`) AS `max_salary` FROM `employees` 
JOIN
`departments` ON `departments`.`dept_id` = `employees`.`did` 
GROUP BY `did`;
```

## nth Highest Salary

```
CREATE DATABASE `nth_highest_salary_int_db`;

USE `nth_highest_salary_int_db`;

CREATE TABLE `employees` (
    `id` INT PRIMARY KEY,
    `firstName` VARCHAR(50),
    `lastName` VARCHAR(50),
    `gender` VARCHAR(10),
    `salary` INT
);

INSERT INTO `employees` (`id`, `firstName`, `lastName`, `gender`, `salary`) VALUES
(1, 'Ben', 'Hoskins', 'Male', 70000),
(2, 'Mark', 'Hastings', 'Male', 60000),
(3, 'Steve', 'Pound', 'Male', 45000),
(4, 'Ben', 'Hoskins', 'Male', 70000),
(5, 'Philip', 'Hastings', 'Male', 45000),
(6, 'Mary', 'Lambeth', 'Female', 30000),
(7, 'Valarie', 'Vikings', 'Female', 35000),
(8, 'John', 'Stanmore', 'Male', 80000);
```

```
SELECT * FROM `employees`;

+----+-----------+----------+--------+--------+
| id | firstName | lastName | gender | salary |
+----+-----------+----------+--------+--------+
|  1 | Ben       | Hoskins  | Male   |  70000 |
|  2 | Mark      | Hastings | Male   |  60000 |
|  3 | Steve     | Pound    | Male   |  45000 |
|  4 | Ben       | Hoskins  | Male   |  70000 |
|  5 | Philip    | Hastings | Male   |  45000 |
|  6 | Mary      | Lambeth  | Female |  30000 |
|  7 | Valarie   | Vikings  | Female |  35000 |
|  8 | John      | Stanmore | Male   |  80000 |
+----+-----------+----------+--------+--------+
```

```
SELECT * FROM `employees` ORDER BY `salary` DESC;

+----+-----------+----------+--------+--------+
| id | firstName | lastName | gender | salary |
+----+-----------+----------+--------+--------+
|  8 | John      | Stanmore | Male   |  80000 |
|  1 | Ben       | Hoskins  | Male   |  70000 |
|  4 | Ben       | Hoskins  | Male   |  70000 |
|  2 | Mark      | Hastings | Male   |  60000 |
|  3 | Steve     | Pound    | Male   |  45000 |
|  5 | Philip    | Hastings | Male   |  45000 |
|  7 | Valarie   | Vikings  | Female |  35000 |
|  6 | Mary      | Lambeth  | Female |  30000 |
+----+-----------+----------+--------+--------+
```


```
SELECT MAX(`salary`) FROM `employees`;

+---------------+
| MAX(`salary`) |
+---------------+
|         80000 |
+---------------+
```


```
SELECT MAX(`salary`) AS `max_salary` FROM `employees`;

+------------+
| max_salary |
+------------+
|      80000 |
+------------+
```

### 2nd Highest Salary using Sub-Query

```
SELECT MAX(`salary`) AS `2nd_highest_salary` 
FROM `employees` 
WHERE `salary` < (SELECT MAX(`salary`) FROM `employees`);

+--------------------+
| 2nd_highest_salary |
+--------------------+
|              70000 |
+--------------------+
```

```
SELECT DISTINCT `salary`
FROM `employees`
ORDER BY `salary` DESC LIMIT 2;

+--------+
| salary |
+--------+
|  80000 |
|  70000 |
+--------+
```

```
SELECT DISTINCT `salary`
FROM `employees`
ORDER BY `salary` DESC LIMIT 1 OFFSET 1;

+--------+
| salary |
+--------+
|  70000 |
+--------+
```

### 3rd Highest Salary using Sub-Query

```
SELECT DISTINCT `salary`
FROM `employees`
ORDER BY `salary` DESC LIMIT 1 OFFSET 2;

+--------+
| salary |
+--------+
|  60000 |
+--------+
```

### 4th Highest Salary using Sub-Query

```
SELECT DISTINCT `salary`
FROM `employees`
ORDER BY `salary` DESC LIMIT 1 OFFSET 3;

+--------+
| salary |
+--------+
|  45000 |
+--------+
```

```
SELECT DISTINCT `salary` FROM `employees`
ORDER BY `salary` DESC LIMIT 4;

+--------+
| salary |
+--------+
|  80000 |
|  70000 |
|  60000 |
|  45000 |
+--------+

SELECT `salary` 
FROM 
(SELECT DISTINCT `salary` FROM `employees`
ORDER BY `salary` DESC LIMIT 4)
AS `top4Salaries` 
ORDER BY `salary`;

+--------+
| salary |
+--------+
|  45000 |
|  60000 |
|  70000 |
|  80000 |
+--------+

SELECT `salary` 
FROM 
(SELECT DISTINCT `salary` FROM `employees`
ORDER BY `salary` DESC LIMIT 4)
AS `top4Salaries` 
ORDER BY `salary` LIMIT 1;

+--------+
| salary |
+--------+
|  45000 |
+--------+
```

### 4th highest salary using CTE

```
SELECT `salary`, 
DENSE_RANK() OVER (ORDER BY `salary` DESC) 
AS `dense_rank`
FROM `employees`;

+--------+------------+
| salary | dense_rank |
+--------+------------+
|  80000 |          1 |
|  70000 |          2 |
|  70000 |          2 |
|  60000 |          3 |
|  45000 |          4 |
|  45000 |          4 |
|  35000 |          5 |
|  30000 |          6 |
+--------+------------+

WITH `result_cte` AS
(
    SELECT `salary`,
    DENSE_RANK() OVER (ORDER BY `salary` DESC) 
    AS `dense_rank`
    FROM `employees`
) 
SELECT `salary` FROM `result_cte` WHERE `dense_rank` = 4;

+--------+
| salary |
+--------+
|  45000 |
|  45000 |
+--------+

WITH `result_cte` AS
(
    SELECT `salary`,
    DENSE_RANK() OVER (ORDER BY `salary` DESC) 
    AS `dense_rank`
    FROM `employees`
) 
SELECT `salary` FROM `result_cte` WHERE `dense_rank` = 4 LIMIT 1;

+--------+
| salary |
+--------+
|  45000 |
+--------+
```
-----------------------------------------------------------
## Organization Hierarchy

```
CREATE DATABASE `organization_hierarchy_int_db`;
USE `organization_hierarchy_int_db`;

# Inline Primary Key definition
CREATE TABLE IF NOT EXISTS `employees` (
    `employeeID` INT PRIMARY KEY,
    `employeeName` VARCHAR(50),
    `managerID` INT NULL,
    FOREIGN KEY (`managerID`) REFERENCES `employees`(`employeeID`)
);

# Table level Primary Key definition
CREATE TABLE IF NOT EXISTS `employees` (
    `employeeID` INT,
    `employeeName` VARCHAR(50),
    `managerID` INT NULL,
    PRIMARY KEY (`employeeID`),
    FOREIGN KEY (`managerID`) REFERENCES `employees`(`employeeID`)
);

INSERT INTO `employees` (`employeeID`, `employeeName`, `managerID`) VALUES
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

SELECT * FROM `employees`;

+------------+--------------+-----------+
| employeeID | employeeName | managerID |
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

#### Self Joins
Self Join
- Inner Self Join
- Outer Self Join (Left, Right)
- Cross Self Join

##### Wrong hierarchy
```
SELECT 
E.employeeName AS employee, 
M.employeeName AS manager
FROM 
employees E
INNER JOIN 
employees M
ON E.managerID = M.employeeID;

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

##### Correct hirarchy
```
SELECT 
E.employeeName AS employee, 
M.employeeName AS manager
FROM 
employees E
LEFT JOIN 
employees M
ON E.managerID = M.employeeID;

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
