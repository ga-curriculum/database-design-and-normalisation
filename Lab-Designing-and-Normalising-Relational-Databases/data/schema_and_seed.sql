-- =============================================================
-- Lab: Designing and Normalizing Relational Databases
-- Module 2 — Database Design and Normalization
-- Database Management with AI Integration | General Assembly
-- =============================================================
-- This script creates and populates the lab database schema.
-- Run this file first to set up your environment.
--
-- Schema overview:
--   sales_raw      — unnormalized flat table (starting point for analysis)
--   genres         — lookup table for book genres
--   authors        — author records with nationality
--   books          — normalized book catalog (ISBN as natural key)
--   book_authors   — junction table: supports multiple authors per book
--   customers      — customer records with unique email
--   staff          — bookshop staff
--   sales          — individual sale transactions (normalized)
-- =============================================================


-- =============================================================
-- DROP EXISTING TABLES (safe re-run)
-- =============================================================

DROP TABLE IF EXISTS sales          CASCADE;
DROP TABLE IF EXISTS book_authors   CASCADE;
DROP TABLE IF EXISTS books          CASCADE;
DROP TABLE IF EXISTS customers      CASCADE;
DROP TABLE IF EXISTS staff          CASCADE;
DROP TABLE IF EXISTS authors        CASCADE;
DROP TABLE IF EXISTS genres         CASCADE;
DROP TABLE IF EXISTS sales_raw      CASCADE;


-- =============================================================
-- UNNORMALIZED TABLE
-- Starting point for the lab — analyze this before normalizing
-- =============================================================

-- -------------------------------------------------------------
-- sales_raw: a single flat table that stores all sale details
-- Notice the redundancy: customer info repeats across rows,
-- book info repeats, and a book with two authors cannot be
-- accurately represented in a single row.
-- -------------------------------------------------------------
CREATE TABLE sales_raw (
    sale_id            SERIAL,
    sale_date          DATE,
    customer_name      VARCHAR(100),
    customer_email     VARCHAR(100),
    customer_city      VARCHAR(50),
    book_isbn          VARCHAR(20),
    book_title         VARCHAR(200),
    author_name        VARCHAR(100),   -- only one author per row — a known limitation
    author_nationality VARCHAR(50),
    genre              VARCHAR(50),
    quantity           INTEGER,
    unit_price         NUMERIC(8, 2),
    staff_name         VARCHAR(100),
    staff_role         VARCHAR(50)
);

INSERT INTO sales_raw
    (sale_date, customer_name, customer_email, customer_city,
     book_isbn, book_title, author_name, author_nationality, genre,
     quantity, unit_price, staff_name, staff_role)
VALUES
    ('2025-01-15', 'Clara Mensah',    'clara.mensah@email.com',  'London',
     '978-0-09-958201-1', 'Sapiens',                 'Yuval Noah Harari',  'Israeli',          'Non-Fiction', 2, 12.99, 'James Webb',     'Sales Assistant'),

    ('2025-01-15', 'Tom Hargreaves',  'tom.h@email.com',         'Manchester',
     '978-0-14-028329-7', 'Thinking, Fast and Slow', 'Daniel Kahneman',    'American-Israeli', 'Non-Fiction', 1, 10.99, 'James Webb',     'Sales Assistant'),

    ('2025-01-16', 'Clara Mensah',    'clara.mensah@email.com',  'London',
     '978-0-09-958201-1', 'Sapiens',                 'Yuval Noah Harari',  'Israeli',          'Non-Fiction', 1, 12.99, 'Olivia Grant',   'Senior Associate'),

    ('2025-01-17', 'Ben Okafor',      'ben.okafor@email.com',    'Bristol',
     '978-1-78633-127-7', 'Educated',                'Tara Westover',      'American',         'Memoir',      3,  9.99, 'Olivia Grant',   'Senior Associate'),

    ('2025-01-17', 'Tom Hargreaves',  'tom.h@email.com',         'Manchester',
     '978-0-14-028329-7', 'Thinking, Fast and Slow', 'Daniel Kahneman',    'American-Israeli', 'Non-Fiction', 2, 10.99, 'James Webb',     'Sales Assistant'),

    ('2025-01-18', 'Sophie Chen',     'sophie.chen@email.com',   'Edinburgh',
     '978-1-84-702860-8', 'Atomic Habits',            'James Clear',        'American',         'Self-Help',   1, 14.99, 'Raj Patel',      'Sales Assistant'),

    ('2025-01-18', 'Marcus Williams', 'marcus.w@email.com',      'London',
     '978-0-00-648825-9', 'The Alchemist',            'Paulo Coelho',       'Brazilian',        'Fiction',     2,  8.99, 'Raj Patel',      'Sales Assistant'),

    ('2025-01-19', 'Fatima Al-Hassan','fatima.ah@email.com',     'Birmingham',
     '978-1-52-900853-4', 'Becoming',                 'Michelle Obama',     'American',         'Memoir',      1, 16.99, 'Hannah Schmidt', 'Store Manager'),

    ('2025-01-20', 'Liam Murphy',     'liam.murphy@email.com',   'Dublin',
     '978-0-55-217566-4', 'Good Omens',               'Terry Pratchett',    'British',          'Fiction',     1, 11.99, 'James Webb',     'Sales Assistant'),

    ('2025-01-21', 'James Torres',    'james.torres@email.com',  'Cardiff',
     '978-0-30-788910-9', 'Quiet',                    'Susan Cain',         'American',         'Psychology',  2, 11.99, 'Olivia Grant',   'Senior Associate');

-- Note: Good Omens (978-0-55-217566-4) is co-written by Terry Pratchett AND Neil Gaiman.
-- The flat table can only record one author per row — a structural limitation you will
-- solve by introducing the book_authors junction table in the normalized schema.


-- =============================================================
-- NORMALIZED SCHEMA
-- The target structure after applying 1NF, 2NF, and 3NF
-- =============================================================

-- -------------------------------------------------------------
-- 1. GENRES — lookup table, no dependencies
-- -------------------------------------------------------------
CREATE TABLE genres (
    genre_id    SERIAL      PRIMARY KEY,
    genre_name  VARCHAR(50) NOT NULL UNIQUE
);

-- -------------------------------------------------------------
-- 2. AUTHORS — author records, no dependencies
-- -------------------------------------------------------------
CREATE TABLE authors (
    author_id          SERIAL       PRIMARY KEY,
    author_name        VARCHAR(100) NOT NULL,
    author_nationality VARCHAR(50)
);

-- -------------------------------------------------------------
-- 3. BOOKS — one row per title; genre resolved via FK
-- ISBN is used as the natural primary key (stable, unique, business-meaningful)
-- -------------------------------------------------------------
CREATE TABLE books (
    isbn        VARCHAR(20)    PRIMARY KEY,
    title       VARCHAR(200)   NOT NULL,
    genre_id    INTEGER        NOT NULL REFERENCES genres(genre_id),
    unit_price  NUMERIC(8, 2)  NOT NULL CHECK (unit_price > 0)
);

-- -------------------------------------------------------------
-- 4. BOOK_AUTHORS — junction table: many-to-many between books and authors
-- Allows a book to have multiple authors and an author to write multiple books
-- -------------------------------------------------------------
CREATE TABLE book_authors (
    isbn       VARCHAR(20) NOT NULL REFERENCES books(isbn),
    author_id  INTEGER     NOT NULL REFERENCES authors(author_id),
    PRIMARY KEY (isbn, author_id)
);

-- -------------------------------------------------------------
-- 5. CUSTOMERS — one row per customer; email enforced unique
-- -------------------------------------------------------------
CREATE TABLE customers (
    customer_id  SERIAL       PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    city         VARCHAR(50)
);

-- -------------------------------------------------------------
-- 6. STAFF — bookshop employees
-- -------------------------------------------------------------
CREATE TABLE staff (
    staff_id    SERIAL       PRIMARY KEY,
    staff_name  VARCHAR(100) NOT NULL,
    staff_role  VARCHAR(50)  NOT NULL
);

-- -------------------------------------------------------------
-- 7. SALES — individual sale transactions
-- Links customers, books, and staff; stores the price at time of sale
-- -------------------------------------------------------------
CREATE TABLE sales (
    sale_id      SERIAL         PRIMARY KEY,
    sale_date    DATE           NOT NULL DEFAULT CURRENT_DATE,
    customer_id  INTEGER        NOT NULL REFERENCES customers(customer_id),
    isbn         VARCHAR(20)    NOT NULL REFERENCES books(isbn),
    staff_id     INTEGER        NOT NULL REFERENCES staff(staff_id),
    quantity     INTEGER        NOT NULL CHECK (quantity >= 1),
    unit_price   NUMERIC(8, 2)  NOT NULL CHECK (unit_price > 0)
);


-- =============================================================
-- SEED DATA — NORMALIZED TABLES
-- Minimum 8–10 rows per main table; realistic and diverse data
-- =============================================================

-- Genres
INSERT INTO genres (genre_name) VALUES
    ('Non-Fiction'),
    ('Fiction'),
    ('Memoir'),
    ('Self-Help'),
    ('Psychology'),
    ('Technology');

-- Authors (14 authors, including two pairs for co-authored books)
INSERT INTO authors (author_name, author_nationality) VALUES
    ('Yuval Noah Harari',  'Israeli'),           --  1
    ('Daniel Kahneman',    'American-Israeli'),  --  2
    ('Tara Westover',      'American'),          --  3
    ('F. Scott Fitzgerald','American'),          --  4
    ('James Clear',        'American'),          --  5
    ('Paulo Coelho',       'Brazilian'),         --  6
    ('Michelle Obama',     'American'),          --  7
    ('Terry Pratchett',    'British'),           --  8
    ('Neil Gaiman',        'British'),           --  9
    ('Susan Cain',         'American'),          -- 10
    ('Sally Rooney',       'Irish'),             -- 11
    ('Bill Bryson',        'American'),          -- 12
    ('David Thomas',       'British'),           -- 13
    ('Andrew Hunt',        'American');          -- 14

-- Books (12 titles across 6 genres)
INSERT INTO books (isbn, title, genre_id, unit_price) VALUES
    ('978-0-09-958201-1', 'Sapiens',                  1, 12.99),
    ('978-0-14-028329-7', 'Thinking, Fast and Slow',  1, 10.99),
    ('978-1-78633-127-7', 'Educated',                 3,  9.99),
    ('978-0-74-327356-5', 'The Great Gatsby',         2,  7.99),
    ('978-1-84-702860-8', 'Atomic Habits',            4, 14.99),
    ('978-0-00-648825-9', 'The Alchemist',            2,  8.99),
    ('978-1-52-900853-4', 'Becoming',                 3, 16.99),
    ('978-0-55-217566-4', 'Good Omens',               2, 11.99),  -- co-authored: Pratchett + Gaiman
    ('978-0-13-595705-9', 'The Pragmatic Programmer', 6, 39.99),  -- co-authored: Thomas + Hunt
    ('978-0-30-788910-9', 'Quiet',                    5, 11.99),
    ('978-0-57-135610-8', 'Normal People',            2,  8.99),
    ('978-0-55-277596-1', 'The Body',                 1, 14.99);

-- Book-Author relationships (14 rows; two books have two authors each)
INSERT INTO book_authors (isbn, author_id) VALUES
    ('978-0-09-958201-1',  1),  -- Sapiens           → Harari
    ('978-0-14-028329-7',  2),  -- Thinking Fast     → Kahneman
    ('978-1-78633-127-7',  3),  -- Educated          → Westover
    ('978-0-74-327356-5',  4),  -- The Great Gatsby  → Fitzgerald
    ('978-1-84-702860-8',  5),  -- Atomic Habits     → Clear
    ('978-0-00-648825-9',  6),  -- The Alchemist     → Coelho
    ('978-1-52-900853-4',  7),  -- Becoming          → Obama
    ('978-0-55-217566-4',  8),  -- Good Omens        → Pratchett
    ('978-0-55-217566-4',  9),  -- Good Omens        → Gaiman (second author)
    ('978-0-13-595705-9', 13),  -- Pragmatic Prog    → David Thomas
    ('978-0-13-595705-9', 14),  -- Pragmatic Prog    → Andrew Hunt (second author)
    ('978-0-30-788910-9', 10),  -- Quiet             → Cain
    ('978-0-57-135610-8', 11),  -- Normal People     → Rooney
    ('978-0-55-277596-1', 12);  -- The Body          → Bryson

-- Customers (10 customers, diverse cities)
INSERT INTO customers (name, email, city) VALUES
    ('Clara Mensah',      'clara.mensah@email.com',   'London'),       --  1
    ('Tom Hargreaves',    'tom.h@email.com',           'Manchester'),   --  2
    ('Ben Okafor',        'ben.okafor@email.com',      'Bristol'),      --  3
    ('Sophie Chen',       'sophie.chen@email.com',     'Edinburgh'),    --  4
    ('Marcus Williams',   'marcus.w@email.com',        'London'),       --  5
    ('Fatima Al-Hassan',  'fatima.ah@email.com',       'Birmingham'),   --  6
    ('Liam Murphy',       'liam.murphy@email.com',     'Dublin'),       --  7
    ('Zara Kowalski',     'zara.k@email.com',          'Glasgow'),      --  8
    ('James Torres',      'james.torres@email.com',    'Cardiff'),      --  9
    ('Amara Singh',       'amara.singh@email.com',     'Leeds');        -- 10

-- Staff (5 employees)
INSERT INTO staff (staff_name, staff_role) VALUES
    ('James Webb',     'Sales Assistant'),   -- 1
    ('Olivia Grant',   'Senior Associate'),  -- 2
    ('Raj Patel',      'Sales Assistant'),   -- 3
    ('Hannah Schmidt', 'Store Manager'),     -- 4
    ('Carlos Rivera',  'Senior Associate');  -- 5

-- Sales (18 transactions across 10 days)
INSERT INTO sales (sale_date, customer_id, isbn, staff_id, quantity, unit_price) VALUES
    ('2025-01-15', 1,  '978-0-09-958201-1', 1, 2, 12.99),  -- Clara    × Sapiens ×2
    ('2025-01-15', 2,  '978-0-14-028329-7', 1, 1, 10.99),  -- Tom      × TFS ×1
    ('2025-01-16', 1,  '978-0-09-958201-1', 2, 1, 12.99),  -- Clara    × Sapiens ×1 (repeat purchase)
    ('2025-01-17', 3,  '978-1-78633-127-7', 2, 3,  9.99),  -- Ben      × Educated ×3
    ('2025-01-17', 2,  '978-0-14-028329-7', 1, 2, 10.99),  -- Tom      × TFS ×2 (repeat)
    ('2025-01-18', 4,  '978-1-84-702860-8', 3, 1, 14.99),  -- Sophie   × Atomic Habits ×1
    ('2025-01-18', 5,  '978-0-00-648825-9', 3, 2,  8.99),  -- Marcus   × Alchemist ×2
    ('2025-01-19', 6,  '978-1-52-900853-4', 4, 1, 16.99),  -- Fatima   × Becoming ×1
    ('2025-01-20', 7,  '978-0-55-217566-4', 1, 1, 11.99),  -- Liam     × Good Omens ×1
    ('2025-01-20', 8,  '978-0-13-595705-9', 5, 1, 39.99),  -- Zara     × Pragmatic Prog ×1
    ('2025-01-21', 9,  '978-0-30-788910-9', 2, 2, 11.99),  -- James    × Quiet ×2
    ('2025-01-21', 10, '978-0-57-135610-8', 3, 1,  8.99),  -- Amara    × Normal People ×1
    ('2025-01-22', 1,  '978-0-55-277596-1', 1, 1, 14.99),  -- Clara    × The Body ×1
    ('2025-01-22', 4,  '978-0-74-327356-5', 4, 2,  7.99),  -- Sophie   × Gatsby ×2
    ('2025-01-23', 3,  '978-1-84-702860-8', 5, 1, 14.99),  -- Ben      × Atomic Habits ×1
    ('2025-01-23', 6,  '978-0-09-958201-1', 2, 1, 12.99),  -- Fatima   × Sapiens ×1
    ('2025-01-24', 2,  '978-1-52-900853-4', 1, 1, 16.99),  -- Tom      × Becoming ×1
    ('2025-01-24', 5,  '978-0-55-217566-4', 3, 1, 11.99);  -- Marcus   × Good Omens ×1

-- =============================================================
-- VERIFICATION — run these after seeding to confirm row counts
-- =============================================================
-- SELECT 'genres'      AS table_name, COUNT(*) AS row_count FROM genres
-- UNION ALL
-- SELECT 'authors',    COUNT(*) FROM authors
-- UNION ALL
-- SELECT 'books',      COUNT(*) FROM books
-- UNION ALL
-- SELECT 'book_authors', COUNT(*) FROM book_authors
-- UNION ALL
-- SELECT 'customers',  COUNT(*) FROM customers
-- UNION ALL
-- SELECT 'staff',      COUNT(*) FROM staff
-- UNION ALL
-- SELECT 'sales',      COUNT(*) FROM sales
-- UNION ALL
-- SELECT 'sales_raw',  COUNT(*) FROM sales_raw;
