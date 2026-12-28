# Filtering Groups

Twelve discounts, and everything from 30% upwards loses money. The Finance department has read our report, and they'd like some names. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** The costly orders
>
> Hi!
>
> That table was an eye-opener! We'd like to have a word with the account managers behind our worst orders.
>
> Could you send us the orders that lost more than **1,000 dollars in total**? We need the order ID, the number of lines, the total sales and the total profit.
>
> Thanks!

We already know how to calculate the total profit of every order. That's 5,109 groups. How do we keep only the ones Finance is interested in?

## Asking too early

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's practise with a friendlier question first. Which customers have placed **13 or more orders**? We know how to count the orders of each customer, and we know how to filter. Let's put the two together.

```sql
SELECT customer_id, COUNT(*) AS orders
FROM orders
WHERE COUNT(*) >= 13
GROUP BY customer_id;
```

```text
ERROR:  aggregate functions are not allowed in WHERE
LINE 3: WHERE COUNT(*) >= 13
              ^
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

PostgreSQL won't have it. Remember the order in which a query is processed? `WHERE` is step 2 and `GROUP BY` is step 3. When PostgreSQL evaluates our `WHERE` clause, it's still looking at **individual orders**. The piles haven't been made yet, so there's nothing to count.

## The HAVING clause

We need a filter that runs **after** the groups have been made. That's what [`HAVING`](https://www.postgresql.org/docs/17/queries-table-expressions.html#QUERIES-GROUP) is for. It goes right after `GROUP BY`.

```sql
SELECT customer_id, COUNT(*) AS orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 13
ORDER BY orders DESC, customer_id;
```

```text
 customer_id | orders
-------------+--------
 EP-13915    |     17
 BP-11095    |     14
 EH-14125    |     14
 SM-20950    |     14
 BF-11170    |     13
 CK-12205    |     13
 EA-14035    |     13
 JE-15745    |     13
 NS-18640    |     13
 PG-18820    |     13
 SH-19975    |     13
 WB-21850    |     13
 XP-21865    |     13
 ZC-21910    |     13
(14 rows)
```

There they are, our fourteen most loyal customers. PostgreSQL has made a pile for each of our 800 customers, counted the orders in every pile and kept only the piles with 13 orders or more.

We met `HAVING` once before, when we were looking for orders with more than one customer ID. Now you know what it was doing!

> [!NOTE]
> Did you notice that we wrote `HAVING COUNT(*) >= 13` instead of `HAVING orders >= 13`? Our alias is created in the `SELECT` clause, and `HAVING` runs before it. Just like in `WHERE`, we need to repeat the calculation.

## WHERE and HAVING together

The two clauses don't compete with each other. They do different jobs, and we can use both in the same query. Which customers placed **7 or more orders in 2026**?

```sql
SELECT customer_id, COUNT(*) AS orders
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY customer_id
HAVING COUNT(*) >= 7
ORDER BY orders DESC, customer_id;
```

```text
 customer_id | orders
-------------+--------
 EP-13915    |      8
 MH-18115    |      8
 CV-12805    |      7
 DO-13645    |      7
 SJ-20125    |      7
(5 rows)
```

`WHERE` decides which **rows** make it onto the piles. Only the orders from 2026 get through. `HAVING` decides which **piles** we keep.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

| | `WHERE` | `HAVING` |
|---|---|---|
| What does it filter? | Individual rows | Groups |
| When does it run? | Before the groups are made | After the groups are made |
| Can it use aggregate functions? | No | Yes |

Here's our list of steps again, with `HAVING` in its place.

| Step | Clause | What happens? |
|---|---|---|
| 1 | `FROM` | PostgreSQL reads the table. |
| 2 | `WHERE` | It removes the rows we don't want. |
| 3 | `GROUP BY` | It sorts the remaining rows into groups. |
| 4 | `HAVING` | It removes the groups we don't want. |
| 5 | `SELECT` | It calculates one row for each group. |
| 6 | `ORDER BY` | It sorts the results. |
| 7 | `LIMIT` | It keeps the first few. |

> [!TIP]
> If a condition doesn't need an aggregate function, it belongs in `WHERE`. The sooner PostgreSQL gets rid of the rows we don't need, the less work it has to do.

## Not just for counting

`HAVING` works with any aggregate function. Most of our orders contain one or two lines. Which orders contain **ten or more**, and how many units were in them?

```sql
SELECT order_id,
       COUNT(*) AS lines,
       SUM(quantity) AS units
FROM order_items
GROUP BY order_id
HAVING COUNT(*) >= 10
ORDER BY lines DESC, order_id;
```

```text
    order_id    | lines | units
----------------+-------+-------
 US-2026-100111 |    14 |    52
 US-2026-157987 |    12 |    40
 US-2025-108504 |    11 |    41
 US-2025-165330 |    11 |    43
 US-2024-126977 |    10 |    40
 US-2024-131338 |    10 |    35
 US-2025-105732 |    10 |    46
(7 rows)
```

Fourteen lines in a single order! Somebody was furnishing an entire office. 😅

## Your turn!

Finance is waiting for their list. They're looking for the orders that lost more than **1,000 dollars in total**.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that groups our order items by `order_id` and keeps only the groups whose **total profit is below -1000**. Round both amounts to **two decimal places** and name your columns as follows.

| Column | Contents |
|---|---|
| `order_id` | The order ID |
| `lines` | The number of lines in the order |
| `total_sales` | The total sales of the order |
| `total_profit` | The total profit of the order |

Once you're happy with your results, save them as `reports.costly_orders` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

> [!WARNING]
> Be careful with `WHERE profit < -1000`. That would only keep the individual **lines** that lost more than 1,000 dollars, and the totals of every order would be wrong.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Check your work

```sql
SELECT COUNT(*) FROM reports.costly_orders;
```

```text
 count
-------
    24
(1 row)
```

```sql
SELECT * FROM reports.costly_orders
ORDER BY total_profit
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | lines | total_sales | total_profit
----------------+-------+-------------+--------------
 US-2025-108196 |     3 |     5016.55 |     -6892.37
 US-2026-168116 |     2 |     8167.42 |     -3825.34
 US-2023-169019 |     6 |     2656.72 |     -3791.16
 US-2026-134845 |     5 |     2613.31 |     -3424.35
 US-2026-122714 |     1 |     1889.99 |     -2929.48
(5 rows)
```

Only **24 orders** out of 5,109, and the first one lost almost 7,000 dollars on its own! It's the order that contains Row ID 6399, the biggest loss on our very first report.

If your table doesn't look right, remove it with `DROP TABLE reports.costly_orders;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We can now summarise our data by segment, by category, by discount, by customer and by order. There's one thing nobody has asked about yet. **Time**.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Is Superstore growing? Which month is our busiest? Our orders have a date, but grouping by date would give us one pile for every single day. In the next lesson, we'll learn how to make one pile per **year** and one per **month**.
