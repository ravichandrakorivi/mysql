# GROUP BY

`GROUP BY` groups rows that have the same values in specified columns into one row per group, allowing aggregate functions such as ()`COUNT`, `SUM`, `AVG`, `MAX`, or `MIN`) to compute values for each group.

**Common Uses**:

Used to calculate metrics like:
- total revenue per user
- number of orders per day
- average salary per department

**Syntax**:
```
SELECT column1, AGG_FUNC(column2)
FROM table_name
WHERE condition
GROUP BY column1
HAVING condition
ORDER BY column1;
```

**Mental Model**:

`GROUP BY` = “Divide rows into buckets → compute one result per bucket”

**Execution Order (Logical)**:

```
FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY
```

**Aggregate Functions used with `GROUP BY`**:
- `COUNT()` → number of rows
- `SUM()` → total value
- `AVG()` → average value
- `MAX()` → maximum value
- `MIN()` → minimum value


**Non-aggregated columns rule**: 
  
Any column in `SELECT` that is not inside an aggregate function must be included in `GROUP BY`.

✅ Correct:
```
SELECT user_id, SUM(amount)
FROM orders
GROUP BY user_id;
```

❌ Incorrect:
```
SELECT user_id, order_id, SUM(amount)
FROM orders
GROUP BY user_id;
```

**`WHERE` vs `HAVING` Rule**:

| Clause | Purpose                          |
| :----- | :------------------------------- |
| `WHERE`  | Filters rows before grouping     |
| `HAVING` | Filters groups after aggregation |

Example:
```
SELECT user_id, SUM(amount)
FROM orders
WHERE status = 'completed'
GROUP BY user_id
HAVING SUM(amount) > 10000;
```


**`GROUP BY` without aggregates**:

Works like `DISTINCT`:
```
SELECT user_id
FROM orders
GROUP BY user_id;
```

**`NULL` handling**:

All `NULL` values are treated as one group.

**Grouping by multiple columns**
```
SELECT user_id, status, COUNT(*)
FROM orders
GROUP BY user_id, status;
```

**Practical Examples**:

***Total revenue per user***
```
SELECT user_id, SUM(amount) AS total_revenue
FROM orders
GROUP BY user_id;
```

***Daily revenue***
```
SELECT DATE(created_at) AS order_date, SUM(amount) AS revenue
FROM orders
GROUP BY DATE(created_at);
```

***Top users by spending***
```
SELECT user_id, SUM(amount) AS total
FROM orders
GROUP BY user_id
HAVING SUM(amount) > 10000;
```

**Common Mistakes**:
- Using `HAVING` instead of `WHERE` for row filtering
- Missing columns in `GROUP BY`
- Over-grouping (adding too many columns → no aggregation benefit)


## Create a Database

```
-- 1. Create Database
CREATE DATABASE groupby_db;

-- 2. Use Database
USE groupby_db;

-- 3. Create Table
CREATE TABLE employeesTbl (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    gender VARCHAR(10),
    salary INT,
    city VARCHAR(50)
);

-- 4. Insert Data
INSERT INTO employeesTbl (id, name, gender, salary, city) VALUES
(1, 'Tom', 'Male', 4000, 'London'),
(2, 'Pam', 'Female', 3000, 'New York'),
(3, 'John', 'Male', 3500, 'London'),
(4, 'Sam', 'Male', 4500, 'London'),
(5, 'Todd', 'Male', 2800, 'Sydney'),
(6, 'Ben', 'Male', 7000, 'New York'),
(7, 'Sara', 'Female', 4800, 'Sydney'),
(8, 'Valarie', 'Female', 5500, 'New York'),
(9, 'James', 'Male', 6500, 'London'),
(10, 'Russell', 'Male', 8800, 'London');

-- 5. Query Data
SELECT * FROM employeesTbl;
```

```
+----+---------+--------+--------+----------+
| id | name    | gender | salary | city     |
+----+---------+--------+--------+----------+
|  1 | Tom     | Male   |   4000 | London   |
|  2 | Pam     | Female |   3000 | New York |
|  3 | John    | Male   |   3500 | London   |
|  4 | Sam     | Male   |   4500 | London   |
|  5 | Todd    | Male   |   2800 | Sydney   |
|  6 | Ben     | Male   |   7000 | New York |
|  7 | Sara    | Female |   4800 | Sydney   |
|  8 | Valarie | Female |   5500 | New York |
|  9 | James   | Male   |   6500 | London   |
| 10 | Russell | Male   |   8800 | London   |
+----+---------+--------+--------+----------+
```

## Total Salary
```
SELECT SUM(salary) AS total_salary FROM employeesTbl;
```

```
+--------------+
| total_salary |
+--------------+
|        50400 |
+--------------+
```


## City Wise Total Salary

```
SELECT city, SUM(salary) AS city_wise_tot_salary FROM employeesTbl;
```

```
ERROR 1140 (42000): In aggregated query without GROUP BY, expression #1 of SELECT list contains nonaggregated column 'groupby_db.employeesTbl.city'; this is incompatible with sql_mode=only_full_group_by
```

```
SELECT city, SUM(salary) AS city_wise_tot_salary FROM employeesTbl GROUP BY city;
```

```
+----------+----------------------+
| city     | city_wise_tot_salary |
+----------+----------------------+
| London   |                27300 |
| New York |                15500 |
| Sydney   |                 7600 |
+----------+----------------------+
```

## Grouping by multiple columns

```
SELECT city, gender, SUM(salary) AS tot_sal
FROM employeesTbl GROUP BY city;
```

```
ERROR 1055 (42000): Expression #2 of SELECT list is not in GROUP BY clause and contains nonaggregated column 'groupby_db.employeesTbl.gender' which is not functionally dependent on columns in GROUP BY clause; this is incompatible with sql_mode=only_full_group_by
```

```
SELECT city, gender, SUM(salary) AS tot_sal
FROM employeesTbl GROUP BY city, gender;
```

```
+----------+--------+---------+
| city     | gender | tot_sal |
+----------+--------+---------+
| London   | Male   |   27300 |
| New York | Female |    8500 |
| Sydney   | Male   |    2800 |
| New York | Male   |    7000 |
| Sydney   | Female |    4800 |
+----------+--------+---------+
```

```
SELECT city, gender, SUM(salary) AS tot_sal
FROM employeesTbl GROUP BY city, gender
ORDER BY city;
```

```
+----------+--------+---------+
| city     | gender | tot_sal |
+----------+--------+---------+
| London   | Male   |   27300 |
| New York | Female |    8500 |
| New York | Male   |    7000 |
| Sydney   | Female |    4800 |
| Sydney   | Male   |    2800 |
+----------+--------+---------+
```

## Grouping by multiple columns (In DIFFERENT ORDER)

```
SELECT gender, city, SUM(salary) AS tot_sal
FROM employeesTbl GROUP BY gender, city
ORDER BY city;
```

```
+--------+----------+---------+
| gender | city     | tot_sal |
+--------+----------+---------+
| Male   | London   |   27300 |
| Female | New York |    8500 |
| Male   | New York |    7000 |
| Male   | Sydney   |    2800 |
| Female | Sydney   |    4800 |
+--------+----------+---------+
```

## Multiple Aggregate functions

```
SELECT city, gender, 
SUM(salary) AS tot_salary, COUNT(*) AS tot_employees
FROM employeesTbl
GROUP BY city, gender
ORDER BY city; 
```

```
+----------+--------+------------+---------------+
| city     | gender | tot_salary | tot_employees |
+----------+--------+------------+---------------+
| London   | Male   |      27300 |             5 |
| New York | Female |       8500 |             2 |
| New York | Male   |       7000 |             1 |
| Sydney   | Female |       4800 |             1 |
| Sydney   | Male   |       2800 |             1 |
+----------+--------+------------+---------------+
```

## Filter using `WHERE` in `GROUP BY`

Here, rows corresponding to males are filtered even before aggredate functions are applied.

```
SELECT city, gender, 
SUM(salary) AS tot_salary, COUNT(*) AS tot_employees
FROM employeesTbl
WHERE gender = 'male'
GROUP BY city, gender
ORDER BY city; 
```

```
+----------+--------+------------+---------------+
| city     | gender | tot_salary | tot_employees |
+----------+--------+------------+---------------+
| London   | Male   |      27300 |             5 |
| New York | Male   |       7000 |             1 |
| Sydney   | Male   |       2800 |             1 |
+----------+--------+------------+---------------+
```

## Filter using `HAVING` in `GROUP BY`

Here, aggegates are done on all the rows (for both males & females) and the filtering is done afterwards.

```
SELECT city, gender, 
SUM(salary) AS tot_salary, COUNT(*) AS tot_employees
FROM employeesTbl
GROUP BY city, gender
HAVING gender = 'male'
ORDER BY city; 
```

```
+----------+--------+------------+---------------+
| city     | gender | tot_salary | tot_employees |
+----------+--------+------------+---------------+
| London   | Male   |      27300 |             5 |
| New York | Male   |       7000 |             1 |
| Sydney   | Male   |       2800 |             1 |
+----------+--------+------------+---------------+
```

```
SELECT city, gender, 
SUM(salary) AS tot_salary, COUNT(*) AS tot_employees
FROM employeesTbl
GROUP BY city, gender
HAVING gender = 'male' AND tot_salary > 3000;
```

```
+----------+--------+------------+---------------+
| city     | gender | tot_salary | tot_employees |
+----------+--------+------------+---------------+
| London   | Male   |      27300 |             5 |
| New York | Male   |       7000 |             1 |
+----------+--------+------------+---------------+
```

## `WHERE` vs `HAVING`

| Aspect                                    | WHERE                        | HAVING                             |
| :---------------------------------------- | :--------------------------- | :--------------------------------- |
| Purpose                                   | Filters rows before grouping | Filters groups after aggregation   |
| When it runs                              | Before `GROUP BY`              | After `GROUP BY`                     |
| Used with aggregates (`SUM`, `COUNT`, etc.)   | Not allowed                  | Allowed                            |
| Applies to                                | Individual rows              | Groups (aggregated results)        |
| Performance                               | Faster (reduces data early)  | Slower (runs after grouping)       |
| `GROUP BY` required?                        | No                           | Typically yes                      |
| Common use case                           | Filter raw data              | Filter aggregated results          |
| Type of statements used in                | `SELECT`, `UPDATE`, `DELETE`       | `SELECT` (with `GROUP BY`)             |

