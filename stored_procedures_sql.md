# Stored Procedures

## nth Highest Salary

```
CREATE DATABASE `nth_highest_salary_db`;

USE `nth_highest_salary_db`;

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

### Using Derived Table + DISTINCT
```
DELIMITER //

CREATE PROCEDURE nth_highest_salary_der_tbl(IN N INT)
BEGIN
    SELECT salary AS nth_highest_salary FROM (
        SELECT DISTINCT salary FROM employees ORDER BY salary DESC LIMIT N
    ) alias_mandatory_on_derived_table
    ORDER BY salary ASC LIMIT 1;
END //

DELIMITER ;
```

```
CALL nth_highest_salary_der_tbl(4);
```

```
+--------------------+
| nth_highest_salary |
+--------------------+
|              45000 |
+--------------------+
```

```
CALL nth_highest_salary_der_tbl(1)
```

```
+--------------------+
| nth_highest_salary |
+--------------------+
|              80000 |
+--------------------+
```


### Using CTE + DISTINCT

DELIMITER //
CREATE PROCEDURE nth_highest_salary_cte (IN N INT)
BEGIN
    WITH top_n_salaries AS (
        SELECT DISTINCT salary FROM employees ORDER BY salary DESC LIMIT N 
    ) SELECT salary AS nth_highest_salary FROM top_n_salaries ORDER BY salary ASC LIMIT 1;
END //
DELIMITER ;


```
CALL nth_highest_salary_cte(4);
```

```
+--------------------+
| nth_highest_salary |
+--------------------+
|              45000 |
+--------------------+
```


### Using Derived Table + Window Function

```
DELIMITER //
CREATE PROCEDURE nth_highest_salary_window_fun(IN N INT)
BEGIN
    SELECT salary AS nth_highest_salary FROM (
        SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
        FROM employees
    ) t
    WHERE rnk = N LIMIT 1;
END //
DELIMITER ;
```

```
CALL nth_highest_salary_window_fun(4);
```

```
+--------------------+
| nth_highest_salary |
+--------------------+
|              45000 |
+--------------------+
```

## Organizational Hierarchy

```
-- 1. Create Database
CREATE DATABASE stored_procedures_db;

-- 2. Use Database
USE stored_procedures_db;

-- 3. Create employees table
CREATE TABLE employeesTbl (
    employee_id INT PRIMARY KEY,
    name VARCHAR(50),
    manager_id INT
);

-- 4. Insert data into employeesTbl
INSERT INTO employeesTbl (employee_id, name, manager_id) VALUES
(1, 'Tom', 2),
(2, 'Josh', NULL),
(3, 'Mike', 2),
(4, 'John', 3),
(5, 'Pam', 1),
(6, 'Mary', 3),
(7, 'James', 1),
(8, 'Sam', 5),
(9, 'Simon', 1);
```

```
SELECT * FROM employeesTbl;
```

```
+-------------+-------+------------+
| employee_id | name  | manager_id |
+-------------+-------+------------+
|           1 | Tom   |          2 |
|           2 | Josh  |       NULL |
|           3 | Mike  |          2 |
|           4 | John  |          3 |
|           5 | Pam   |          1 |
|           6 | Mary  |          3 |
|           7 | James |          1 |
|           8 | Sam   |          5 |
|           9 | Simon |          1 |
+-------------+-------+------------+
```

```
delimiter //
CREATE PROCEDURE IF NOT EXISTS get_organization_hierarchy(IN N INT)
BEGIN
    WITH RECURSIVE org_hier_cte (employee, manager, manager_id)
    AS (
        -- Anchor
        SELECT E.name AS employee, M.name AS manager, M.manager_id FROM 
        employeesTbl E
        LEFT JOIN 
        employeesTbl M
        ON E.manager_id = M.employee_id
        WHERE E.employee_id = N

        UNION ALL

        -- Recursive
        SELECT R.manager AS employee, E.name AS manager, E.manager_id FROM
        org_hier_cte R
        JOIN 
        employeesTbl E
        ON R.manager_id = E.employee_id
    ) SELECT employee, IFNULL(manager, 'NO BOSS') AS manager FROM org_hier_cte;
END // 
delimiter ;
```


```
CALL get_organization_hierarchy(5);
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Pam      | Tom     |
| Tom      | Josh    |
+----------+---------+
```



```
CALL get_organization_hierarchy(2);
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Josh     | NO BOSS |
+----------+---------+
```


```
CALL get_organization_hierarchy(8);
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Sam      | Pam     |
| Pam      | Tom     |
| Tom      | Josh    |
+----------+---------+
```
