# Sorting and Limiting Results

The migration is over, and the news travels fast. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** Our biggest sales
>
> Hi!
>
> We've heard the whole workbook lives in PostgreSQL now. Congratulations! 🎉
>
> Could you send us the five biggest sales we've ever made? We only need the row ID, the order ID and the amount.
>
> Thanks!

Back in Excel, we'd have clicked on the **Sales** column and sorted it from largest to smallest. How do we ask PostgreSQL to do the same?

## Too many rows!

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's start the way we always have.

```sql
SELECT * FROM order_items;
```

Whoa! 😱 Our tables aren't tiny anymore. PostgreSQL has found **10,186 rows**, far too many to fit on your screen, so `psql` shows them one page at a time. Press `q` to return to the prompt.

When we only want a quick look at a table, we can ask for the first few rows using [`LIMIT`](https://www.postgresql.org/docs/17/queries-limit.html).

```sql
SELECT row_id, order_id, quantity, sales
FROM order_items
LIMIT 3;
```

```text
 row_id |    order_id    | quantity |  sales
--------+----------------+----------+---------
      2 | US-2023-112326 |        2 |    3.54
      3 | US-2023-112326 |        3 |  11.784
      4 | US-2023-112326 |        3 | 272.736
(3 rows)
```

Much better! But which three rows did we get? The first three PostgreSQL happened to find. Yours might even be different. Remember that SQL doesn't guarantee a particular order unless we ask for one.

## The ORDER BY clause

We've already bumped into [`ORDER BY`](https://www.postgresql.org/docs/17/queries-order.html) a few times, and we promised to come back to it. Let's sort our order items by the amount of the sale.

```sql
SELECT row_id, order_id, sales
FROM order_items
ORDER BY sales
LIMIT 5;
```

```text
 row_id |    order_id    | sales
--------+----------------+-------
   7931 | US-2026-102288 | 0.444
   7088 | US-2026-124114 | 0.556
   5075 | US-2025-168361 | 0.836
    287 | US-2023-112403 | 0.852
   1228 | US-2023-152723 | 0.876
(5 rows)
```

Hold on. A sale of **44 cents**? I don't think that's what the Sales department had in mind. 😅

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Unless we say otherwise, `ORDER BY` sorts from the smallest value to the largest. That's known as **ascending** order. To get the largest values first, we need **descending** order, which we request by adding `DESC` after the column name.

```sql
SELECT row_id, order_id, sales
FROM order_items
ORDER BY sales DESC
LIMIT 5;
```

```text
 row_id |    order_id    |   sales
--------+----------------+-----------
    227 | US-2023-145317 |  22638.48
   5895 | US-2025-118689 |  17499.95
   7256 | US-2026-140151 |  13999.96
   9172 | US-2026-127180 | 11199.968
   9518 | US-2026-166709 |  10499.97
(5 rows)
```

There they are! Our biggest sale ever is **Row ID 227**, worth more than **22,000 dollars**. Let's break down our query.

| Clause | Meaning |
|---|---|
| `SELECT row_id, order_id, sales` | Which columns do we want to retrieve? |
| `FROM order_items` | Which table do we want to retrieve them from? |
| `ORDER BY sales DESC` | How should the rows be sorted? |
| `LIMIT 5` | How many rows do we want? |

PostgreSQL sorts all 10,186 rows first and only then hands us the first five. That's why `LIMIT` always goes at the very end.

> [!NOTE]
> There's also an `ASC` keyword for ascending order. Since that's what PostgreSQL does by default, you'll rarely see it written down.

## Sorting by more than one column

Let's try something similar with our `orders` table. Which are the five most recent orders?

```sql
SELECT order_id, order_date
FROM orders
ORDER BY order_date DESC
LIMIT 5;
```

All five were placed on **30 December 2026**. Execute the query a few more times and compare your results with a colleague's. You might not get the orders in the same sequence! When several rows share the same date, PostgreSQL is free to return them in any order it likes.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

We can settle those ties by adding a second column, separated by a comma.

```sql
SELECT order_id, order_date
FROM orders
ORDER BY order_date DESC, order_id
LIMIT 5;
```

```text
    order_id    | order_date
----------------+------------
 CA-2026-143500 | 2026-12-30
 US-2026-115427 | 2026-12-30
 US-2026-126221 | 2026-12-30
 US-2026-143259 | 2026-12-30
 US-2026-156720 | 2026-12-30
(5 rows)
```

PostgreSQL sorts by `order_date` first, from the most recent to the oldest. Whenever two orders share a date, it sorts them by `order_id`. Did you notice that `DESC` only applies to the column right before it? The order IDs are still in ascending order.

> [!WARNING]
> Using `LIMIT` without `ORDER BY` is fine for a quick look at a table. If you need the **top five** of anything, always tell PostgreSQL what "top" means.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

The Finance department has read our reply to Sales, and they're curious about the other end of the list.

> **From:** Finance Department\
> **Subject:** Re: Our biggest sales
>
> Hi!
>
> Nice list! Could we have the **ten order lines that lost the most money**? We'd like the row ID, the order ID, the sales amount and the profit. Please keep a copy in the database. We'll be coming back to it.
>
> Thanks!

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 1 — Create a home for our reports

Remember how we kept our imports in a separate schema called `staging`? Let's do the same for the reports we're asked to keep.

```sql
CREATE SCHEMA reports;
```

```text
CREATE SCHEMA
```

### Step 2 — Write the query

Write a query that retrieves the `row_id`, `order_id`, `sales` and `profit` of the **ten** order items with the lowest profit. A line that lost money has a **negative** profit, so which sort order puts the biggest losses first?

### Step 3 — Save the report

Once you're happy with your ten rows, save them using `CREATE TABLE AS`, just like we did with the orders awaiting review. Type the first line, followed by your query.

```sql
CREATE TABLE reports.biggest_losses AS
```

You should see the following response.

```text
SELECT 10
```

> [!TIP]
> Not happy with your report? Remove it with [`DROP TABLE reports.biggest_losses;`](https://www.postgresql.org/docs/17/sql-droptable.html) and save it again. Be careful with this one! `DROP TABLE` deletes a table and everything in it, so we'll only use it on our own reports.

## Check your work

```sql
SELECT * FROM reports.biggest_losses ORDER BY profit;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 row_id |    order_id    |  sales   |   profit
--------+----------------+----------+------------
   6399 | US-2025-108196 | 4499.985 |  -6599.978
   9319 | US-2026-168116 |  7999.98 | -3839.9904
    822 | US-2023-169019 | 2177.584 | -3701.8928
   7442 | US-2026-134845 | 2549.985 |   -3399.98
   9846 | US-2026-122714 |  1889.99 | -2929.4845
   4038 | US-2024-147830 | 1799.994 | -2639.9912
   9558 | US-2026-131254 | 1525.188 |  -2287.782
   2109 | US-2024-116638 | 4297.644 | -1862.3124
   4571 | US-2025-130946 | 1088.792 | -1850.9464
    227 | US-2023-145317 | 22638.48 | -1811.0784
(10 rows)
```

Take a look at the last row. Recognise that row ID? Our **biggest sale ever** is also one of our **ten biggest losses**! 😱

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

How can a sale of more than 22,000 dollars lose money? Was it a huge discount? And how many other order lines are both **large** and **unprofitable**?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

So far, our `WHERE` clauses have checked one condition at a time. In the next lesson, we'll learn how to combine several of them.
