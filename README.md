# Module 2: Database Design and Normalization

![Module](https://img.shields.io/badge/Module_2-Database_Design_%26_Normalization-58A6FF?style=for-the-badge)
![Duration](https://img.shields.io/badge/Duration-120_min-3FB950?style=for-the-badge)
![Tools](https://img.shields.io/badge/Tools-PostgreSQL-F78166?style=for-the-badge&logo=postgresql&logoColor=white)
![Level](https://img.shields.io/badge/Level-Beginner-BC8CFF?style=for-the-badge)

**Session Time:** 120 minutes

---

## Prerequisites

- Familiarity with basic SQL syntax (SELECT, INSERT, CREATE TABLE)
- Understanding of what a relational database is and how tables store data
- Completion of Module 1: Introduction to Modern Database Systems

---

## Table of Contents

1. [Learning Objectives](#learning-objectives)
2. [What You Will Learn](#what-you-will-learn)
3. [Normalization: Designing Databases to Reduce Redundancy](#normalization-designing-databases-to-reduce-redundancy)
4. [Entity-Relationship Diagrams: Modeling Data Relationships](#entity-relationship-diagrams-modeling-data-relationships)
5. [Integrity Constraints: Enforcing Accurate and Consistent Data](#integrity-constraints-enforcing-accurate-and-consistent-data)
6. [Wrap-Up Reflection](#wrap-up-reflection)
7. [Resources](#resources)

---

## Learning Objectives

By the end of this module, you'll be able to:

- Design relational databases using normalization principles to reduce redundancy.
- Create entity-relationship diagrams to model data relationships.
- Implement integrity constraints to maintain accurate and consistent data.

---

## What You Will Learn

Every data professional eventually inherits a database that causes problems: duplicate records, inconsistent values, updates that break other data. These problems almost always trace back to poor schema design. In this module, you will learn how to think rigorously about structure before writing a single row of data.

You will work through normalization — the process of organizing tables so that each piece of information is stored exactly once and in the right place. You will learn to draw entity-relationship (ER) diagrams to communicate your designs clearly to teammates and stakeholders. Finally, you will implement database constraints that make PostgreSQL enforce the rules your business depends on, automatically.

The skills in this module underpin everything else in the course: pipelines, warehouses, and analytics all break down when the source schema is poorly designed. Getting this right at the start saves enormous effort later.

> 💡 **Big idea:** A well-designed schema is not just a technical artifact — it is a precise, enforceable model of how your business actually works.

---

## Normalization: Designing Databases to Reduce Redundancy

### What Is Normalization?

Normalization is a systematic process of structuring a relational database to:

- Eliminate data redundancy (storing the same fact multiple times)
- Prevent update anomalies (changing one row breaks another)
- Ensure data integrity (the schema enforces correctness by design)

The process is defined through a series of **normal forms** — each one building on the last. In practice, most production databases target **Third Normal Form (3NF)**, which eliminates the most common classes of redundancy.

### The Problem: An Unnormalized Table

Imagine an e-commerce company stores all order information in a single flat table:

| order_id | customer_name | customer_email         | product_id | product_name   | category    | unit_price | quantity |
|----------|---------------|------------------------|------------|----------------|-------------|------------|----------|
| 1001     | Aisha Patel   | aisha@example.com      | P01        | Wireless Mouse | Electronics | 29.99      | 2        |
| 1001     | Aisha Patel   | aisha@example.com      | P02        | USB-C Hub      | Electronics | 49.99      | 1        |
| 1002     | Ben Okafor    | ben@example.com        | P01        | Wireless Mouse | Electronics | 29.99      | 1        |
| 1003     | Aisha Patel   | aisha@example.com      | P03        | Desk Lamp      | Furniture   | 34.99      | 3        |

This table has serious problems:

- **Redundancy:** Aisha's email address appears three times. If it changes, every row must be updated.
- **Update anomaly:** Changing the price of `P01` requires updating multiple rows.
- **Insertion anomaly:** You cannot add a new product until someone orders it.
- **Deletion anomaly:** Deleting order 1002 also destroys the only record that Ben Okafor is a customer.

### First Normal Form (1NF)

**Rule:** Every column must contain atomic (indivisible) values, and each row must be unique.

A table violates 1NF if any cell holds a list or composite value, such as `"Electronics, Computers"` in a single category field.

The unnormalized table above technically satisfies 1NF because each cell holds a single value. However, the repeated rows still cause the anomalies described above — which is why we need the higher normal forms.

> 🧠 **Key concept:** 1NF is the baseline. Real-world design problems are usually caused by 2NF and 3NF violations, not 1NF.

### Second Normal Form (2NF)

**Rule:** The table must be in 1NF, and every non-key column must depend on the **whole** primary key — not just part of it.

2NF violations occur when a table has a **composite primary key** and some columns depend on only one part of it.

In our example, if we set `(order_id, product_id)` as the composite key:

- `product_name`, `category`, and `unit_price` depend only on `product_id` — **not** on `order_id`.
- `customer_name` and `customer_email` depend only on `order_id` — **not** on `product_id`.

These are **partial dependencies** — a 2NF violation.

**Fix:** Decompose the table so each non-key attribute depends on the full primary key.

```sql
-- Orders table: depends entirely on order_id
CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER,
    order_date   DATE
);

-- Order line items: depends on (order_id, product_id) together
CREATE TABLE order_items (
    order_id    INTEGER,
    product_id  VARCHAR(10),
    quantity    INTEGER,
    PRIMARY KEY (order_id, product_id)
);

-- Products table: depends entirely on product_id
CREATE TABLE products (
    product_id    VARCHAR(10) PRIMARY KEY,
    product_name  VARCHAR(100),
    category      VARCHAR(50),
    unit_price    NUMERIC(10, 2)
);
```

### Third Normal Form (3NF)

**Rule:** The table must be in 2NF, and every non-key column must depend **directly** on the primary key — not on another non-key column.

A dependency between two non-key columns is called a **transitive dependency** — a 3NF violation.

In the `products` table above, imagine we store `category_manager` alongside `category`. The manager depends on the category, not on `product_id` directly. That is a transitive dependency.

**Fix:** Extract the transitive dependency into its own table.

```sql
-- Categories table: category attributes belong here
CREATE TABLE categories (
    category_id      SERIAL PRIMARY KEY,
    category_name    VARCHAR(50) UNIQUE NOT NULL,
    category_manager VARCHAR(100)
);

-- Products table: references categories by ID
CREATE TABLE products (
    product_id    VARCHAR(10)  PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category_id   INTEGER      REFERENCES categories(category_id),
    unit_price    NUMERIC(10, 2) NOT NULL
);
```

> ⚠️ **Warning:** Over-normalization is a real risk. Splitting tables beyond 3NF (into BCNF or 4NF) can produce schemas that are theoretically pure but operationally awkward — requiring many joins for simple queries. Target 3NF as your default; go further only when there is a clear, specific reason.

### The Normalization Journey at a Glance

![Normalization Journey](assets/normalization_journey.png)

```mermaid
flowchart TD
    UNF["🗂️ Unnormalized\nFlat table with repeating groups"]
    NF1["1️⃣ 1NF\nAtomic values, unique rows"]
    NF2["2️⃣ 2NF\nNo partial dependencies\non composite key"]
    NF3["3️⃣ 3NF\nNo transitive dependencies\nbetween non-key columns"]

    UNF -->|"Eliminate repeating\ngroups and lists"| NF1
    NF1 -->|"Decompose partial\ndependencies"| NF2
    NF2 -->|"Decompose transitive\ndependencies"| NF3

    style UNF fill:#2A1A1A,color:#F85149,stroke:#F85149
    style NF1 fill:#2A2A1A,color:#E3B341,stroke:#E3B341
    style NF2 fill:#1C2A3A,color:#58A6FF,stroke:#58A6FF
    style NF3 fill:#1A2A1A,color:#3FB950,stroke:#3FB950
```

### Comparison: Normal Forms Side by Side

| Normal Form | Eliminates | Key Question to Ask |
|-------------|------------|---------------------|
| 1NF | Repeating groups, non-atomic values | Does every cell hold a single value? |
| 2NF | Partial dependencies | Does every column depend on the **whole** key? |
| 3NF | Transitive dependencies | Does every column depend **directly** on the key? |

### Follow-Along: Normalize a Raw Dataset

Consider a healthcare clinic's unnormalized appointment log:

```sql
-- Create the raw, unnormalized table
CREATE TABLE appointments_raw (
    appt_id          SERIAL,
    patient_name     VARCHAR(100),
    patient_phone    VARCHAR(20),
    doctor_name      VARCHAR(100),
    doctor_specialty VARCHAR(50),
    appt_date        DATE,
    room_number      INTEGER
);

-- Insert sample data
INSERT INTO appointments_raw VALUES
(1, 'Clara Mensah',   '07700 900123', 'Dr. Santos', 'Cardiology', '2025-06-10', 12),
(2, 'Tom Hargreaves', '07700 900456', 'Dr. Aoki',   'Neurology',  '2025-06-10', 8),
(3, 'Clara Mensah',   '07700 900123', 'Dr. Aoki',   'Neurology',  '2025-06-12', 8),
(4, 'Priya Nair',     '07700 900789', 'Dr. Santos', 'Cardiology', '2025-06-13', 12);
```

Identify the dependencies and decompose this into 3NF. Your normalized schema should include `patients`, `doctors`, and `appointments` tables.

---

## Entity-Relationship Diagrams: Modeling Data Relationships

### What Is an ER Diagram?

An **entity-relationship (ER) diagram** is a visual blueprint of a database schema. It shows:

- **Entities** — the "things" the database tracks (e.g., Customer, Order, Product)
- **Attributes** — the properties of each entity (e.g., customer_name, email)
- **Relationships** — how entities connect (e.g., a customer *places* many orders)
- **Cardinality** — the quantity of each entity in a relationship (one-to-one, one-to-many, many-to-many)

ER diagrams are drawn before writing any SQL. They allow you to catch design mistakes on paper, align with stakeholders on the data model, and communicate schema decisions to teammates who may not read SQL fluently.

### Cardinality Notation

| Relationship | Meaning | Example |
|--------------|---------|---------|
| One-to-One (1:1) | Each row in A relates to exactly one row in B | A user has one profile |
| One-to-Many (1:N) | One row in A relates to many rows in B | One customer places many orders |
| Many-to-Many (M:N) | Many rows in A relate to many rows in B | Students enroll in many courses; courses have many students |

> 🧠 **Key concept:** Many-to-many relationships cannot be implemented directly in a relational database. They require a **junction table** (also called a bridge or associative table) that holds foreign keys from both sides of the relationship.

### ER Diagram: E-Commerce Schema

```mermaid
erDiagram
    CUSTOMERS {
        int     customer_id  PK
        varchar name
        varchar email
        varchar phone
    }
    ORDERS {
        int     order_id    PK
        int     customer_id FK
        date    order_date
        varchar status
    }
    ORDER_ITEMS {
        int     order_id    FK
        varchar product_id  FK
        int     quantity
        numeric unit_price
    }
    PRODUCTS {
        varchar product_id   PK
        varchar product_name
        int     category_id  FK
        numeric unit_price
    }
    CATEGORIES {
        int     category_id   PK
        varchar category_name
    }

    CUSTOMERS  ||--o{ ORDERS      : "places"
    ORDERS     ||--o{ ORDER_ITEMS : "contains"
    PRODUCTS   ||--o{ ORDER_ITEMS : "included in"
    CATEGORIES ||--o{ PRODUCTS    : "classifies"
```

This diagram makes the schema's structure immediately legible: one customer places many orders; each order contains many items; each item references a product; each product belongs to a category.

### Reading Crow's Foot Notation

Mermaid ER diagrams use **crow's foot notation** to express cardinality. The symbols on each end of a relationship line indicate the minimum and maximum count:

| Symbol | Meaning |
|--------|---------|
| `\|\|` | Exactly one |
| `o\|` | Zero or one |
| `\|{` | One or many |
| `o{` | Zero or many |

So `CUSTOMERS ||--o{ ORDERS` reads: "one customer is associated with zero or many orders."

### Follow-Along: Draw an ER Diagram for a Logistics System

A logistics company tracks **shipments**. Each shipment:
- Belongs to exactly one **customer**
- Is handled by exactly one **carrier** (e.g., DHL, FedEx)
- Contains one or more **packages**
- Each package has a weight, dimensions, and a destination **address**

```mermaid
erDiagram
    CUSTOMERS {
        int     customer_id PK
        varchar name
        varchar email
    }
    CARRIERS {
        int     carrier_id    PK
        varchar carrier_name
        varchar contact_email
    }
    SHIPMENTS {
        int     shipment_id      PK
        int     customer_id      FK
        int     carrier_id       FK
        date    shipped_date
        varchar tracking_number
    }
    PACKAGES {
        int     package_id           PK
        int     shipment_id          FK
        numeric weight_kg
        varchar dimensions
        varchar destination_address
    }

    CUSTOMERS ||--o{ SHIPMENTS : "sends"
    CARRIERS  ||--o{ SHIPMENTS : "handles"
    SHIPMENTS ||--o{ PACKAGES  : "contains"
```

---

## Integrity Constraints: Enforcing Accurate and Consistent Data

### Why Constraints Matter

A database without constraints relies entirely on application code to enforce data quality. This is fragile: bugs in one service, a direct database query from a script, or a data migration can all bypass application-level checks. Constraints embed the rules inside the database itself — the last line of defense.

```mermaid
flowchart LR
    APP[Application Code] -->|"Can be bypassed\nby scripts or bugs"| DB[(Database)]
    CONSTRAINTS[DB Constraints] -->|"Always enforced\nno matter the source"| DB

    style APP fill:#2A1A1A,color:#F85149,stroke:#F85149
    style CONSTRAINTS fill:#1A2A1A,color:#3FB950,stroke:#3FB950
    style DB fill:#1C2A3A,color:#58A6FF,stroke:#58A6FF
```

PostgreSQL supports five primary constraint types:

| Constraint | Purpose | Example |
|------------|---------|---------|
| `PRIMARY KEY` | Uniquely identifies each row; implies NOT NULL | `order_id SERIAL PRIMARY KEY` |
| `FOREIGN KEY` | Ensures referenced rows exist in another table | `REFERENCES customers(customer_id)` |
| `NOT NULL` | Prevents missing values in a column | `email VARCHAR(100) NOT NULL` |
| `UNIQUE` | Ensures no two rows share the same value | `email VARCHAR(100) UNIQUE` |
| `CHECK` | Validates column values against a condition | `CHECK (unit_price > 0)` |

### Implementing the E-Commerce Schema with Constraints

```sql
-- Categories: referenced by products
CREATE TABLE categories (
    category_id   SERIAL       PRIMARY KEY,
    category_name VARCHAR(50)  NOT NULL UNIQUE
);

-- Customers: email must be unique and non-null
CREATE TABLE customers (
    customer_id  SERIAL        PRIMARY KEY,
    name         VARCHAR(100)  NOT NULL,
    email        VARCHAR(100)  NOT NULL UNIQUE,
    phone        VARCHAR(20)
);

-- Products: price must be positive; category must exist
CREATE TABLE products (
    product_id    VARCHAR(10)    PRIMARY KEY,
    product_name  VARCHAR(100)   NOT NULL,
    category_id   INTEGER        NOT NULL REFERENCES categories(category_id),
    unit_price    NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0)
);

-- Orders: status restricted to known values
CREATE TABLE orders (
    order_id    SERIAL      PRIMARY KEY,
    customer_id INTEGER     NOT NULL REFERENCES customers(customer_id),
    order_date  DATE        NOT NULL DEFAULT CURRENT_DATE,
    status      VARCHAR(20) NOT NULL DEFAULT 'pending'
                            CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled'))
);

-- Order items: quantity must be at least 1
CREATE TABLE order_items (
    order_id    INTEGER        NOT NULL REFERENCES orders(order_id)   ON DELETE CASCADE,
    product_id  VARCHAR(10)    NOT NULL REFERENCES products(product_id),
    quantity    INTEGER        NOT NULL CHECK (quantity >= 1),
    unit_price  NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id)
);
```

### Referential Integrity Actions

When a parent row is deleted, PostgreSQL can handle the orphaned child rows in several ways. This is controlled by the `ON DELETE` clause on a foreign key:

| Action | Behavior | When to Use |
|--------|-----------|-------------|
| `RESTRICT` (default) | Blocks deletion if child rows exist | Most cases — prevents accidental data loss |
| `CASCADE` | Deletes child rows automatically | When children have no meaning without the parent (e.g., order items without an order) |
| `SET NULL` | Sets the foreign key column to NULL | When children can exist independently (e.g., a post whose author was deleted) |
| `SET DEFAULT` | Sets the foreign key to a default value | Rare; useful for audit-trail patterns |

```sql
-- Example: cascading delete from orders to order_items
-- Deleting an order automatically removes its line items
ALTER TABLE order_items
    DROP CONSTRAINT order_items_order_id_fkey,
    ADD  CONSTRAINT order_items_order_id_fkey
         FOREIGN KEY (order_id)
         REFERENCES orders(order_id)
         ON DELETE CASCADE;
```

> ⚠️ **Warning:** `ON DELETE CASCADE` is powerful but dangerous. If you accidentally delete a parent row, all its children disappear silently. Use it only when the child rows are truly meaningless without the parent, and always test the behavior in a staging environment first.

### Testing Your Constraints

Once constraints are in place, test them explicitly to confirm they behave as expected:

```sql
-- This should succeed
INSERT INTO customers (name, email) VALUES ('Aisha Patel', 'aisha@example.com');

-- This should fail: duplicate email (UNIQUE violation)
INSERT INTO customers (name, email) VALUES ('Aisha Patel II', 'aisha@example.com');
-- ERROR: duplicate key value violates unique constraint "customers_email_key"

-- This should fail: non-existent customer_id (FOREIGN KEY violation)
INSERT INTO orders (customer_id, order_date) VALUES (9999, CURRENT_DATE);
-- ERROR: insert or update on table "orders" violates foreign key constraint

-- This should fail: negative price (CHECK violation)
INSERT INTO products VALUES ('P99', 'Broken Item', 1, -5.00);
-- ERROR: new row for relation "products" violates check constraint "products_unit_price_check"
```

> ✅ **Best practice:** Always write at least one test that intentionally violates each constraint after creating a schema. If the database does not reject the bad data, the constraint is not working as expected.

### Follow-Along: Add Constraints to the Clinic Schema

Return to the clinic schema you created during the normalization section. Add appropriate constraints:

```sql
-- Patients: phone is optional; email must be unique if provided
CREATE TABLE patients (
    patient_id  SERIAL       PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    phone       VARCHAR(20),
    email       VARCHAR(100) UNIQUE
);

-- Doctors: specialty must not be null; email must be unique
CREATE TABLE doctors (
    doctor_id   SERIAL       PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    specialty   VARCHAR(50)  NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE
);

-- Appointments: date must be in the future at insert time; room must be positive
CREATE TABLE appointments (
    appt_id     SERIAL   PRIMARY KEY,
    patient_id  INTEGER  NOT NULL REFERENCES patients(patient_id),
    doctor_id   INTEGER  NOT NULL REFERENCES doctors(doctor_id),
    appt_date   DATE     NOT NULL CHECK (appt_date >= CURRENT_DATE),
    room_number INTEGER  CHECK (room_number > 0)
);
```

After creating the tables, verify the constraints by attempting invalid inserts (duplicate email, past appointment date, room number of zero) and confirming PostgreSQL rejects them.

---

---

## AI Integration: Schema Design for AI-Powered Applications

![AI Integration](https://img.shields.io/badge/AI_Integration-Enabled-E3B341?style=for-the-badge&logo=anthropic&logoColor=white)

The normalization principles and constraint patterns you learned in this module are the foundation that makes AI-powered applications reliable. When a machine learning model or an LLM-based pipeline reads from your database, a poorly designed schema causes the same problems it causes for human analysts — duplicated data, ambiguous relationships, and integrity violations — except that models cannot reason their way around them the way a human can.

### How Schema Design Affects AI Pipelines

Consider a product recommendation model that trains on purchase history. If your `orders` table is denormalized (customer name repeated on every row), the model ingests inconsistent representations of the same customer and learns noise instead of signal. A normalized schema with a clean `customers` table and a proper `order_items` junction table gives the model one authoritative record per entity.

```sql
-- ❌ Denormalized: model sees "Aisha Patel" and "A. Patel" as different customers
SELECT customer_name, product_id, quantity
FROM orders_flat;

-- ✅ Normalized: one customer_id = one customer, always
SELECT c.customer_id, c.email, oi.product_id, oi.quantity
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id;
```

### Designing Tables for LLM Output Storage

When your pipeline calls an LLM API (GPT, Claude, Gemini) and stores the results, the schema you design determines whether those outputs are queryable, auditable, and cost-trackable. A well-normalized schema for LLM responses separates the prompt, the response, and the metadata:

```sql
-- Store LLM calls in a normalized, auditable structure
CREATE TABLE llm_prompts (
    prompt_id     SERIAL       PRIMARY KEY,
    template_name VARCHAR(100) NOT NULL,
    prompt_text   TEXT         NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE llm_responses (
    response_id   SERIAL       PRIMARY KEY,
    prompt_id     INTEGER      NOT NULL REFERENCES llm_prompts(prompt_id),
    model_name    VARCHAR(50)  NOT NULL,                 -- e.g. 'gpt-4o', 'claude-3-5-sonnet'
    response_text TEXT         NOT NULL,
    tokens_used   INTEGER      CHECK (tokens_used > 0),  -- for cost tracking
    latency_ms    INTEGER      CHECK (latency_ms >= 0),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
```

This design lets you query: which prompt templates produce the shortest responses? Which model has the lowest average latency? How many tokens did a given campaign consume? These are questions your business will ask — and the schema you design today determines whether they are answerable tomorrow.

> 🧠 **Key insight:** The data engineer who designs the schema is often not the same person who trains the model or builds the LLM pipeline. A clean, well-constrained schema is a contract — it protects downstream consumers (analysts, data scientists, AI systems) from upstream chaos.

---

## Wrap-Up Reflection

1. **New scenario:** A streaming platform tracks users, playlists, and songs. A user can have many playlists; a playlist can contain many songs; a song can appear in many playlists. How would you model the relationship between playlists and songs? What table(s) would you create, and what constraints would you apply?

2. **Explain to a colleague:** A teammate suggests keeping all order and customer data in one table because it "makes queries simpler." How would you explain the risks of this approach and the benefits of normalization to someone unfamiliar with database design?

3. **Looking ahead:** In Module 3, you will write advanced SQL queries — joins, subqueries, and views — against a normalized schema. Based on what you built today, what do you anticipate will be different (or easier) about querying a well-structured schema compared to a flat table?

---

## Resources

**Core Reading**
- [PostgreSQL: Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html) — Official documentation for all constraint types
- [PostgreSQL: Data Definition](https://www.postgresql.org/docs/current/ddl.html) — Complete reference for CREATE TABLE and schema design
- [Database Normalization — IBM](https://www.ibm.com/topics/database-normalization) — Clear, practitioner-focused explanation of normal forms

**Deep Dives**
- [Codd's 12 Rules](https://en.wikipedia.org/wiki/Codd%27s_12_rules) — The theoretical foundation behind relational database design
- [Database Design for Mere Mortals — Hernandez](https://www.informit.com/store/database-design-for-mere-mortals-25th-anniversary-edition-9780136788041) — The definitive practical guide to relational database design

**Interactive Practice**
- [SQLZoo: CREATE TABLE](https://sqlzoo.net/) — Browser-based SQL exercises including schema creation
- [pgExercises](https://pgexercises.com/) — PostgreSQL-specific exercises covering DDL and constraints

**Next in This Course**
- 📘 Module 3: Querying and Managing Relational Data with SQL
- 📘 Module 4: Scaling Databases for Performance and Reliability
