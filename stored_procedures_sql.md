# Stored Procedures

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