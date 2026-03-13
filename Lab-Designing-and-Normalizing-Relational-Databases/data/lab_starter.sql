-- =============================================================
-- Lab: Designing and Normalizing Relational Databases
-- Student Starter File
-- Module 2 — Database Design and Normalization
-- Database Management with AI Integration | General Assembly
-- =============================================================
-- Instructions:
--   Run data/schema_and_seed.sql first to set up the database.
--   Work through each task in order.
--   Write your query below each task prompt.
--   Save your answers — you will copy them into outputs/my_answers.md
-- =============================================================


-- ---------------------------------------------------------------
-- TASK 1 — Inspect the Raw Data
-- ---------------------------------------------------------------
-- Review the unnormalized sales_raw table.
-- Run this query and observe the structure: what repeats?
-- What data would change across multiple rows if a customer
-- updated their email address?
-- Expected: 10 rows showing the flat, redundant structure

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 2 — Count Customer Record Occurrences
-- ---------------------------------------------------------------
-- Write a query that counts how many rows in sales_raw exist
-- for each customer_email. Order results by count descending.
-- This reveals which customers appear multiple times —
-- a signal of data redundancy.
-- Expected: 7 distinct emails; Clara and Tom appear more than once

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 3 — Measure the Update Anomaly Risk
-- ---------------------------------------------------------------
-- For each book ISBN in sales_raw, count how many rows would need
-- to be updated if that book's title or price changed.
-- Include the book_title and isbn in your output.
-- Order by row count descending.
-- Expected: ISBNs that appear in multiple rows have a higher
-- update risk — changing one fact requires editing many rows

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 4 — Extract Distinct Lookup Values
-- ---------------------------------------------------------------
-- Write a query that lists all distinct genre values from sales_raw,
-- sorted alphabetically. These are the values that belong in a
-- dedicated genres lookup table.
-- Then write a second query listing all distinct author names.
-- Expected: 5 distinct genres; 9 distinct author names

-- YOUR QUERY HERE (genres):


-- YOUR QUERY HERE (authors):




-- ---------------------------------------------------------------
-- TASK 5 — Inspect the Normalized Schema
-- ---------------------------------------------------------------
-- The normalized tables have already been created and seeded.
-- Write queries to count rows in each normalized table and
-- confirm the migration looks correct.
-- Use a UNION ALL to display all counts in a single result set.
-- Hint: SELECT 'table_name' AS table_name, COUNT(*) AS row_count FROM ...
-- Expected: genres=6, authors=14, books=12, book_authors=14,
--           customers=10, staff=5, sales=18

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 6 — Join Books with Authors and Genre
-- ---------------------------------------------------------------
-- Write a query that returns each book's title, genre name,
-- author name(s), and unit price from the normalized schema.
-- Use JOIN across books, book_authors, authors, and genres.
-- Order results alphabetically by book title.
-- Expected: 14 rows (12 books, but Good Omens and The Pragmatic
-- Programmer appear twice — once per author)

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 7 — Find the Top 5 Customers by Total Spend
-- ---------------------------------------------------------------
-- Write a query that calculates each customer's total spend
-- (quantity * unit_price summed across all their sales).
-- Return customer name, city, and total_spend.
-- Round total_spend to 2 decimal places.
-- Order by total_spend descending and limit to 5 results.
-- Expected: Clara Mensah should appear near the top

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 8 — Identify Co-Authored Books
-- ---------------------------------------------------------------
-- Write a query that returns only the books that have more than
-- one author. Show the book title and the author count.
-- Hint: use GROUP BY isbn with HAVING COUNT(*) > 1,
-- then JOIN to books to get the title.
-- Expected: 2 books (Good Omens, The Pragmatic Programmer)

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 9 — Daily Sales Summary
-- ---------------------------------------------------------------
-- Write a query that shows total units sold and total revenue
-- for each sale date, ordered chronologically.
-- Include: sale_date, total_units (SUM of quantity),
-- total_revenue (SUM of quantity * unit_price).
-- Expected: 9 distinct dates, with 2025-01-17 showing the
-- highest unit count (5 units across two sales)

-- YOUR QUERY HERE:




-- ---------------------------------------------------------------
-- TASK 10 — Reflection Query (open-ended)
-- ---------------------------------------------------------------
-- Write ONE query of your own that answers a business question
-- you find interesting about this bookshop dataset.
-- Examples to consider (pick one or invent your own):
--   - Which genre generates the most revenue?
--   - Which staff member has processed the most sales?
--   - Which city has the highest average order value?
--   - Are there customers who have only ever bought one book?
-- Comment above your query explaining what question you're answering.

-- BUSINESS QUESTION:

-- YOUR QUERY HERE:
