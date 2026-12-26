# Calculating with Columns

Do you remember our very first queries? Before we'd created a single table, we used `SELECT` as a calculator to work out the price of three office chairs. Now we've got more than ten thousand real sales to play with!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

Our `order_items` table stores the **total amount** of each sale and the **number of units** sold. It doesn't tell us how much the customer paid for each unit. Do we need a new column for that?

## Calculating a new column

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's go back to where it all started. Here are the three items in Phillina's first order, along with a column that doesn't exist in our table.

```sql
SELECT row_id, quantity, sales,
       sales / quantity AS unit_price
FROM order_items
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

```text
 row_id | quantity |  sales  |     unit_price
--------+----------+---------+---------------------
      2 |        2 |    3.54 |  1.7700000000000000
      3 |        3 |  11.784 |  3.9280000000000000
      4 |        3 | 272.736 | 90.9120000000000000
(3 rows)
```

PostgreSQL has divided `sales` by `quantity` **for each row** and shown us the result under the name we chose with `AS`. Nothing has changed in our table. The calculation only exists in our results.

We can use the same [arithmetic operators](https://www.postgresql.org/docs/17/functions-math.html) we'd use on a calculator.

| Operator | Meaning |
|---|---|
| `+` | Addition |
| `-` | Subtraction |
| `*` | Multiplication |
| `/` | Division |

## Rounding the results

Sixteen decimal places is a bit much for a price. 😅 The `ROUND` function takes a number and the number of decimal places we'd like to keep.

```sql
SELECT row_id, quantity, sales,
       ROUND(sales / quantity, 2) AS unit_price
FROM order_items
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

```text
 row_id | quantity |  sales  | unit_price
--------+----------+---------+------------
      2 |        2 |    3.54 |       1.77
      3 |        3 |  11.784 |       3.93
      4 |        3 | 272.736 |      90.91
(3 rows)
```

Much better! Phillina paid **1.77 dollars** for each of her binding combs.

> [!WARNING]
> Remember what happened when we divided `5 / 2`? PostgreSQL returned `2` because both numbers were integers. Our `sales` column is `NUMERIC`, so we're safe here. If you ever divide `quantity` by another whole number, write `quantity / 2.0` to keep the decimals.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Sorting by a calculation

Which order lines have the highest price per unit? We already know we can use an alias in `ORDER BY`.

```sql
SELECT row_id, quantity, sales,
       ROUND(sales / quantity, 2) AS unit_price
FROM order_items
ORDER BY unit_price DESC, row_id
LIMIT 5;
```

```text
 row_id | quantity |   sales   | unit_price
--------+----------+-----------+------------
    227 |        6 |  22638.48 |    3773.08
   5895 |        5 |  17499.95 |    3499.99
   7256 |        4 |  13999.96 |    3499.99
   9518 |        3 |  10499.97 |    3499.99
   9172 |        4 | 11199.968 |    2799.99
(5 rows)
```

Our old friend **Row ID 227** again! Each of those six units cost the customer more than 3,700 dollars, and that's **after** a 50% discount.

## Filtering by a calculation

Let's retrieve only the lines where a single unit cost more than 3,000 dollars. We've got an alias, so why not use it?

```sql
SELECT row_id, quantity, sales,
       ROUND(sales / quantity, 2) AS unit_price
FROM order_items
WHERE unit_price > 3000;
```

```text
ERROR:  column "unit_price" does not exist
LINE 4: WHERE unit_price > 3000;
              ^
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

It worked in `ORDER BY`. Why not here? PostgreSQL doesn't process a query in the order we write it. It **filters** the rows first, then calculates the columns we've asked for and sorts the results at the very end.

| Step | Clause | Can it see our alias? |
|---|---|---|
| 1 | `FROM` | No |
| 2 | `WHERE` | No |
| 3 | `SELECT` | This is where it's created |
| 4 | `ORDER BY` | Yes |
| 5 | `LIMIT` | Yes |

When PostgreSQL evaluates the `WHERE` clause, `unit_price` doesn't exist yet. We need to repeat the calculation.

```sql
SELECT row_id, quantity, sales,
       ROUND(sales / quantity, 2) AS unit_price
FROM order_items
WHERE sales / quantity > 3000
ORDER BY unit_price DESC, row_id;
```

```text
 row_id | quantity |  sales   | unit_price
--------+----------+----------+------------
    227 |        6 | 22638.48 |    3773.08
   5895 |        5 | 17499.95 |    3499.99
   7256 |        4 | 13999.96 |    3499.99
   9518 |        3 | 10499.97 |    3499.99
(4 rows)
```

## How much of each sale do we keep?

The Finance department doesn't just look at profits. They look at **profit margins**, which tell us what percentage of a sale Superstore gets to keep. We calculate a margin by dividing the profit by the sales amount and multiplying the result by 100.

```sql
SELECT row_id, sales, profit,
       ROUND(profit / sales * 100, 1) AS margin
FROM order_items
WHERE row_id = 227;
```

```text
 row_id |  sales   |   profit   | margin
--------+----------+------------+--------
    227 | 22638.48 | -1811.0784 |   -8.0
(1 row)
```

A margin of **-8%**. For every 100 dollars the customer paid, Superstore lost 8. Not great, but is it our worst?

## Your turn!

You guessed it.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** Our worst margins
>
> Hi!
>
> Could you find the order lines worth **1,000 dollars or more** with a margin **below -50%**? We need the row ID, the sales amount, the profit and the margin, rounded to **one decimal place**.
>
> Please call the last column `margin` and save the list with our other reports.
>
> Thanks!

Write the query and check your results. Then save them as `reports.worst_margins` using `CREATE TABLE AS`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

> [!TIP]
> You'll need the margin twice. Once in your `SELECT` clause, with its alias, and once in your `WHERE` clause, without it.

## Check your work

```sql
SELECT COUNT(*) FROM reports.worst_margins;
```

```text
 count
-------
    20
(1 row)
```

```sql
SELECT * FROM reports.worst_margins
ORDER BY margin, row_id
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 row_id |  sales   |   profit   | margin
--------+----------+------------+--------
    822 | 2177.584 | -3701.8928 | -170.0
   4571 | 1088.792 | -1850.9464 | -170.0
   9846 |  1889.99 | -2929.4845 | -155.0
   9558 | 1525.188 |  -2287.782 | -150.0
   4038 | 1799.994 | -2639.9912 | -146.7
(5 rows)
```

A margin of **-170%**! 😱 On those two sales, Superstore lost 170 dollars for every 100 it received. Row 227 doesn't look so bad anymore. If your table doesn't look right, remove it with `DROP TABLE reports.worst_margins;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We can now sort our results, keep the first few, combine conditions, work with dates, search through text and calculate new columns. That's quite a toolbox!

So far, we've used one tool at a time. In the next lesson, Superstore's management has an assignment that will need most of them at once. This time, you'll be writing the SQL yourself!
