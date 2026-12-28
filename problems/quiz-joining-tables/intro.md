# Quiz: Joining Tables

We've put names on the board's slides, found out what was inside our most expensive order, discovered that tables lose money and closed the case of the four missing customers. Not bad at all! 😅

<p align="center"><img src="../../assets/quiz-cat.png" width="240" alt="The SQL Hero cat fills in a quiz, sweating with its tongue out in concentration."></p>

Imagine our database contained only the following rows. Use them as the starting point for each question.

**customers**

| customer_id | name |
|---|---|
| C1 | Ana |
| C2 | Ben |
| C3 | Cleo |

**orders**

| order_id | customer_id | order_date |
|---|---|---|
| O1 | C1 | 2025-03-01 |
| O2 | C1 | 2026-05-10 |
| O3 | C2 | 2025-11-20 |

**order_items**

| row_id | order_id | sales |
|---:|---|---:|
| 1 | O1 | 100 |
| 2 | O1 | 50 |
| 3 | O2 | 30 |
| 4 | O3 | 20 |

**returns**

| order_id |
|---|
| O2 |
