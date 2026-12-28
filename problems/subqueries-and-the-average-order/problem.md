# Subqueries and the Average Order

Remember Phillina Ober? Her very first order gave us three rows in Excel and quite a headache. Well, she's back! 😅

<p align="center"><img src="../../assets/phillinas-order.png" width="470" alt="Phillina's order contains three items."></p>

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** Large orders
>
> Hi!
>
> We'd like to have a look at the orders worth more than our average order. How many are there? Could you send us the order numbers and amounts?
>
> Thanks!

## What's an average order worth?

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We'll be using the `reports.workbook` view we built in **Practical Exercise: Retiring the Staging Area**. If PostgreSQL can't find it, go back to that exercise and check how you created the view. We'll be working with the same 10,194 rows throughout this section.

Let's try the obvious.

```sql
SELECT ROUND(AVG(sales), 2) AS average
FROM reports.workbook;
```

```text
 average
---------
  228.23
(1 row)
```

So the average order is worth $228.23. Are we sure? Let's have a look at Phillina's order.

```sql
SELECT order_id, sales
FROM reports.workbook
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

```text
    order_id    |  sales
----------------+---------
 US-2023-112326 |    3.54
 US-2023-112326 |  11.784
 US-2023-112326 | 272.736
(3 rows)
```

Phillina placed **one order** worth $288.06. Our query counted her three purchases separately. We've just calculated the average value of an **order item**! 🤦

## One row per order

Let's add up the sales for each order and save the result as a view. We'll use [`CREATE OR REPLACE VIEW`](https://www.postgresql.org/docs/17/sql-createview.html) so we can run the statement again if we need to correct our calculation.

```sql
CREATE OR REPLACE VIEW reports.order_totals AS
SELECT order_id, SUM(sales) AS order_total
FROM reports.workbook
GROUP BY order_id;
```

```text
CREATE VIEW
```

Now let's try again.

```sql
SELECT COUNT(*) AS orders, ROUND(AVG(order_total), 2) AS average
FROM reports.order_totals;
```

```text
 orders | average
--------+---------
   5111 |  455.20
(1 row)
```

That's quite a difference! Now, how do we use that average in a `WHERE` clause? We could type `455.20` ourselves, but what happens when Superstore receives another order?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## A query inside a query

Let's start with a slightly different question. How many orders were worth more than Phillina's? First, let's find out how much she spent.

```sql
SELECT order_total
FROM reports.order_totals
WHERE order_id = 'US-2023-112326';
```

```text
 order_total
-------------
     288.060
(1 row)
```

Now watch where we put that very same query.

```sql
SELECT COUNT(*) AS orders
FROM reports.order_totals
WHERE order_total > (
    SELECT order_total
    FROM reports.order_totals
    WHERE order_id = 'US-2023-112326'
);
```

```text
 orders
--------
   1866
(1 row)
```

The query between parentheses is called a **subquery**. We used one with `IN` earlier in the course, when we wanted to check whether a value appeared in a list. Here, `>` expects a **single value** on its right. We call this a [scalar subquery](https://www.postgresql.org/docs/17/sql-expressions.html#SQL-SYNTAX-SCALAR-SUBQUERIES).

What if we removed the inner `WHERE` clause? We'd be asking PostgreSQL to compare each order with 5,111 amounts at once. We'd get an error! If the subquery returned no rows, its value would be `NULL`.

## Your turn!

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat points at the screen, inviting you to have a go."></p>

Create a view called `reports.large_orders` with two columns, `order_id` and `order_total`. Include only orders worth **more than the average order**.

1. Write a query that returns the average of all the order totals. Keep the full precision for the comparison.
2. Use that query in place of the one that looks up Phillina's order.
3. Return the two columns Sales asked for and save your query as a view.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT COUNT(*) AS large_orders
FROM reports.large_orders;
```

```text
 large_orders
--------------
         1412
(1 row)
```

```sql
SELECT *
FROM reports.large_orders
ORDER BY order_total DESC, order_id
LIMIT 3;
```

```text
    order_id    | order_total
----------------+-------------
 US-2023-145317 |   23661.228
 US-2025-118689 |    18336.74
 US-2026-140151 |    14052.48
(3 rows)
```

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We created a view just to get one row per order. What if we only needed those totals for a single query?
