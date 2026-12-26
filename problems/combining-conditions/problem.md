# Combining Conditions

Our biggest sale ever lost money. Before we tell anyone, let's take a closer look at **Row ID 227**.

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
SELECT row_id, quantity, sales, discount, profit
FROM order_items
WHERE row_id = 227;
```

```text
 row_id | quantity |  sales   | discount |   profit
--------+----------+----------+----------+------------
    227 |        6 | 22638.48 |      0.5 | -1811.0784
(1 row)
```

A discount of `0.5`. That's **50% off**! 😱 Someone sold six units at half price, and it cost Superstore more than 1,800 dollars.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Is this a one-off, or do we have a habit of giving money away? To find out, we'll need to ask more precise questions.

## Comparing values

So far, most of our `WHERE` clauses have checked whether two values are equal. PostgreSQL understands several other [comparison operators](https://www.postgresql.org/docs/17/functions-comparison.html).

| Operator | Meaning |
|---|---|
| `=` | Equal to |
| `<>` | Not equal to |
| `>` | Greater than |
| `<` | Less than |
| `>=` | Greater than or equal to |
| `<=` | Less than or equal to |

Let's retrieve every order line worth more than 10,000 dollars.

```sql
SELECT row_id, quantity, sales, discount, profit
FROM order_items
WHERE sales > 10000
ORDER BY sales DESC;
```

```text
 row_id | quantity |   sales   | discount |   profit
--------+----------+-----------+----------+------------
    227 |        6 |  22638.48 |      0.5 | -1811.0784
   5895 |        5 |  17499.95 |        0 |   8399.976
   7256 |        4 |  13999.96 |        0 |  6719.9808
   9172 |        4 | 11199.968 |      0.2 |  3919.9888
   9518 |        3 |  10499.97 |        0 |  5039.9856
(5 rows)
```

Only five lines, and four of them made a healthy profit. Did you notice that we wrote `10000` without quotes or a thousands separator? Numbers don't need single quotes. Text does.

## When both conditions must be true

Row 227 is both **large** and **unprofitable**. To find other lines like it, we need to check two conditions at once. That's the job of [`AND`](https://www.postgresql.org/docs/17/functions-logical.html).

```sql
SELECT row_id, quantity, sales, discount, profit
FROM order_items
WHERE sales > 5000 AND profit < 0
ORDER BY row_id;
```

```text
 row_id | quantity |  sales   | discount |   profit
--------+----------+----------+----------+------------
    227 |        6 | 22638.48 |      0.5 | -1811.0784
   1064 |        8 | 8159.952 |      0.4 |  -1359.992
   9319 |        4 |  7999.98 |      0.5 | -3839.9904
(3 rows)
```

A row is only included if **both** conditions are true. Look at the `discount` column. Are you starting to see a pattern?

## When either condition will do

What if we wanted the lines with either a huge sale **or** a huge loss? With `OR`, a row is included if **at least one** of the conditions is true.

```sql
SELECT row_id, sales, profit
FROM order_items
WHERE sales > 15000 OR profit < -3000
ORDER BY row_id;
```

```text
 row_id |  sales   |   profit
--------+----------+------------
    227 | 22638.48 | -1811.0784
    822 | 2177.584 | -3701.8928
   5895 | 17499.95 |   8399.976
   6399 | 4499.985 |  -6599.978
   7442 | 2549.985 |   -3399.98
   9319 |  7999.98 | -3839.9904
(6 rows)
```

Rows 227 and 5895 are here because of their sales. The other four got in through their losses.

## Mixing AND and OR

Now for a trickier question. How many of our **large sales** (5,000 dollars or more) were either **heavily discounted** (40% or more) or **lost money**? Let's count them.

```sql
SELECT COUNT(*)
FROM order_items
WHERE sales >= 5000 AND discount >= 0.4 OR profit < 0;
```

```text
 count
-------
  1902
(1 row)
```

Wait a minute! We only have **20 order lines** worth 5,000 dollars or more. How can 1,902 of them match? 🤔

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Remember how multiplication comes before addition in arithmetic? Something similar happens here. PostgreSQL evaluates `AND` **before** `OR`, so it understood our question like this.

- Large sales with a heavy discount…
- …**or** any line that lost money, no matter how small.

Just like in arithmetic, we can use **parentheses** to say what we actually mean.

```sql
SELECT row_id, sales, discount, profit
FROM order_items
WHERE sales >= 5000 AND (discount >= 0.4 OR profit < 0)
ORDER BY row_id;
```

```text
 row_id |  sales   | discount |   profit
--------+----------+----------+------------
    227 | 22638.48 |      0.5 | -1811.0784
   1064 | 8159.952 |      0.4 |  -1359.992
   4846 | 8399.976 |      0.4 |  1119.9968
   9319 |  7999.98 |      0.5 | -3839.9904
(4 rows)
```

That's more like it! Four rows instead of 1,902.

> [!WARNING]
> Whenever you combine `AND` and `OR` in the same `WHERE` clause, use parentheses. PostgreSQL won't complain if you forget them. It will simply answer a different question.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

> [!NOTE]
> There's a third logical operator. `NOT` turns a condition around, so `NOT (discount = 0)` means the same as `discount <> 0`. We've already met it in `NOT IN` and `IS NOT NULL`.

## Does full price ever lose money?

Every loss we've seen so far involved a discount. Let's test that idea on all 10,186 lines.

```sql
SELECT COUNT(*)
FROM order_items
WHERE discount = 0 AND profit < 0;
```

```text
 count
-------
     0
(1 row)
```

Not a single one! Whenever Superstore sold something at full price, it made money. The Finance department will want to hear about this.

## Your turn!

Speaking of Finance…

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** Bulk orders
>
> Hi!
>
> We're reviewing our bulk orders. Could you find every order line with **12 or more units** that either had a **discount of 70% or more** or **lost money**? We need the row ID, the order ID, the quantity, the discount and the profit.
>
> Please save it with the other report.
>
> Thanks!

Write the query and check your results. Then save them as `reports.risky_bulk_orders` using `CREATE TABLE AS`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

> [!TIP]
> If you get more than a thousand rows, have another look at your parentheses! And if you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.risky_bulk_orders ORDER BY row_id;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 row_id |    order_id    | quantity | discount |   profit
--------+----------------+----------+----------+------------
   2109 | US-2024-116638 |       13 |      0.4 | -1862.3124
   3035 | US-2024-146563 |       14 |      0.2 |   -135.765
   3682 | US-2024-129525 |       13 |      0.7 |   -116.844
   6823 | US-2026-151750 |       14 |      0.8 |   -22.6842
   7322 | US-2026-114524 |       13 |      0.8 |   -22.8956
   9057 | US-2026-152702 |       14 |      0.3 |    -18.186
   9397 | US-2026-155425 |       14 |      0.7 |    -25.592
   9688 | US-2026-110576 |       12 |      0.4 |   -619.596
(8 rows)
```

Eight bulk orders, and every single one lost money. If your table doesn't look right, remove it with `DROP TABLE reports.risky_bulk_orders;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Five of those eight orders were placed in **2026**. How do we know? At the moment, only because the year happens to be part of the order ID! What if someone asked us for all the orders placed in **December 2026**, or the ones that took more than a week to ship?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next lesson, we'll learn how to work with ranges and dates.
