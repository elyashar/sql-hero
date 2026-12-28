# Counting Rows

The year-end review went well. A little too well. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Management\
> **Subject:** The opening slide
>
> Hi!
>
> Your two lists were a hit! The board meets next week, and we'd like to open our presentation with a couple of numbers.
>
> How many orders did we receive in 2026? And how many customers placed them?
>
> Thanks!

Until now, every answer we've sent has been a **list of rows**. This time, nobody wants a list. They want a **number**.

## One number instead of many rows

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We've been using `COUNT(*)` since the migration to check our work. Let's count our orders one more time.

```sql
SELECT COUNT(*) FROM orders;
```

```text
 count
-------
  5109
(1 row)
```

Our `orders` table contains 5,109 rows, yet PostgreSQL has returned only **one**. That's because `COUNT` is an [aggregate function](https://www.postgresql.org/docs/17/functions-aggregate.html). A function like `ROUND` works on one row at a time. An aggregate function takes a whole pile of rows and **summarises** them into a single value.

## Counting some of the rows

Management only asked about 2026. An aggregate function summarises whatever is left **after** the `WHERE` clause has done its job, so we can keep using everything we learned in the previous section.

```sql
SELECT COUNT(*)
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-12-31';
```

```text
 count
-------
  1722
(1 row)
```

We received **1,722 orders** in 2026. PostgreSQL has named the column `count`, which won't look great on a slide. Let's give it a proper name using `AS`.

```sql
SELECT COUNT(*) AS orders
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-12-31';
```

```text
 orders
--------
   1722
(1 row)
```

## What does the asterisk mean?

In `SELECT *`, the asterisk stands for **every column**. In `COUNT(*)`, it means **count the rows**, whatever they contain. We can also write the name of a column between the parentheses.

```sql
SELECT COUNT(*) AS orders,
       COUNT(ship_date) AS shipped
FROM orders;
```

```text
 orders | shipped
--------+---------
   5109 |    5109
(1 row)
```

The same number twice. `COUNT(ship_date)` counts the rows where `ship_date` **has a value**. Every one of our orders has been shipped, so nothing was left out.

> [!NOTE]
> Aggregate functions ignore `NULL`. If five of our orders were still waiting in the warehouse, their `ship_date` would be `NULL`. `COUNT(*)` would still return 5,109, while `COUNT(ship_date)` would return 5,104.

## Counting different values

Now for Management's second question. How many customers placed those 1,722 orders? Every order has a `customer_id`, so let's count them.

```sql
SELECT COUNT(customer_id) AS customers
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-12-31';
```

```text
 customers
-----------
      1722
(1 row)
```

Hold on. 1,722 orders **and** 1,722 customers? That would mean nobody came back for a second order all year. 😅

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We've counted the rows that have a customer ID, and they all do. A customer who placed eight orders has been counted eight times.

Remember `DISTINCT`? We used it during the migration to remove repeated customers from our results. We can also use it inside `COUNT`.

```sql
SELECT COUNT(DISTINCT customer_id) AS customers
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-12-31';
```

```text
 customers
-----------
       700
(1 row)
```

That's more like it! Our 1,722 orders were placed by **700 different customers**.

| Expression | What does it count? |
|---|---|
| `COUNT(*)` | Every row |
| `COUNT(customer_id)` | The rows where `customer_id` isn't `NULL` |
| `COUNT(DISTINCT customer_id)` | The different values in `customer_id` |

## Several numbers in one query

We don't need a separate query for each number. We can ask for both at once, separated by a comma.

```sql
SELECT COUNT(*) AS orders,
       COUNT(DISTINCT customer_id) AS customers
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-12-31';
```

```text
 orders | customers
--------+-----------
   1722 |       700
(1 row)
```

One row, two numbers, and the opening slide is ready. 🎉

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## Something doesn't add up

While we're counting customers, let's try one more thing. How many customers do we have in our `customers` table?

```sql
SELECT COUNT(*) AS customers FROM customers;
```

```text
 customers
-----------
       804
(1 row)
```

And how many different customers have **ever** placed an order?

```sql
SELECT COUNT(DISTINCT customer_id) AS customers FROM orders;
```

```text
 customers
-----------
       800
(1 row)
```

We have **804 customers**, but only **800** of them appear in our orders. Four customers have never bought anything! Who are they?

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

We can't tell yet. Their names live in one table and the orders in another, and so far we've only asked questions about one table at a time. Keep those four in mind. We'll track them down soon.

## Your turn!

Management has already replied.

> **From:** Management\
> **Subject:** Re: The opening slide
>
> Perfect!
>
> The last three months of the year are always our busiest. Could we have the same two numbers for **October, November and December 2026**?
>
> Please call them `orders` and `customers`, and keep them with our other reports.
>
> Thanks!

Write a query that returns **one row** with both numbers. Once you're happy with it, save the result as `reports.last_quarter_2026` using `CREATE TABLE AS`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.last_quarter_2026;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 orders | customers
--------+-----------
    649 |       444
(1 row)
```

More than a third of the year's orders arrived in its last three months! If your numbers are different, remove the table with `DROP TABLE reports.last_quarter_2026;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We know **how many** orders we received. It won't be long before somebody asks **how much** money they brought in.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Counting rows won't be enough for that. In the next lesson, we'll learn how to add up a column, calculate an average and find the smallest and the largest values.
