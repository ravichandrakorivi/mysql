# Window Functions

```
CREATE DATABASE IF NOT EXISTS `window_functions_db`;

USE `window_functions_db`;

CREATE TABLE `dailySales` (
    `sale_date` DATE,
    `amount` INT 
);

INSERT INTO `dailySales` (`sale_date`, `amount`)
VALUES
('2024-01-01', 100),
('2024-01-02', 150),
('2024-01-03', 75),
('2024-01-04', 200),
('2024-01-05', 50);

SELECT * FROM `dailySales`;
```

```
+------------+--------+
| sale_date  | amount |
+------------+--------+
| 2024-01-01 |    100 |
| 2024-01-02 |    150 |
| 2024-01-03 |     75 |
| 2024-01-04 |    200 |
| 2024-01-05 |     50 |
+------------+--------+
```
------------------------------------------------------------------------

## Running Total

```
SELECT `sale_date`, `amount`, 
SUM(`amount`) OVER (ORDER BY `sale_date`) AS `running_total` 
FROM `dailySales` ORDER BY `sale_date`;
```

## 2-Row Moving Average

```
SELECT `sale_date`, `amount`, 
AVG(`amount`) OVER (ORDER BY `sale_date` ROWS BETWEEN 1 PRECEDING AND CURRENT ROW)  AS `moving_average` 
FROM `dailySales` ORDER BY `sale_date`;
```

## 3-Row Moving Average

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
