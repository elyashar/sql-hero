# Grouping by Dates

The board meeting is getting closer, and Management has one more slide in mind. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Management\
> **Subject:** Are we growing?
>
> Hi!
>
> The board always asks the same question. Is Superstore growing?
>
> Could you tell us how many orders we received **each year**? And while you're at it, which **month** of 2026 was our busiest?
>
> Thanks!

Every order has a date, and we know how to group. This should be easy. Right?

## Too many piles

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's group our orders by their date and take a look at our busiest days.

```sql
SELECT order_date, COUNT(*) AS orders
FROM orders
GROUP BY order_date
ORDER BY orders DESC, order_date
LIMIT 3;
```

```text
 order_date | orders
------------+--------
 2025-09-05 |     19
 2026-12-02 |     19
 2026-09-04 |     16
(3 rows)
```

Nineteen orders in a single day. Good to know! But how many piles has PostgreSQL made?

```sql
SELECT COUNT(DISTINCT order_date) AS days FROM orders;
```

```text
 days
------
 1242
(1 row)
```

**1,242 piles**, one for every day on which we received an order. Management asked for four numbers, not for 1,242. 😅

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

`GROUP BY` puts two rows on the same pile only when their values are **identical**. For PostgreSQL, 3 March 2026 and 4 March 2026 have nothing in common. We need a way to look at the **year** of a date and ignore the rest.

## Taking a date apart

The [`EXTRACT`](https://www.postgresql.org/docs/17/functions-datetime.html#FUNCTIONS-DATETIME-EXTRACT) function pulls one part out of a date. Let's try it on Phillina's first order.

```sql
SELECT order_date,
       EXTRACT(YEAR FROM order_date) AS year,
       EXTRACT(MONTH FROM order_date) AS month,
       EXTRACT(DAY FROM order_date) AS day
FROM orders
WHERE order_id = 'US-2023-112326';
```

```text
 order_date | year | month | day
------------+------+-------+-----
 2023-01-04 | 2023 |     1 |   4
(1 row)
```

One date, three numbers. `EXTRACT` reads almost like English. We tell it which part we want and which column to take it **from**.

| Part | What do we get? |
|---|---|
| `YEAR` | The year |
| `QUARTER` | The quarter of the year, from 1 to 4 |
| `MONTH` | The month, from 1 to 12 |
| `DAY` | The day of the month |

## One pile per year

Until now, we've always grouped by a column. We can also group by a **calculation**.

```sql
SELECT EXTRACT(YEAR FROM order_date) AS year,
       COUNT(*) AS orders
FROM orders
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY year;
```

```text
 year | orders
------+--------
 2023 |    995
 2024 |   1053
 2025 |   1339
 2026 |   1722
(4 rows)
```

Four piles, and each one is bigger than the last. **Superstore is growing!** 🎉

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

> [!NOTE]
> Typing the same calculation twice gets tedious. PostgreSQL lets us use our alias instead and write `GROUP BY year`. That's a courtesy, and not every database engine offers it. `WHERE` and `HAVING` still need the full calculation.

## Several summaries per year

We can ask for as many aggregate functions as we like. Let's add the number of customers who placed those orders and the average number of days we took to ship them.

```sql
SELECT EXTRACT(YEAR FROM order_date) AS year,
       COUNT(*) AS orders,
       COUNT(DISTINCT customer_id) AS customers,
       ROUND(AVG(ship_date - order_date), 2) AS average_days
FROM orders
GROUP BY year
ORDER BY year;
```

```text
 year | orders | customers | average_days
------+--------+-----------+--------------
 2023 |    995 |       605 |         4.01
 2024 |   1053 |       577 |         3.99
 2025 |   1339 |       649 |         3.93
 2026 |   1722 |       700 |         3.94
(4 rows)
```

In four years, our orders have grown by more than 70%, and Logistics still ships them in about **four days**. Somebody deserves a raise!

## Year and month

Which were the busiest months in our history? Let's group by the year **and** the month.

```sql
SELECT EXTRACT(YEAR FROM order_date) AS year,
       EXTRACT(MONTH FROM order_date) AS month,
       COUNT(*) AS orders
FROM orders
GROUP BY year, month
ORDER BY orders DESC
LIMIT 5;
```

```text
 year | month | orders
------+-------+--------
 2026 |    11 |    262
 2026 |    12 |    236
 2026 |     9 |    231
 2025 |     9 |    195
 2025 |    12 |    185
(5 rows)
```

Our three busiest months ever were all in 2026, and September, November and December take every place on the list.

> [!WARNING]
> If we grouped by `month` alone, PostgreSQL would put January 2023, January 2024, January 2025 and January 2026 on the **same pile**. When you group by month, either group by the year too or keep a single year using `WHERE`.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

We've answered Management's first question. Their second one is all yours. They'd like to see **every month of 2026**, not just the busiest.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that returns one row for each month of **2026**, with the number of orders we received and the number of different customers who placed them. Name your columns as follows.

| Column | Contents |
|---|---|
| `month` | The month, from 1 to 12 |
| `orders` | The number of orders placed that month |
| `customers` | The number of different customers who placed them |

Once you're happy with your results, save them as `reports.orders_by_month_2026` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.orders_by_month_2026 ORDER BY month;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 month | orders | customers
-------+--------+-----------
     1 |     71 |        69
     2 |     53 |        53
     3 |    120 |       117
     4 |    117 |       110
     5 |    121 |       115
     6 |    134 |       119
     7 |    112 |       103
     8 |    114 |       105
     9 |    231 |       199
    10 |    151 |       138
    11 |    262 |       217
    12 |    236 |       202
(12 rows)
```

**November** was our busiest month, with 262 orders. February was the quietest, with only 53. Did you get 324 rows instead of 12? Then you've grouped by the date instead of the month.

If your table doesn't look right, remove it with `DROP TABLE reports.orders_by_month_2026;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We can count, add up, calculate averages, group our rows, filter our groups and take dates apart. That's everything we need to summarise a table.

So far, we've practised each of those one at a time. In the next lesson, the board has an assignment that will need most of them at once. This time, you'll be writing the SQL yourself!
