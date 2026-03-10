# Instructor Guide — Module 2: Database Design and Normalisation

---

## Session Overview

| Item | Detail |
|------|--------|
| Duration | 120 minutes |
| Format | Instruction + Lab |
| Tools | PostgreSQL |
| Difficulty | Intermediate |

---

## Timing Breakdown

| Time | Activity |
|------|----------|
| 0:00 – 0:05 | Welcome & module framing |
| 0:05 – 0:30 | Microlesson 1: Normalisation (1NF, 2NF, 3NF) |
| 0:30 – 0:50 | Microlesson 2: ER Diagrams and cardinality |
| 0:50 – 1:00 | Microlesson 3: Integrity constraints in PostgreSQL |
| 1:00 – 1:05 | Lab introduction and setup check |
| 1:05 – 1:50 | Lab: Designing and Normalising Relational Databases |
| 1:50 – 2:00 | Debrief & preview of Module 3 |

---

## Key Concepts to Emphasise

1. **Normalisation is design, not optimisation.** Many learners associate performance with normalisation. Clarify early that normalisation is primarily about correctness and maintainability, not speed. Performance tuning (indexes, denormalisation for analytics) comes later in Module 4.

2. **The three anomalies are the "why".** Before diving into the rules of each normal form, spend time demonstrating update, insertion, and deletion anomalies on the unnormalised `sales_raw` table. Anomalies make the problem tangible; the normal forms are the solution.

3. **Cardinality before SQL.** Encourage learners to draw (even sketch on paper) before writing `CREATE TABLE`. Learners who jump straight to SQL often create schemas with missing junction tables or incorrect foreign key directions.

4. **Constraints are documentation that runs.** Frame constraints not just as guardrails but as executable business rules. A `CHECK (status IN ('pending', 'confirmed', 'shipped'))` tells anyone reading the schema exactly what states are valid — without reading any application code.

5. **`ON DELETE CASCADE` deserves a pause.** In the module, it is presented alongside other referential actions. In practice, it is one of the most commonly misused features. Spend a moment on a concrete scenario: "What happens if you accidentally delete a customer row with CASCADE on orders?" This sticks better than a theoretical warning.

---

## Common Misconceptions

1. **"Normalising always makes queries harder."**
   Learners sometimes resist normalisation because they fear complex joins. Acknowledge that joins add syntax, but explain that querying a flat, redundant table is actually *more* complex at scale — inconsistent values, duplicated rows, and bloated scans are far harder to deal with than a well-indexed join. Module 3 will demonstrate this directly.

2. **"3NF means every table should have an integer primary key."**
   Some learners apply `SERIAL PRIMARY KEY` universally. Use the `books` table (keyed by ISBN) to illustrate that natural keys are valid and often preferable when a stable, unique, business-meaningful identifier already exists. Discuss when surrogate keys (SERIAL/UUID) are the better choice.

3. **"A UNIQUE constraint is the same as a PRIMARY KEY."**
   Both enforce uniqueness, but a PRIMARY KEY additionally implies NOT NULL and can only appear once per table. A column can be UNIQUE and still allow NULLs (in PostgreSQL, multiple NULLs are permitted in a UNIQUE column). This distinction matters when modelling optional unique identifiers like national insurance numbers.

---

## Discussion Prompts

1. **The denormalisation dilemma:** "Data warehouses like BigQuery and Snowflake often store data in wide, denormalised tables rather than normalised relational schemas. Why do you think that is? What trade-offs are being made?" *(This bridges to Modules 7–8 and surfaces the tension between OLTP and OLAP design philosophies.)*

2. **Schema as contract:** "If your team's database has no foreign key constraints — which is common in some cloud data warehouses — what does that mean for data quality? What else would have to be true about your pipelines and processes to compensate?" *(This sets up Modules 9–10 on data pipelines and quality enforcement upstream.)*

---

## Notes

**PostgreSQL setup:** Confirm before the session that all learners can connect to a PostgreSQL instance. If using a cloud provider (Supabase, ElephantSQL, Neon), have a fallback instance ready to share. The lab requires no extensions beyond the standard PostgreSQL installation.

**Pacing the lab:** Part 1 (analysis of `sales_raw`) is deliberately open-ended. Some learners will rush to SQL; encourage them to write answers in plain English first. The quality of the normalisation in Part 2 depends on a thorough analysis in Part 1.

**The `book_authors` junction table:** Some learners may not see the need for this if every book in the dataset has exactly one author. Prompt them to think ahead: "What if a book has two authors? What changes?" This reinforces the principle of designing for the domain, not just the current data.

**Stretch goal pacing:** The stretch goal (discount codes) is well-suited for learners who finish early. It requires a self-referencing `ON DELETE SET NULL` or similar decision — a good challenge without being overwhelming.

**Mermaid rendering:** If the learning platform does not render Mermaid diagrams natively, learners can paste their diagrams into [mermaid.live](https://mermaid.live) to preview them. Alternatively, draw.io or Lucidchart accept similar entity-relationship notation.
