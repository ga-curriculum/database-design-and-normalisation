# Lab Answers: Designing and Normalizing Relational Databases

**Name:**
**Date:**
**Module:** 2 — Database Design and Normalization

---

## Task 1 — Inspect the Raw Data

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 2 — Count Customer Record Occurrences

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 3 — Measure the Update Anomaly Risk

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 4 — Extract Distinct Lookup Values

**Query (genres):**

```sql
-- paste your query here
```

**Query (authors):**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 5 — Inspect the Normalized Schema

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 6 — Join Books with Authors and Genre

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 7 — Find the Top 5 Customers by Total Spend

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 8 — Identify Co-Authored Books

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 9 — Daily Sales Summary

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

---

## Task 10 — Reflection Query (open-ended)

**Business question I'm answering:**

>

**Query:**

```sql
-- paste your query here
```

**Output / Result:**

```
-- paste your results here
```

**What does this tell you about the business?**

>

---

## Part 2 — Comparing Relational and Document Models

Review the file `data/bookshop_mongodb.json`. It shows the same bookshop sales data represented as MongoDB documents rather than normalized relational tables.

**1. The last document in the JSON file has several extra fields that don't exist in the SQL schema (`loyalty_tier`, `preferences`, `edition`, `tags`, `gift_wrap`, `notes`). What does this tell you about how document databases handle schema flexibility? What are the trade-offs of storing data this way?**

> Your answer:

**2. In the MongoDB format, customer information (name, email, city) is embedded directly inside each sale document. In the SQL schema, it lives in a separate `customers` table. If a customer changes their email address, what would need to happen in each system? Which approach is easier to keep consistent?**

> Your answer:

**3. The book "Good Omens" in `sale_009` includes an `authors` array with two names. How does MongoDB handle multiple authors differently from the SQL `book_authors` junction table? What are the advantages and disadvantages of each approach?**

> Your answer:

---

## AI Reflection

Use an AI assistant of your choice and paste in your unnormalized `sales_raw` table definition from this lab, then ask:

> *"Here is an unnormalized sales table: [paste your CREATE TABLE sales_raw definition]. Normalize it to Third Normal Form (3NF). Show me the normalized table structure with all tables, primary keys, and foreign keys. Explain each normalization step you took."*

**Compare the AI's normalized schema to the one you created in this lab. What did it get right?**

> Your answer:

**What normalization violations did the AI miss or introduce? (Check: are there any transitive dependencies in the AI's output? Any missing junction tables?)**

> Your answer:

**What does this exercise tell you about using AI for schema design versus understanding normalization yourself?**

> Your answer:

---

## Final Reflection

**One thing that clicked for you in this lab:**

>

**One thing you are still unsure about:**

>

**One question you want to bring to the next class:**

>
