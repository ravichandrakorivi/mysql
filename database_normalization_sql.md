# Database Normalization (Step-by-Step)

---

## 📌 What is Normalization?

Database normalization is the process of organizing data to:

- Minimize **data redundancy (duplication)**
- Improve **data consistency**
- Ensure efficient **data management**

---

## ⚠️ Problems with Denormalized Data

- ❌ Data redundancy (duplicate data stored multiple times)
- ❌ Data inconsistency (updates may be missed)
- ❌ Poor performance for UPDATE/DELETE operations
- ❌ Hard to maintain and scale

---

## 🧱 Step 0: Denormalized Table

### payrollTbl

| employee_name | gender | salary | dept_name | dept_head | dept_location |
|--------------|--------|--------|-----------|-----------|---------------|
| Sam | Male | 4500 | IT | John | London |
| Pam | Female | 2300 | HR | Mike | Sydney |
| Simon | Male | 1345 | IT | John | London |
| Mary | Female | 2567 | HR | Mike | Sydney |
| Todd | Male | 6890 | IT | John | London |

---

## ✅ Step 1: First Normal Form (1NF)

### 📌 Rules:
- No repeating groups
- Each column must have **atomic values**

### 🧠 In our case:
✔ Already satisfies 1NF  
- No multi-valued columns  
- Each field contains a single value  

👉 No change required

---

## ⚠️ Remaining Problem

- Department details (`dept_head`, `dept_location`) depend on `dept_name`, not employee
- Causes redundancy

---

## ✅ Step 2: Second Normal Form (2NF)

### 📌 Rules:
- Must be in 1NF
- No **partial dependency**

### 🧠 Concept:
A column should depend on the **entire primary key**, not part of it

### ❗ Problem:
```
employee → dept_name → dept_head, dept_location
```

### 🔥 Solution: Split Tables

### 🏢 Departments Table

| dept_name | dept_head | dept_location |
|-----------|-----------|---------------|
| IT | John | London |
| HR | Mike | Sydney |

### 👨‍💼 Employees Table

| employee_name | gender | salary | dept_name |
|--------------|--------|--------|-----------|
| Sam | Male | 4500 | IT |
| Pam | Female | 2300 | HR |
| Simon | Male | 1345 | IT |
| Mary | Female | 2567 | HR |
| Todd | Male | 6890 | IT |

### ✅ Result:
- Removed partial dependency
- Separated employee and department data

---

## ⚠️ Remaining Problem

- Using `dept_name` (string) as reference:
  - ❌ Prone to typos
  - ❌ Slower joins
  - ❌ Not efficient

---

## ✅ Step 3: Third Normal Form (3NF)

### 📌 Rules:
- Must be in 2NF
- No **transitive dependency**

### 🧠 Concept:
```
A → B → C
```

Example:
```
employee → dept_name → dept_head
```

### 🔥 Solution: Introduce `dept_id`

### 🏢 Departments Table

| dept_id | dept_name | dept_head | dept_location |
|--------|-----------|-----------|---------------|
| 1 | IT | John | London |
| 2 | HR | Mike | Sydney |

### 👨‍💼 Employees Table

| employee_id | employee_name | gender | salary | dept_id |
|------------|--------------|--------|--------|---------|
| 1 | Sam | Male | 4500 | 1 |
| 2 | Pam | Female | 2300 | 2 |
| 3 | Simon | Male | 1345 | 1 |
| 4 | Mary | Female | 2567 | 2 |
| 5 | Todd | Male | 6890 | 1 |

---

## 🔗 Relationship

- `employees.dept_id` → Foreign Key  
- References → `departments.dept_id`

👉 One-to-many relationship:
```
One department → Many employees
```

---

## ✅ Benefits of Normalization

- ✔ Eliminates redundancy
- ✔ Ensures consistency
- ✔ Improves performance for updates
- ✔ Better data integrity
- ✔ Easier maintenance

---

## ⚖️ Trade-offs

| Normalization | Denormalization |
|--------------|----------------|
| Less redundancy | Faster reads (sometimes) |
| More joins required | Simpler queries |
| Better integrity | Risk of inconsistency |

---

## 📚 Normal Forms Overview

| Normal Form | Description |
|------------|------------|
| 1NF | Atomic columns |
| 2NF | No partial dependency |
| 3NF | No transitive dependency |
| 4NF–6NF | Advanced (rarely used) |

👉 Most real-world systems use **3NF**

---

## 🧠 Key Takeaway

> Store data **once**, and reference it using **keys**

---

## 🏁 Final Summary

| Step | Action |
|-----|--------|
| 1NF | Ensure atomic columns |
| 2NF | Split employee & department data |
| 3NF | Replace dept_name with dept_id |

---

