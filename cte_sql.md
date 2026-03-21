# Common Table Expression (CTE)

A Common Table Expression (CTE) is a temporary, named result set that you can reference within a single SQL statement (e.g., `SELECT`, `INSERT`, `UPDATE`, or `DELETE`). It functions like a virtual table that exists only for the duration of that specific query, improving readability and organization for complex SQL logic.

## Create a Database

```
CREATE DATABASE IF NOT EXISTS cte_db;
USE cte_db;
```

```
CREATE TABLE IF NOT EXISTS employeesTbl (
  id INT PRIMARY KEY,
  name VARCHAR(30),
  gender VARCHAR(10),
  salary INT,
  department_id INT
);
```

```
CREATE TABLE IF NOT EXISTS departmentsTbl (
 dept_id INT PRIMARY KEY,
 dept_name VARCHAR(20)
);
```

```
SHOW TABLES;
```

```
+------------------+
| Tables_in_cte_db |
+------------------+
| departmentstbl   |
| employeestbl     |
+------------------+
```

```
INSERT INTO employeesTbl (id, name, gender, salary, department_id)
VALUES
(1,'John', 'Male', 45000, 3),
(2,'Mike', 'Male', 90000, 2),
(3,'Pam', 'Female', 65000, 1),
(4,'Todd', 'Male', 30000, 4),
(5,'Sara', 'Female', 65000, 1),
(6,'Ben', 'Male', 80000, 3);
```

```
INSERT INTO departmentsTbl (dept_id, dept_name)
VALUES
(1,'IT'),
(2,'Payroll'),
(3,'HR'),
(4,'Admin');
```

```
SELECT * FROM employeesTbl;
```

```
+----+------+--------+--------+---------------+
| id | name | gender | salary | department_id |
+----+------+--------+--------+---------------+
|  1 | John | Male   |  45000 |             3 |
|  2 | Mike | Male   |  90000 |             2 |
|  3 | Pam  | Female |  65000 |             1 |
|  4 | Todd | Male   |  30000 |             4 |
|  5 | Sara | Female |  65000 |             1 |
|  6 | Ben  | Male   |  80000 |             3 |
+----+------+--------+--------+---------------+
```

```
SELECT * FROM departmentsTbl;
```

```
+---------+-----------+
| dept_id | dept_name |
+---------+-----------+
|       1 | IT        |
|       2 | Payroll   |
|       3 | HR        |
|       4 | Admin     |
+---------+-----------+
```

## Using `JOIN`

```
SELECT * 
FROM
employeesTbl E
JOIN
departmentsTbl D
ON
E.department_id = D.dept_id;
```

```
+----+------+--------+--------+---------------+---------+-----------+
| id | name | gender | salary | department_id | dept_id | dept_name |
+----+------+--------+--------+---------------+---------+-----------+
|  1 | John | Male   |  45000 |             3 |       3 | HR        |
|  2 | Mike | Male   |  90000 |             2 |       2 | Payroll   |
|  3 | Pam  | Female |  65000 |             1 |       1 | IT        |
|  4 | Todd | Male   |  30000 |             4 |       4 | Admin     |
|  5 | Sara | Female |  65000 |             1 |       1 | IT        |
|  6 | Ben  | Male   |  80000 |             3 |       3 | HR        |
+----+------+--------+--------+---------------+---------+-----------+
```

```
SELECT dept_name, salary 
FROM
employeesTbl E
JOIN
departmentsTbl D
ON
E.department_id = D.dept_id;
```

```
+-----------+--------+
| dept_name | salary |
+-----------+--------+
| HR        |  45000 |
| Payroll   |  90000 |
| IT        |  65000 |
| Admin     |  30000 |
| IT        |  65000 |
| HR        |  80000 |
+-----------+--------+
```

```
SELECT dept_name, MAX(salary) AS highest_salary, COUNT(*) AS tot_employees
FROM
employeesTbl E
JOIN
departmentsTbl D
ON
E.department_id = D.dept_id
GROUP BY D.dept_name;
```

```
+-----------+----------------+---------------+
| dept_name | highest_salary | tot_employees |
+-----------+----------------+---------------+
| HR        |          80000 |             2 |
| Payroll   |          90000 |             1 |
| IT        |          65000 |             2 |
| Admin     |          30000 |             1 |
+-----------+----------------+---------------+
```

### With CTE
```
SELECT 
department_id, 
COUNT(*) AS tot_employees,
MAX(salary) AS highest_salary
FROM employeesTbl 
GROUP BY department_id;
```
```
SELECT 
department_id, 
COUNT(*) AS tot_employees,
MAX(salary) AS highest_salary
FROM employeesTbl 
GROUP BY department_id;
```

```
+---------------+---------------+----------------+
| department_id | tot_employees | highest_salary |
+---------------+---------------+----------------+
|             3 |             2 |          80000 |
|             2 |             1 |          90000 |
|             1 |             2 |          65000 |
|             4 |             1 |          30000 |
+---------------+---------------+----------------+
```

```
WITH deptId_totEmpl_highSal_cte AS (
    SELECT 
    department_id, 
    COUNT(*) AS tot_employees,
    MAX(salary) AS highest_salary
    FROM employeesTbl 
    GROUP BY department_id
) 
SELECT D.dept_name, C.highest_salary, C.tot_employees
FROM departmentsTbl D
JOIN
deptId_totEmpl_highSal_cte C
ON 
D.dept_id = C.department_id;
```

```
+-----------+----------------+---------------+
| dept_name | highest_salary | tot_employees |
+-----------+----------------+---------------+
| IT        |          65000 |             2 |
| Payroll   |          90000 |             1 |
| HR        |          80000 |             2 |
| Admin     |          30000 |             1 |
+-----------+----------------+---------------+
```


## Arguments to CTE are optional
```
WITH deptId_totEmpl_highSal_cte (dId, tot_employees, highest_salary) 
AS (
    SELECT department_id, COUNT(*), MAX(salary)
    FROM employeesTbl 
    GROUP BY department_id
) 
SELECT D.dept_name, C.highest_salary, C.tot_employees
FROM departmentsTbl D
JOIN
deptId_totEmpl_highSal_cte C
ON 
D.dept_id = C.dId;
```

```
+-----------+----------------+---------------+
| dept_name | highest_salary | tot_employees |
+-----------+----------------+---------------+
| IT        |          65000 |             2 |
| Payroll   |          90000 |             1 |
| HR        |          80000 |             2 |
| Admin     |          30000 |             1 |
+-----------+----------------+---------------+
```

## Multiple CTEs
```
WITH 
payRoll_IT (dept_name, tot_employees, highest_salary) AS (
    SELECT D.dept_name, COUNT(E.name), MAX(E.salary) 
    FROM departmentsTbl D JOIN employeesTbl E
    ON D.dept_id = E.department_id
    WHERE D.dept_name IN ('Payroll', 'IT')
    GROUP BY dept_name
),
admin_HR (dept_name, tot_employees, highest_salary) AS (
    SELECT D.dept_name, COUNT(E.name), MAX(E.salary) 
    FROM departmentsTbl D JOIN employeesTbl E
    ON D.dept_id = E.department_id
    WHERE D.dept_name IN ('Admin', 'HR')
    GROUP BY dept_name
)
SELECT * FROM payRoll_IT 
UNION
SELECT * FROM admin_HR;
```

```
+-----------+---------------+----------------+
| dept_name | tot_employees | highest_salary |
+-----------+---------------+----------------+
| Payroll   |             1 |          90000 |
| IT        |             2 |          65000 |
| HR        |             2 |          80000 |
| Admin     |             1 |          30000 |
+-----------+---------------+----------------+
```