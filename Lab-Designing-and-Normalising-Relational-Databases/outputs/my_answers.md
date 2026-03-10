# My Answers — Lab: Designing and Normalising Relational Databases

**Name:**
**Date:**

---

## Part 1: Analysing the Unnormalised Data

**Question 1 — Data redundancies identified in `sales_raw`:**

*(Write your answer here)*

---

**Question 2 — Anomalies caused by each redundancy:**

*(Write your answer here)*

---

**Question 3 — Transitive dependencies:**

*(Write your answer here)*

---

## Part 2: Designing the Normalised Schema

**Question 4 — Row count after migration:**

```sql
-- Paste your query and result here
```

*(Explain any discrepancy here)*

---

**Question 5 — Full sale details query (joins across normalised schema):**

```sql
-- Paste your query here
```

**Sample output (first 5 rows):**

*(Paste query results here)*

---

## Part 3: Documentation and Reflection

**ER Diagram:**

```mermaid
erDiagram
    %% Paste your completed ER diagram here
```

---

**Question 6 — Constraint test error messages:**

| Test | Error Message Received |
|------|------------------------|
| UNIQUE violation (customers.email) | |
| CHECK violation (sales.quantity = 0) | |
| FOREIGN KEY violation (non-existent customer) | |
| NOT NULL violation (books.title = NULL) | |

---

**Question 7 — Constraints you couldn't add and trade-offs:**

*(Write your answer here)*
