# UNION vs. UNION ALL vs. JOIN

`UNION`, `UNION ALL`, and `JOIN` are all used to combine data in SQL, but they do so in fundamentally different ways: `JOIN` combines data horizontally into new columns, while `UNION` and `UNION ALL` combine data vertically into new rows.


`UNION` and `UNION ALL` are set operators used to stack the results of two or more `SELECT` statements on top of each other.
- Structure: Adds data vertically, keeping the number of columns the same while increasing the number of rows.
- Requirements: The `SELECT` statements must have the same number of columns, in the same order, and with compatible data types. No common column relationship is required between the underlying tables.

The key difference between `UNION` and `UNION ALL` is how duplicates are handled: 
  - `UNION`: Removes duplicate rows from the final result set, ensuring all returned records are unique. This duplicate-checking process involves an extra sorting step, which can make it slower than `UNION ALL`, especially with large datasets.
  
  - `UNION ALL`: Includes all rows, including duplicates, without the overhead of checking for and removing them. This generally makes it faster and more efficient when duplicates are acceptable or not expected.

## Create a Database

```
CREATE DATABASE IF NOT EXISTS unions_db;
USE unions_db
```

```
CREATE TABLE ipl_players_tbl (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    age INT
);
```

```
INSERT INTO ipl_players_tbl (id, name, age) VALUES
(18, 'Virat', 37),
(16, 'tim', 30);
```

```
CREATE TABLE bbl_players_tbl (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    age INT
);
```

```
INSERT INTO bbl_players_tbl (id, name, age) VALUES
(1, 'tim', 30),
(2, 'babar', 31);
```

```
SELECT * FROM ipl_players_tbl;
```

```
+----+-------+------+
| id | name  | age  |
+----+-------+------+
| 16 | tim   |   30 |
| 18 | Virat |   37 |
+----+-------+------+
```

```
SELECT * FROM bbl_players_tbl;
```

```
+----+-------+------+
| id | name  | age  |
+----+-------+------+
|  1 | tim   |   30 |
|  2 | babar |   31 |
+----+-------+------+
```

## UNION ALL
```
SELECT * FROM ipl_players_tbl
UNION ALL
SELECT * FROM bbl_players_tbl;
```

```
+----+-------+------+
| id | name  | age  |
+----+-------+------+
| 16 | tim   |   30 |
| 18 | Virat |   37 |
|  1 | tim   |   30 |
|  2 | babar |   31 |
+----+-------+------+
```

## UNION

```
SELECT * FROM ipl_players_tbl
UNION 
SELECT * FROM bbl_players_tbl;
```

```
| id | name  | age  |
+----+-------+------+
| 16 | tim   |   30 |
| 18 | Virat |   37 |
|  1 | tim   |   30 |
|  2 | babar |   31 |
+----+-------+------+
```


```
UPDATE bbl_players_tbl SET id = 16 WHERE name = 'tim';
```

```
SELECT * FROM ipl_players_tbl
UNION ALL
SELECT * FROM bbl_players_tbl;
```

```
+----+-------+------+
| id | name  | age  |
+----+-------+------+
| 16 | tim   |   30 |
| 18 | Virat |   37 |
|  2 | babar |   31 |
| 16 | tim   |   30 |
+----+-------+------+
```

```
SELECT * FROM ipl_players_tbl
UNION
SELECT * FROM bbl_players_tbl;
```

```
+----+-------+------+
| id | name  | age  |
+----+-------+------+
| 16 | tim   |   30 |
| 18 | Virat |   37 |
|  2 | babar |   31 |
+----+-------+------+
```

## ORDER BY on UNIONs

```
SELECT * FROM ipl_players_tbl
UNION ALL
SELECT * FROM bbl_players_tbl
ORDER BY name;
```

```
+----+-------+------+
| id | name  | age  |
+----+-------+------+
|  2 | babar |   31 |
| 16 | tim   |   30 |
| 16 | tim   |   30 |
| 18 | Virat |   37 |
+----+-------+------+
```

```
SELECT * FROM ipl_players_tbl 
ORDER BY name
UNION ALL
SELECT * FROM bbl_players_tbl;
```

```
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near 'UNION ALL
SELECT * FROM bbl_players_tbl' at line 3
```


For `UNION ALL` and `UNION` to work, the number of the columns in the `SELECT` statements should be the same.

```
SELECT * FROM ipl_players_tbl
UNION
SELECT name, age FROM bbl_players_tbl;
```

```
ERROR 1222 (21000): The used SELECT statements have a different number of columns
```


`UNION` does NOT require same column names or exact datatypes. It only requires:
- Same number of columns
- Compatible data types (implicitly convertible)

```
SELECT name, age FROM ipl_players_tbl
UNION
SELECT age, name FROM bbl_players_tbl;
```

```
+-------+-------+
| name  | age   |
+-------+-------+
| tim   | 30    |
| Virat | 37    |
| 31    | babar |
| 30    | tim   |
+-------+-------+
```

MySQL tries to make both columns compatible. So, it did implicit conversion.

| Final Column | Final Data Type |
| :----------- | :-------------- |
| Column 1     | VARCHAR         |
| Column 2     | VARCHAR         |

Because:
- INT → can be converted to VARCHAR 
- VARCHAR → cannot safely convert to INT 

So MySQL chooses VARCHAR as common type.

```
EXPLAIN QUERY PLAN
SELECT * FROM ipl_players_tbl
UNION
SELECT * FROM bbl_players_tbl;
```

## UNION ALL vs. UNION Performance Comparison
```
SET profiling = 1;

SELECT * FROM ipl_players_tbl
UNION
SELECT * FROM bbl_players_tbl;

SELECT * FROM ipl_players_tbl
UNION ALL
SELECT * FROM bbl_players_tbl;

SHOW PROFILES;
```