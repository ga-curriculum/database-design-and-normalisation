-- =============================================================
-- Lab: Designing and Normalizing Relational Databases
-- SOLUTION FILE — Instructor Reference Only
-- Module 2 — Database Design and Normalization
-- Database Management with AI Integration | General Assembly
-- =============================================================


-- ---------------------------------------------------------------
-- TASK 1 — Inspect the Raw Data
-- ---------------------------------------------------------------
SELECT * FROM sales_raw;

-- Expected output: 10 rows showing the flat, redundant structure.
-- Observe that customer_name/email/city repeat whenever the same
-- customer makes multiple purchases (Clara and Tom appear 3 and 2
-- times respectively). Book info also repeats across rows.


-- ---------------------------------------------------------------
-- TASK 2 — Count Customer Record Occurrences
-- ---------------------------------------------------------------
SELECT
    customer_email,
    customer_name,
    COUNT(*) AS appearance_count
FROM sales_raw
GROUP BY customer_email, customer_name
ORDER BY appearance_count DESC;

-- Expected output: 7 distinct emails.
-- clara.mensah@email.com appears 3 times; tom.h@email.com appears 2 times.
-- These repeated rows are where update anomalies would occur —
-- changing Clara's email requires updating 3 rows.


-- ---------------------------------------------------------------
-- TASK 3 — Measure the Update Anomaly Risk
-- ---------------------------------------------------------------
SELECT
    book_isbn,
    book_title,
    COUNT(*) AS rows_to_update
FROM sales_raw
GROUP BY book_isbn, book_title
ORDER BY rows_to_update DESC;

-- Expected output: 978-0-09-958201-1 (Sapiens) and
-- 978-0-14-028329-7 (Thinking, Fast and Slow) each appear 3 and
-- 3 times respectively — meaning changing the title or price of
-- either book would require updating 3 rows simultaneously.


-- ---------------------------------------------------------------
-- TASK 4 — Extract Distinct Lookup Values
-- ---------------------------------------------------------------

-- Genres:
SELECT DISTINCT genre
FROM sales_raw
ORDER BY genre;

-- Expected: 5 distinct values — Fiction, Memoir, Non-Fiction,
-- Psychology, Self-Help. (Note: Technology does not appear in
-- sales_raw because The Pragmatic Programmer was seeded only in
-- the normalized tables.)

-- Authors:
SELECT DISTINCT author_name
FROM sales_raw
ORDER BY author_name;

-- Expected: 9 distinct author names from the 10 raw sales rows.


-- ---------------------------------------------------------------
-- TASK 5 — Inspect the Normalized Schema
-- ---------------------------------------------------------------
SELECT 'genres'       AS table_name, COUNT(*) AS row_count FROM genres
UNION ALL
SELECT 'authors',     COUNT(*) FROM authors
UNION ALL
SELECT 'books',       COUNT(*) FROM books
UNION ALL
SELECT 'book_authors',COUNT(*) FROM book_authors
UNION ALL
SELECT 'customers',   COUNT(*) FROM customers
UNION ALL
SELECT 'staff',       COUNT(*) FROM staff
UNION ALL
SELECT 'sales',       COUNT(*) FROM sales;

-- Expected output:
--   genres       | 6
--   authors      | 14
--   books        | 12
--   book_authors | 14
--   customers    | 10
--   staff        | 5
--   sales        | 18


-- ---------------------------------------------------------------
-- TASK 6 — Join Books with Authors and Genre
-- ---------------------------------------------------------------
SELECT
    b.title,
    g.genre_name,
    a.author_name,
    b.unit_price
FROM books b
JOIN genres      g  ON g.genre_id  = b.genre_id
JOIN book_authors ba ON ba.isbn    = b.isbn
JOIN authors      a  ON a.author_id = ba.author_id
ORDER BY b.title;

-- Expected output: 14 rows. Twelve unique titles, but Good Omens
-- and The Pragmatic Programmer each return two rows — one per author.
-- This is the correct behavior: the JOIN expands co-authored books
-- so every author is represented.


-- ---------------------------------------------------------------
-- TASK 7 — Find the Top 5 Customers by Total Spend
-- ---------------------------------------------------------------
SELECT
    c.name,
    c.city,
    ROUND(SUM(s.quantity * s.unit_price), 2) AS total_spend
FROM sales s
JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.name, c.city
ORDER BY total_spend DESC
LIMIT 5;

-- Expected output (approximate):
--   Clara Mensah   | London     | 67.96
--   Ben Okafor     | Bristol    | 44.97
--   Tom Hargreaves | Manchester | 43.96
--   Sophie Chen    | Edinburgh  | 30.97
--   James Torres   | Cardiff    | 23.98


-- ---------------------------------------------------------------
-- TASK 8 — Identify Co-Authored Books
-- ---------------------------------------------------------------
SELECT
    b.title,
    COUNT(ba.author_id) AS author_count
FROM book_authors ba
JOIN books b ON b.isbn = ba.isbn
GROUP BY ba.isbn, b.title
HAVING COUNT(ba.author_id) > 1
ORDER BY b.title;

-- Expected output: 2 rows
--   Good Omens               | 2
--   The Pragmatic Programmer | 2


-- ---------------------------------------------------------------
-- TASK 9 — Daily Sales Summary
-- ---------------------------------------------------------------
SELECT
    sale_date,
    SUM(quantity)                          AS total_units,
    ROUND(SUM(quantity * unit_price), 2)   AS total_revenue
FROM sales
GROUP BY sale_date
ORDER BY sale_date;

-- Expected output: 9 distinct dates.
-- 2025-01-17 has the highest unit count (5 units: Ben's 3 × Educated
-- plus Tom's 2 × Thinking Fast and Slow).
-- 2025-01-20 has the highest revenue day (Zara's $39.99 Pragmatic
-- Programmer + Liam's $11.99 Good Omens = $51.98).


-- ---------------------------------------------------------------
-- TASK 10 — Reflection Query (sample answers)
-- ---------------------------------------------------------------

-- SAMPLE ANSWER A: Which genre generates the most revenue?
SELECT
    g.genre_name,
    ROUND(SUM(s.quantity * s.unit_price), 2) AS total_revenue
FROM sales s
JOIN books  b ON b.isbn     = s.isbn
JOIN genres g ON g.genre_id = b.genre_id
GROUP BY g.genre_name
ORDER BY total_revenue DESC;
-- Non-Fiction leads, driven by Sapiens' multiple sales.

-- SAMPLE ANSWER B: Which staff member processed the most transactions?
SELECT
    st.staff_name,
    st.staff_role,
    COUNT(s.sale_id)                         AS sales_count,
    ROUND(SUM(s.quantity * s.unit_price), 2) AS revenue_processed
FROM sales s
JOIN staff st ON st.staff_id = s.staff_id
GROUP BY st.staff_id, st.staff_name, st.staff_role
ORDER BY sales_count DESC;

-- SAMPLE ANSWER C: Which city has the highest average spend per sale?
SELECT
    c.city,
    ROUND(AVG(s.quantity * s.unit_price), 2) AS avg_sale_value
FROM sales s
JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.city
ORDER BY avg_sale_value DESC;
