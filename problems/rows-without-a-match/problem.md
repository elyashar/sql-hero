# Rows Without a Match

No email this morning. Just an old case that's been sitting on our desk for far too long. 🔍

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

When we learned to count, we noticed something odd. Our `customers` table contains **804 customers**, but only **800** of them appear in our orders. We promised we'd track down the other four. Today's the day!

## Where did they go?

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We know how to put a name next to every order. So let's join both tables and count the customers in the result.

```sql
SELECT COUNT(DISTINCT c.customer_id) AS customers
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id;
```

```text
 customers
-----------
       800
(1 row)
```

800 again! We started from `customers` this time, and four of them have still vanished.

We came across the reason during the migration. A plain `JOIN` only returns the rows that have a **match**. A customer without orders has nothing to be placed next to, so PostgreSQL quietly leaves them out.

> [!NOTE]
> The full name of the join we've been using is `INNER JOIN`. Writing `JOIN` on its own is simply a shorter way of saying the same thing.

## The LEFT JOIN

A [`LEFT JOIN`](https://www.postgresql.org/docs/17/queries-table-expressions.html#QUERIES-JOIN) keeps **every row of the table on the left**, the one we write before the keyword, whether it has a match or not.

Let's try it out with some old acquaintances.

```sql
SELECT c.customer_id, c.name, o.order_id, o.order_date
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE c.name = 'Harry Olson'
ORDER BY c.customer_id, o.order_date;
```

```text
 customer_id |    name     |    order_id    | order_date
-------------+-------------+----------------+------------
 HO-15230    | Harry Olson | CA-2023-143500 | 2023-12-30
 HO-15230    | Harry Olson | CA-2026-143500 | 2026-12-30
 HO-15231    | Harry Olson |                |
 HO-15232    | Harry Olson |                |
 HO-15233    | Harry Olson |                |
 HO-15234    | Harry Olson |                |
(6 rows)
```

<p align="center"><img src="../../assets/five-harry-olsons.png" width="310" alt="The SQL Hero cat stares in disbelief at five rows that all say Harry Olson."></p>

Our five Harry Olsons! Let's read these results carefully.

- The first Harry has two orders, so he appears twice. That's exactly what a plain `JOIN` would've done.
- The other four have **no orders at all**. The `LEFT JOIN` has kept them anyway and left the columns from `orders` empty.

Those empty cells are `NULL`s. There's no order to show, so there's no value.

| Join | Which rows do we get? |
|---|---|
| `JOIN` | Only the rows that have a match in the other table. |
| `LEFT JOIN` | Those same rows, plus every row of the left table that has no match. |

## Finding the rows without a match

Those `NULL`s are exactly the clue we need. `order_id` is the primary key of `orders`, so a real order always has one. If it's `NULL` in our results, there **was no order**.

We learned how to look for missing values a long time ago. Let's ask for every customer whose order is missing.

```sql
SELECT c.customer_id, c.name, c.segment
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```

```text
 customer_id |    name     | segment
-------------+-------------+----------
 HO-15231    | Harry Olson | Consumer
 HO-15232    | Harry Olson | Consumer
 HO-15233    | Harry Olson | Consumer
 HO-15234    | Harry Olson | Consumer
(4 rows)
```

Case closed! 🎉 The four customers who've never bought anything are **four of our five Harry Olsons**.

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

And now it all makes sense. Remember the two orders we put aside during the migration? Each of them listed four different customer IDs for the same Harry. We migrated the four customers, but their two orders are still waiting for review in `staging`. Until Superstore tells us who really placed them, these four have nothing to their name.

## Counting what isn't there

A `LEFT JOIN` also lets us count things that might be zero. How many orders has each Harry placed?

```sql
SELECT c.customer_id,
       COUNT(*) AS all_rows,
       COUNT(o.order_id) AS orders
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE c.name = 'Harry Olson'
GROUP BY c.customer_id
ORDER BY c.customer_id;
```

```text
 customer_id | all_rows | orders
-------------+----------+--------
 HO-15230    |        2 |      2
 HO-15231    |        1 |      0
 HO-15232    |        1 |      0
 HO-15233    |        1 |      0
 HO-15234    |        1 |      0
(5 rows)
```

Compare the two columns. `COUNT(*)` counts rows, and each of our four Harrys still has **one row**, the one the `LEFT JOIN` kept for him. `COUNT(o.order_id)` only counts the rows where `order_id` has a value, so it gives us the right answer. **Zero**.

> [!WARNING]
> When you count over a `LEFT JOIN`, count a column from the table on the **right**. `COUNT(*)` will never give you a zero.

## One more email

We spoke too soon. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** We miss you!
>
> Hi!
>
> We're preparing a campaign for the customers we haven't heard from in a while. Everyone who **didn't place a single order in 2026** will receive a voucher.
>
> Could you send us their customer ID, name and segment?
>
> Thanks!

That sounds a lot like what we've just done. This time, though, it isn't about customers without **any** orders. It's about customers without orders **in a particular year**.

## Where does the condition go?

Let's practise with another year before we answer Sales. How many customers didn't order anything in **2023**? Our first idea is to add the year to our `WHERE` clause.

```sql
SELECT COUNT(*) AS customers
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
  AND o.order_date BETWEEN '2023-01-01' AND '2023-12-31';
```

```text
 customers
-----------
         0
(1 row)
```

Nobody? 2023 was Superstore's first year. Surely some of our customers arrived later!

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Read the two conditions again. We've asked for rows that have **no order** and whose order was placed **in 2023**. No row can be both, so PostgreSQL has nothing to return.

What about a customer who only started buying in 2025? She has orders, so the `LEFT JOIN` finds matches for her and doesn't need to add an empty row. `WHERE` runs **after** the join, and by then it's too late.

The year has to play its part **during** the join. It belongs in `ON`.

```sql
SELECT COUNT(*) AS customers
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
                     AND o.order_date BETWEEN '2023-01-01' AND '2023-12-31'
WHERE o.order_id IS NULL;
```

```text
 customers
-----------
       199
(1 row)
```

There they are! 199 of our customers didn't buy anything during our first year.

| Clause | What does it decide? |
|---|---|
| `ON` | Which orders count as a **match**. Here, only the ones placed in 2023. |
| `LEFT JOIN` | Every customer stays. A customer with no matching order gets one row with empty order columns. |
| `WHERE o.order_id IS NULL` | Out of everything the join returned, keep the customers without a match. |

Two conditions in the same `ON` are nothing new, by the way. That's how we matched the worksheet to our catalogue, using both the product code and the name.

## Your turn!

Sales is waiting for its list.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that returns the customers who **didn't place any order in 2026**. Your results should have the following columns.

| Column | Contents |
|---|---|
| `customer_id` | The customer |
| `name` | The customer's name |
| `segment` | The customer's segment |

Once you're happy with your results, save them as `reports.inactive_customers_2026` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.inactive_customers_2026
ORDER BY customer_id
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |       name        |  segment
-------------+-------------------+-----------
 AB-10015    | Aaron Bergman     | Consumer
 AF-10885    | Art Foster        | Consumer
 AG-10525    | Andy Gerbode      | Corporate
 AH-10690    | Anna Häberlin     | Corporate
 AO-10810    | Anthony O'Donnell | Corporate
(5 rows)
```

Now count your rows.

```sql
SELECT COUNT(*) AS customers FROM reports.inactive_customers_2026;
```

```text
 customers
-----------
       104
(1 row)
```

Did you get **104**? That makes sense. We've got 804 customers, and the board's opening slide said that 700 of them ordered in 2026.

If you got 4, you've found our Harry Olsons again and left the year out. If your report is empty, have another look at where you've written the year.

If your table doesn't look right, remove it with `DROP TABLE reports.inactive_customers_2026;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

> [!NOTE]
> PostgreSQL also has a `RIGHT JOIN`, which keeps every row of the table on the right, and a `FULL JOIN`, which keeps the unmatched rows of both tables. You won't see them nearly as often. Most people simply write the table they want to keep first and use a `LEFT JOIN`.

## What's next?

There's another table in our database where a match is anything but guaranteed. Only **296** of our 5,109 orders appear in `returns`.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Is that a lot? Is it getting worse? In the next lesson, we'll use what we've just learned to measure how many of our orders come back.
