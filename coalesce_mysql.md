# COALESCE function

```
CREATE DATABASE IF NOT EXISTS coalesce_db;
USE coalesce_db;
```

```
CREATE TABLE IF NOT EXISTS persons_tbl (
    id INT PRIMARY KEY,
    firstName VARCHAR(50) NULL,
    middleName VARCHAR(50) NULL,
    lastName VARCHAR(50) NULL
);
```

```
INSERT IGNORE INTO persons_tbl (id, firstName, middleName, lastName) VALUES
(1, 'Sam', NULL, NULL),
(2, NULL, 'Todd', 'Tanzan'),
(3, NULL, NULL, 'Sara'),
(4, 'Ben', 'Parker', NULL),
(5, 'James', 'Nick', 'Nancy'),
(6, NULL, NULL, NULL);
```

```
SELECT * FROM persons_tbl;
```

```
+----+-----------+------------+----------+
| id | firstName | middleName | lastName |
+----+-----------+------------+----------+
|  1 | Sam       | NULL       | NULL     |
|  2 | NULL      | Todd       | Tanzan   |
|  3 | NULL      | NULL       | Sara     |
|  4 | Ben       | Parker     | NULL     |
|  5 | James     | Nick       | Nancy    |
|  6 | NULL      | NULL       | NULL     |
+----+-----------+------------+----------+
```

```
SELECT id, COALESCE(firstName, middleName, lastName) AS name FROM persons_tbl; 
```

```
+----+-------+
| id | name  |
+----+-------+
|  1 | Sam   |
|  2 | Todd  |
|  3 | Sara  |
|  4 | Ben   |
|  5 | James |
|  6 | NULL  |
+----+-------+
```

```
SELECT id, COALESCE(firstName, middleName, lastName, 'No Name') AS name FROM persons_tbl; 
```

```
+----+---------+
| id | name    |
+----+---------+
|  1 | Sam     |
|  2 | Todd    |
|  3 | Sara    |
|  4 | Ben     |
|  5 | James   |
|  6 | No Name |
+----+---------+
```