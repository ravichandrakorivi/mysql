# Recursive CTE

```
-- 1. Create Database
CREATE DATABASE recursive_cte_db;

-- 2. Use Database
USE recursive_cte_db;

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

## Employee-Manager Relation Using Self Join

```
SELECT * FROM
employeesTbl E
LEFT JOIN
employeesTbl M
ON
E.manager_id = M.employee_id;
```

```
+-------------+-------+------------+-------------+------+------------+
| employee_id | name  | manager_id | employee_id | name | manager_id |
+-------------+-------+------------+-------------+------+------------+
|           1 | Tom   |          2 |           2 | Josh |       NULL |
|           2 | Josh  |       NULL |        NULL | NULL |       NULL |
|           3 | Mike  |          2 |           2 | Josh |       NULL |
|           4 | John  |          3 |           3 | Mike |          2 |
|           5 | Pam   |          1 |           1 | Tom  |          2 |
|           6 | Mary  |          3 |           3 | Mike |          2 |
|           7 | James |          1 |           1 | Tom  |          2 |
|           8 | Sam   |          5 |           5 | Pam  |          1 |
|           9 | Simon |          1 |           1 | Tom  |          2 |
+-------------+-------+------------+-------------+------+------------+
```

```
SELECT 
E.name AS employee,
M.name AS manager
FROM
employeesTbl E
LEFT JOIN
employeesTbl M
ON
E.manager_id = M.employee_id;
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Tom      | Josh    |
| Josh     | NULL    |
| Mike     | Josh    |
| John     | Mike    |
| Pam      | Tom     |
| Mary     | Mike    |
| James    | Tom     |
| Sam      | Pam     |
| Simon    | Tom     |
+----------+---------+
```

## Recursive CTE + Self Join : Approach - I

### Anchor

```
SELECT *, 1 AS level FROM 
employeesTbl E
LEFT JOIN
employeesTbl M
ON
E.manager_id = M.employee_id
WHERE E.manager_id IS NULL;
```

```
+-------------+------+------------+-------------+------+------------+-------+
| employee_id | name | manager_id | employee_id | name | manager_id | level |
+-------------+------+------------+-------------+------+------------+-------+
|           2 | Josh |       NULL |        NULL | NULL |       NULL |     1 |
+-------------+------+------------+-------------+------+------------+-------+
```

```
SELECT E.employee_id, E.name AS employee, M.name AS manager, 1 AS level FROM 
employeesTbl E
LEFT JOIN
employeesTbl M
ON
E.manager_id = M.employee_id
WHERE E.manager_id IS NULL;
```

```
+-------------+----------+---------+-------+
| employee_id | employee | manager | level |
+-------------+----------+---------+-------+
|           2 | Josh     | NULL    |     1 |
+-------------+----------+---------+-------+
```

```
WITH RECURSIVE employee_level_rec_cte AS (
    -- Anchor
    SELECT E.employee_id, E.name AS employee, M.name AS manager, 1 AS level FROM 
    employeesTbl E
    LEFT JOIN
    employeesTbl M
    ON E.manager_id = M.employee_id
    WHERE E.manager_id IS NULL
    
    UNION ALL

    -- Recursive
    SELECT E.employee_id, E.name, R.employee, R.level+1 AS level FROM
    employeesTbl E
    JOIN 
    employee_level_rec_cte R
    ON E.manager_id = R.employee_id
) SELECT * FROM employee_level_rec_cte;
```

```
+-------------+----------+---------+-------+
| employee_id | employee | manager | level |
+-------------+----------+---------+-------+
|           2 | Josh     | NULL    |     1 |
|           1 | Tom      | Josh    |     2 |
|           3 | Mike     | Josh    |     2 |
|           4 | John     | Mike    |     3 |
|           5 | Pam      | Tom     |     3 |
|           6 | Mary     | Mike    |     3 |
|           7 | James    | Tom     |     3 |
|           9 | Simon    | Tom     |     3 |
|           8 | Sam      | Pam     |     4 |
+-------------+----------+---------+-------+
```

```
WITH RECURSIVE employee_level_rec_cte (employee_id, employee, manager, level)
AS (
    -- Anchor
    SELECT E.employee_id, E.name AS employee, M.name AS manager, 1 AS level FROM 
    employeesTbl E
    LEFT JOIN
    employeesTbl M
    ON E.manager_id = M.employee_id
    WHERE E.manager_id IS NULL
    
    UNION ALL

    -- Recursive
    SELECT E.employee_id, E.name, R.employee, R.level+1 AS level FROM
    employeesTbl E
    JOIN 
    employee_level_rec_cte R
    ON E.manager_id = R.employee_id
) SELECT employee, IFNULL(manager, 'Head') AS manager, level FROM employee_level_rec_cte;
```

```
+----------+---------+-------+
| employee | manager | level |
+----------+---------+-------+
| Josh     | Head    |     1 |
| Tom      | Josh    |     2 |
| Mike     | Josh    |     2 |
| John     | Mike    |     3 |
| Pam      | Tom     |     3 |
| Mary     | Mike    |     3 |
| James    | Tom     |     3 |
| Simon    | Tom     |     3 |
| Sam      | Pam     |     4 |
+----------+---------+-------+
```

**✅ Why Approach-I is the best**

- ✔ No extra joins after recursion  
- ✔ Manager name is already available  
- ✔ Simple final SELECT  
- ✔ More efficient (less work for DB)


## Recursive CTE + Self Join : Approach - II

```
SELECT employee_id, name AS employee, manager_id, 1 AS level 
FROM employeesTbl WHERE manager_id IS NULL;  
```

```
+-------------+----------+------------+-------+
| employee_id | employee | manager_id | level |
+-------------+----------+------------+-------+
|           2 | Josh     |       NULL |     1 |
+-------------+----------+------------+-------+
```

```
WITH RECURSIVE employee_level_rec_cte (employee_id, employee, manager_id, level) 
AS (
    -- Anchor
    SELECT employee_id AS id, name AS employee, manager_id, 1 AS level 
    FROM employeesTbl WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive
    SELECT E.employee_id, E.name, R.employee_id, R.level+1 FROM
    employeesTbl E
    JOIN 
    employee_level_rec_cte R
    ON E.manager_id = R.employee_id
) SELECT * FROM employee_level_rec_cte;
```

```
+-------------+----------+------------+-------+
| employee_id | employee | manager_id | level |
+-------------+----------+------------+-------+
|           2 | Josh     |       NULL |     1 |
|           1 | Tom      |          2 |     2 |
|           3 | Mike     |          2 |     2 |
|           4 | John     |          3 |     3 |
|           5 | Pam      |          1 |     3 |
|           6 | Mary     |          3 |     3 |
|           7 | James    |          1 |     3 |
|           9 | Simon    |          1 |     3 |
|           8 | Sam      |          5 |     4 |
+-------------+----------+------------+-------+
```

```
WITH RECURSIVE employee_level_rec_cte (employee_id, employee, manager_id, level) 
AS (
    -- Anchor
    SELECT employee_id AS id, name AS employee, manager_id, 1 AS level 
    FROM employeesTbl WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive
    SELECT E.employee_id, E.name, R.employee_id, R.level+1 FROM
    employeesTbl E
    JOIN 
    employee_level_rec_cte R
    ON E.manager_id = R.employee_id
)
SELECT C.employee, IFNULL(E.name, 'Head') AS manager, C.level FROM
employee_level_rec_cte C
LEFT JOIN
employeesTbl E
ON C.manager_id = E.employee_id;
```

```
+----------+---------+-------+
| employee | manager | level |
+----------+---------+-------+
| Josh     | Head    |     1 |
| Tom      | Josh    |     2 |
| Mike     | Josh    |     2 |
| John     | Mike    |     3 |
| Pam      | Tom     |     3 |
| Mary     | Mike    |     3 |
| James    | Tom     |     3 |
| Simon    | Tom     |     3 |
| Sam      | Pam     |     4 |
+----------+---------+-------+
```

**✅ Pros**
- Clean separation:
  - CTE → structure
  - Final SELECT → presentation
  
**❌ Cons**
- Extra join with base table
- Slightly more overhead

Useful only when you need more manager details later (salary, dept, etc.).


### Recursive CTE + Self Join : Approach - III

```
WITH RECURSIVE employee_level_rec_cte (employee_id, employee, manager_id, level) 
AS (
    -- Anchor
    SELECT employee_id AS id, name AS employee, manager_id, 1 AS level 
    FROM employeesTbl WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive
    SELECT E.employee_id, E.name, R.employee_id, R.level+1 FROM
    employeesTbl E
    JOIN 
    employee_level_rec_cte R
    ON E.manager_id = R.employee_id
)
SELECT E.employee, IFNULL(M.employee, 'Head') AS manager, E.level FROM
employee_level_rec_cte E
LEFT JOIN
employee_level_rec_cte M
ON E.manager_id = M.employee_id;

```

```
+----------+---------+-------+
| employee | manager | level |
+----------+---------+-------+
| Josh     | Head    |     1 |
| Tom      | Josh    |     2 |
| Mike     | Josh    |     2 |
| John     | Mike    |     3 |
| Pam      | Tom     |     3 |
| Mary     | Mike    |     3 |
| James    | Tom     |     3 |
| Simon    | Tom     |     3 |
| Sam      | Pam     |     4 |
+----------+---------+-------+
```

**❌ Why it's weaker**
- Joining CTE again = unnecessary work
- Can be confusing to read
- Less efficient than joining base table


## 🧠 Comparison of Approaches

| Query | Approach | Verdict |
|------|--------|--------|
| ✅ 1st | Carry manager name inside recursion | ⭐ Best (cleanest & efficient) |
| ⚠️ 2nd | Store manager_id → join base table | 👍 Good |
| ⚠️ 3rd | Store manager_id → self join CTE | 🤏 Works but unnecessary |



## Organizational Hierarchy Using Recursive CTE

**Anchor**

```
SET @N = 5;
SELECT E.name AS employee, M.name AS manager, M.manager_id FROM 
employeesTbl E
LEFT JOIN 
employeesTbl M
ON E.manager_id = M.employee_id
WHERE E.employee_id = @N;
```

```
+----------+---------+------------+
| employee | manager | manager_id |
+----------+---------+------------+
| Pam      | Tom     |          2 |
+----------+---------+------------+
```

```
SET @N = 5;

WITH RECURSIVE org_hier_cte (employee, manager, manager_id)
AS (
    -- Anchor
    SELECT E.name AS employee, M.name AS manager, M.manager_id FROM 
    employeesTbl E
    LEFT JOIN 
    employeesTbl M
    ON E.manager_id = M.employee_id
    WHERE E.employee_id = @N

    UNION ALL

    -- Recursive
    SELECT R.manager, E.name, E.manager_id FROM
    org_hier_cte R
    JOIN 
    employeesTbl E
    ON R.manager_id = E.employee_id
) SELECT * FROM org_hier_cte;
```

```
+----------+---------+------------+
| employee | manager | manager_id |
+----------+---------+------------+
| Pam      | Tom     |          2 |
| Tom      | Josh    |       NULL |
+----------+---------+------------+
```


```
WITH RECURSIVE org_hier_cte (employee, manager, manager_id)
AS (
    -- Anchor
    SELECT E.name AS employee, M.name AS manager, M.manager_id FROM 
    employeesTbl E
    LEFT JOIN 
    employeesTbl M
    ON E.manager_id = M.employee_id
    WHERE E.employee_id = @N

    UNION ALL

    -- Recursive
    SELECT R.manager, E.name, E.manager_id FROM
    org_hier_cte R
    JOIN 
    employeesTbl E
    ON R.manager_id = E.employee_id
) SELECT employee, IFNULL(manager, 'NO BOSS') AS manager FROM org_hier_cte;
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
SET @N = 8;

WITH RECURSIVE org_hier_cte (employee, manager, manager_id)
AS (
    -- Anchor
    SELECT E.name AS employee, M.name AS manager, M.manager_id FROM 
    employeesTbl E
    LEFT JOIN 
    employeesTbl M
    ON E.manager_id = M.employee_id
    WHERE E.employee_id = @N

    UNION ALL

    -- Recursive
    SELECT R.manager, E.name, E.manager_id FROM
    org_hier_cte R
    JOIN 
    employeesTbl E
    ON R.manager_id = E.employee_id
) SELECT employee, IFNULL(manager, 'NO BOSS') AS manager FROM org_hier_cte;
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


```
SET @N = 2;

WITH RECURSIVE org_hier_cte (employee, manager, manager_id)
AS (
    -- Anchor
    SELECT E.name AS employee, M.name AS manager, M.manager_id FROM 
    employeesTbl E
    LEFT JOIN 
    employeesTbl M
    ON E.manager_id = M.employee_id
    WHERE E.employee_id = @N

    UNION ALL

    -- Recursive
    SELECT R.manager, E.name, E.manager_id FROM
    org_hier_cte R
    JOIN 
    employeesTbl E
    ON R.manager_id = E.employee_id
) SELECT employee, IFNULL(manager, 'NO BOSS') AS manager FROM org_hier_cte;
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Josh     | NO BOSS |
+----------+---------+
```


## Stored Procedure


```
delimiter //
CREATE PROCEDURE get_organization_hierarchy(IN N INT)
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