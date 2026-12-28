# Measuring Returns

Somebody else has been waiting for us to learn about joins. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Customer Service\
> **Subject:** Are returns getting worse?
>
> Hi!
>
> It feels as if we're handling more returns every year, but nobody here has the figures.
>
> What percentage of our orders come back? Has it changed over the years? And does it depend on the **segment** of the customer?
>
> Thanks!

Our `returns` table is the smallest one we've got. It has a single column, the ID of each order that came back. That's all we need.

## Returned or not?

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

An order has **zero or one** record in `returns`. If we used a plain `JOIN`, we'd only see the orders that came back. We'd like to see all of them, so this is a job for `LEFT JOIN`.

Let's look at the orders of one of our customers, Brosina Hoffman. We'll need a plain `JOIN` to find her by name and a `LEFT JOIN` to see which of her orders were returned.

```sql
SELECT o.order_id, o.order_date, r.order_id AS returned_order
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
LEFT JOIN returns AS r ON o.order_id = r.order_id
WHERE c.name = 'Brosina Hoffman'
ORDER BY o.order_date;
```

```text
    order_id    | order_date | returned_order
----------------+------------+----------------
 US-2023-115812 | 2023-06-09 |
 US-2023-140914 | 2023-11-11 |
 US-2024-130491 | 2024-02-08 |
 US-2024-149300 | 2024-11-22 |
 US-2025-112123 | 2025-03-03 | US-2025-112123
 US-2026-127306 | 2026-01-14 | US-2026-127306
 US-2026-112865 | 2026-05-18 | US-2026-112865
 US-2026-135587 | 2026-12-07 |
(8 rows)
```

Eight orders, and three of them came back. Where the last column is empty, the order has no record in `returns`.

Notice that we've used **both kinds of join** in the same query. Every order has a customer, so a plain `JOIN` is fine there. Not every order has a return, so that one has to be a `LEFT JOIN`.

## Counting both at once

In the previous lesson, we discovered that `COUNT(*)` counts every row while `COUNT` with a column skips the `NULL`s. That's exactly what we need here.

```sql
SELECT COUNT(*) AS orders,
       COUNT(r.order_id) AS returned
FROM orders AS o
LEFT JOIN returns AS r ON o.order_id = r.order_id;
```

```text
 orders | returned
--------+----------
   5109 |      296
(1 row)
```

All of our orders in the first column, and only the returned ones in the second.

## A rate that's always zero

Customer Service asked for a **percentage**. That's the number of returned orders divided by the number of orders. Let's divide!

```sql
SELECT COUNT(r.order_id) / COUNT(*) AS return_rate
FROM orders AS o
LEFT JOIN returns AS r ON o.order_id = r.order_id;
```

```text
 return_rate
-------------
           0
(1 row)
```

Zero? We've just counted 296 returns! 😱

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

There's no error message this time, which makes it even worse. Do you remember what happened when we divided `5 / 2`? PostgreSQL answered `2`, because both numbers were integers. A count is always an integer, so 296 divided by 5,109 is 0 with the decimals thrown away.

The cure is the same as back then. We need a number with decimals somewhere in our calculation. Since we want a percentage, we'll multiply by `100.0` **before** dividing.

```sql
SELECT ROUND(100.0 * COUNT(r.order_id) / COUNT(*), 1) AS return_rate
FROM orders AS o
LEFT JOIN returns AS r ON o.order_id = r.order_id;
```

```text
 return_rate
-------------
         5.8
(1 row)
```

Almost 6% of our orders come back. We've rounded the result to one decimal place, which is plenty for a percentage.

> [!WARNING]
> Write `100.0`, not `100`. With `100`, every number in our calculation would still be an integer, and PostgreSQL would throw the decimals away again.

## Has it changed over the years?

We've got a calculation that works for the whole table. Thanks to `GROUP BY`, it'll work for each year just as well.

```sql
SELECT EXTRACT(YEAR FROM o.order_date) AS year,
       COUNT(*) AS orders,
       COUNT(r.order_id) AS returned,
       ROUND(100.0 * COUNT(r.order_id) / COUNT(*), 1) AS return_rate
FROM orders AS o
LEFT JOIN returns AS r ON o.order_id = r.order_id
GROUP BY EXTRACT(YEAR FROM o.order_date)
ORDER BY year;
```

```text
 year | orders | returned | return_rate
------+--------+----------+-------------
 2023 |    995 |       53 |         5.3
 2024 |   1053 |       61 |         5.8
 2025 |   1339 |       77 |         5.8
 2026 |   1722 |      105 |         6.1
(4 rows)
```

Customer Service was right about one thing. They're handling twice as many returns as in 2023. But we're also selling a lot more, and the **rate** has only crept up from 5.3% to 6.1%.

## How much money came back?

When we only care about the orders that **were** returned, a plain `JOIN` does the filtering for us. An order without a return finds no match and stays out of our results.

```sql
SELECT COUNT(DISTINCT r.order_id) AS returned_orders,
       COUNT(*) AS lines,
       ROUND(SUM(i.sales), 2) AS sales
FROM returns AS r
JOIN order_items AS i ON r.order_id = i.order_id;
```

```text
 returned_orders | lines |   sales
-----------------+-------+-----------
             296 |   800 | 180504.28
(1 row)
```

Those 296 orders contained 800 lines worth more than 180,000 dollars.

> [!NOTE]
> Remember what we said when we created the `returns` table? The workbook tells us **which orders** came back. It doesn't tell us which products were inside the parcel or how much money was refunded, so this figure is the value of the returned orders as a whole.

## Your turn!

Customer Service has one question left. Does the return rate depend on the segment?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that returns one row for each **segment**. Round the return rate to **one decimal place** and name your columns as follows.

| Column | Contents |
|---|---|
| `segment` | The segment |
| `orders` | The number of orders placed by customers of that segment |
| `returned` | How many of those orders were returned |
| `return_rate` | The percentage of those orders that were returned |

You'll need three tables and both kinds of join. Once you're happy with your results, save them as `reports.returns_by_segment` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.returns_by_segment ORDER BY segment;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
   segment   | orders | returned | return_rate
-------------+--------+----------+-------------
 Consumer    |   2626 |      154 |         5.9
 Corporate   |   1552 |       93 |         6.0
 Home Office |    931 |       49 |         5.3
(3 rows)
```

No big differences here. Whoever the customer is, between 5% and 6% of our orders come back.

Did you get 296 orders in total instead of 5,109? Then you've used a plain `JOIN` for your returns. And if your return rate is 0, have another look at your division.

If your table doesn't look right, remove it with `DROP TABLE reports.returns_by_segment;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We can put names next to our IDs, travel across four tables, summarise what we find along the way and even look for things that aren't there.

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

So far, we've practised those one at a time. In the next lesson, the board is back with two decisions and two reports to go with them. You'll be writing the SQL yourself!
