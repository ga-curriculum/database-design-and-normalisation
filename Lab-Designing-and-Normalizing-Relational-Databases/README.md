# Lab: Designing and Normalizing Relational Databases

**Module:** 2 — Database Design and Normalization
**Estimated Time:** 60 minutes
**Tools Required:** PostgreSQL (local installation or cloud instance such as Supabase / ElephantSQL)

---

## Overview

In this lab, you will design a relational database for a bookshop from scratch. Starting from a flat, unnormalized spreadsheet of sales data, you will apply normalization principles to produce a clean 3NF schema, implement it in PostgreSQL with appropriate integrity constraints, and document the final structure using a Mermaid ER diagram. This mirrors the end-to-end process a data engineer follows when onboarding a new data source into a production system.

---

## Learning Objectives

By completing this lab, you'll be able to:

- Identify normalization violations in an unnormalized dataset and decompose them into 3NF tables.
- Create tables in PostgreSQL with primary keys, foreign keys, and integrity constraints.
- Document a relational schema as an entity-relationship diagram.

---

## Setup

1. Connect to your PostgreSQL instance using `psql`, pgAdmin, or a SQL client of your choice.
2. Create a new database for this lab:

```sql
CREATE DATABASE bookshop_db;
\c bookshop_db
```

3. Confirm the connection by running:

```sql
SELECT current_database();
-- Expected: bookshop_db
```

---

## Part 1: Analyzing the Unnormalized Data

The bookshop currently records every sale in a single spreadsheet. A sample extract has been loaded below so you can inspect its structure.

```sql
-- Create the raw sales table
CREATE TABLE sales_raw (
    sale_id         SERIAL,
    sale_date       DATE,
    customer_name   VARCHAR(100),
    customer_email  VARCHAR(100),
    customer_city   VARCHAR(50),
    book_isbn       VARCHAR(20),
    book_title      VARCHAR(200),
    author_name     VARCHAR(100),
    author_nationality VARCHAR(50),
    genre           VARCHAR(50),
    quantity        INTEGER,
    unit_price      NUMERIC(8, 2),
    staff_name      VARCHAR(100),
    staff_role      VARCHAR(50)
);

-- Insert sample data
INSERT INTO sales_raw VALUES
(DEFAULT, '2025-01-15', 'Clara Mensah',   'clara@email.com',   'London',    '978-0-7432-7356-5', 'Sapiens',              'Yuval Noah Harari', 'Israeli',  'Non-Fiction', 2, 12.99, 'James Webb',  'Sales Assistant'),
(DEFAULT, '2025-01-15', 'Tom Hargreaves', 'tom@email.com',     'Manchester', '978-0-14-028329-7', 'Thinking, Fast Slow', 'Daniel Kahneman',   'American', 'Non-Fiction', 1, 10.99, 'James Webb',  'Sales Assistant'),
(DEFAULT, '2025-01-16', 'Clara Mensah',   'clara@email.com',   'London',    '978-0-7432-7356-5', 'Sapiens',              'Yuval Noah Harari', 'Israeli',  'Non-Fiction', 1, 12.99, 'Priya Nair',  'Senior Associate'),
(DEFAULT, '2025-01-17', 'Ben Okafor',     'ben@email.com',     'Bristol',   '978-1-78633-127-7', 'Educated',             'Tara Westover',     'American', 'Memoir',      3, 9.99,  'Priya Nair',  'Senior Associate'),
(DEFAULT, '2025-01-17', 'Tom Hargreaves', 'tom@email.com',     'Manchester','978-0-14-028329-7', 'Thinking, Fast Slow', 'Daniel Kahneman',   'American', 'Non-Fiction', 2, 10.99, 'James Webb',  'Sales Assistant');
```

**Questions to answer in `outputs/my_answers.md`:**

1. List every instance of data redundancy you can identify in `sales_raw`.
2. For each redundancy, describe what anomaly it could cause (update, insertion, or deletion anomaly).
3. Identify any transitive dependencies. Which non-key columns depend on other non-key columns rather than on `sale_id`?

---

## Part 2: Designing the Normalized Schema

Based on your analysis, design a 3NF schema for the bookshop database. Use the guidance below.

### Step 2.1 — Identify your entities

The following entities should emerge naturally from the data. Confirm each one and define its primary key:

- `customers` — people who make purchases
- `books` — items sold (keyed by ISBN)
- `authors` — who wrote each book
- `genres` — categories of book
- `staff` — employees who process sales
- `sales` — individual sale transactions (the junction between customers, books, and staff)

> Note: A book may have one author in this dataset, but design the schema to support multiple authors per book in the future. What does this require?

### Step 2.2 — Create the tables

Implement your schema in PostgreSQL. Apply all relevant constraints. A suggested order:

```sql
-- 1. Genres (no dependencies)
CREATE TABLE genres (
    genre_id    SERIAL      PRIMARY KEY,
    genre_name  VARCHAR(50) NOT NULL UNIQUE
);

-- 2. Authors (no dependencies)
CREATE TABLE authors (
    author_id          SERIAL       PRIMARY KEY,
    author_name        VARCHAR(100) NOT NULL,
    author_nationality VARCHAR(50)
);

-- 3. Books (depends on genre; author handled separately)
CREATE TABLE books (
    isbn        VARCHAR(20)    PRIMARY KEY,
    title       VARCHAR(200)   NOT NULL,
    genre_id    INTEGER        NOT NULL REFERENCES genres(genre_id),
    unit_price  NUMERIC(8, 2)  NOT NULL CHECK (unit_price > 0)
);

-- 4. Book-Author junction (supports multiple authors per book)
CREATE TABLE book_authors (
    isbn       VARCHAR(20) NOT NULL REFERENCES books(isbn),
    author_id  INTEGER     NOT NULL REFERENCES authors(author_id),
    PRIMARY KEY (isbn, author_id)
);

-- 5. Customers
CREATE TABLE customers (
    customer_id  SERIAL       PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    city         VARCHAR(50)
);

-- 6. Staff
CREATE TABLE staff (
    staff_id    SERIAL       PRIMARY KEY,
    staff_name  VARCHAR(100) NOT NULL,
    staff_role  VARCHAR(50)  NOT NULL
);

-- 7. Sales
CREATE TABLE sales (
    sale_id      SERIAL         PRIMARY KEY,
    sale_date    DATE           NOT NULL DEFAULT CURRENT_DATE,
    customer_id  INTEGER        NOT NULL REFERENCES customers(customer_id),
    isbn         VARCHAR(20)    NOT NULL REFERENCES books(isbn),
    staff_id     INTEGER        NOT NULL REFERENCES staff(staff_id),
    quantity     INTEGER        NOT NULL CHECK (quantity >= 1),
    unit_price   NUMERIC(8, 2)  NOT NULL CHECK (unit_price > 0)
);
```

### Step 2.3 — Migrate data from the raw table

Populate your normalized tables from `sales_raw`. Work in order of dependencies (parents before children):

```sql
-- Populate genres
INSERT INTO genres (genre_name)
SELECT DISTINCT genre FROM sales_raw;

-- Populate authors
INSERT INTO authors (author_name, author_nationality)
SELECT DISTINCT author_name, author_nationality FROM sales_raw;

-- Populate books
INSERT INTO books (isbn, title, genre_id, unit_price)
SELECT DISTINCT
    sr.book_isbn,
    sr.book_title,
    g.genre_id,
    sr.unit_price
FROM sales_raw sr
JOIN genres g ON g.genre_name = sr.genre;

-- Populate book_authors junction
INSERT INTO book_authors (isbn, author_id)
SELECT DISTINCT
    sr.book_isbn,
    a.author_id
FROM sales_raw sr
JOIN authors a ON a.author_name = sr.author_name;

-- Populate customers
INSERT INTO customers (name, email, city)
SELECT DISTINCT customer_name, customer_email, customer_city
FROM sales_raw;

-- Populate staff
INSERT INTO staff (staff_name, staff_role)
SELECT DISTINCT staff_name, staff_role FROM sales_raw;

-- Populate sales
INSERT INTO sales (sale_date, customer_id, isbn, staff_id, quantity, unit_price)
SELECT
    sr.sale_date,
    c.customer_id,
    sr.book_isbn,
    st.staff_id,
    sr.quantity,
    sr.unit_price
FROM sales_raw sr
JOIN customers c  ON c.email      = sr.customer_email
JOIN staff     st ON st.staff_name = sr.staff_name;
```

**Questions to answer in `outputs/my_answers.md`:**

4. After migrating, run `SELECT COUNT(*) FROM sales;`. Does the count match the number of rows in `sales_raw`? If not, why might there be a discrepancy?
5. Write a query that retrieves the full sale details (customer name, book title, author, genre, quantity, price, staff name) from your normalized schema using joins. Paste the query and the first five rows of output.

---

## Part 3: Documentation and Reflection

### Step 3.1 — Draw the ER Diagram

Document your final schema as a Mermaid `erDiagram`. Include all entities, key attributes, and relationships with correct cardinality notation. Paste the complete diagram into `outputs/my_answers.md`.

### Step 3.2 — Verify your constraints

Test each constraint type in your schema by running statements that should be rejected. For each test, record the error message PostgreSQL returns:

```sql
-- Test 1: UNIQUE violation on customers.email
INSERT INTO customers (name, email) VALUES ('Duplicate', 'clara@email.com');

-- Test 2: CHECK violation on sales.quantity
INSERT INTO sales (sale_date, customer_id, isbn, staff_id, quantity, unit_price)
VALUES (CURRENT_DATE, 1, '978-0-7432-7356-5', 1, 0, 12.99);

-- Test 3: FOREIGN KEY violation — reference a non-existent customer
INSERT INTO sales (sale_date, customer_id, isbn, staff_id, quantity, unit_price)
VALUES (CURRENT_DATE, 9999, '978-0-7432-7356-5', 1, 1, 12.99);

-- Test 4: NOT NULL violation on books.title
INSERT INTO books (isbn, title, genre_id, unit_price) VALUES ('999', NULL, 1, 9.99);
```

**Questions to answer in `outputs/my_answers.md`:**

6. For each test query above, paste the error message you received. Does the message clearly identify which constraint was violated?
7. Were there any constraints you intended to add but couldn't because of how the data was structured? Describe the trade-off.

---

## Deliverables

Save your answers in `outputs/my_answers.md`:

- [ ] Answers to Questions 1–3 (redundancy and anomaly analysis of `sales_raw`)
- [ ] Answer to Question 4 (row count after migration)
- [ ] Answer to Question 5 (join query and sample output)
- [ ] Mermaid ER diagram of the final schema (Step 3.1)
- [ ] Answers to Questions 6–7 (constraint test results)

---

## Stretch Goal (Optional)

The bookshop wants to support **discount codes**. A discount code:
- Has a unique alphanumeric code (e.g., `SUMMER20`)
- Applies a percentage discount (e.g., 20%)
- Has an optional expiry date
- Can be used on multiple sales, but each sale can use at most one discount code

Design and implement this extension to your schema:
1. Create a `discount_codes` table with appropriate constraints.
2. Modify the `sales` table to optionally reference a discount code.
3. Add a `CHECK` constraint ensuring the discount percentage is between 0 and 100.
4. Insert two discount codes and update one existing sale to reference one of them.
