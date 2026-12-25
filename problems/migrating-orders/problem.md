# Migrating Orders

Superstore's IT department has replied to our email about Harry Olson.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** Re: Which Harry Olson?
>
> Hi!
>
> We've asked Sales to check the original paperwork. In the meantime, please go ahead with the migration and leave those two orders out. We'll get back to you as soon as we know which Harry placed them.
>
> Thanks!

We've got **5,111 different order IDs** in the workbook. If we set two of them aside, how many orders should we have in our database when we're finished?

## A query inside another query

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's retrieve the IDs of the orders we're waiting to hear about.

```sql
SELECT * FROM staging.orders_to_review ORDER BY order_id;
```

```text
    order_id
----------------
 CA-2025-121465
 CA-2026-130494
(2 rows)
```

Remember when we used `IN` to find two customers? We wrote the IDs ourselves, separated by a comma. We could do the same thing here, but we'd have to edit our SQL every time the list changed.

What if we put a `SELECT` statement inside the parentheses instead?

```sql
SELECT COUNT(*)
FROM staging.orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
 count
-------
     8
(1 row)
```

We've just written our first [**subquery**](https://www.postgresql.org/docs/17/functions-subquery.html#FUNCTIONS-SUBQUERY-IN)! The inner query supplies the order IDs. The outer query counts the lines in `staging.orders` that belong to those orders.

Two orders, **eight lines**. That's an important distinction. We'll need both figures when we check the migration.

## Your turn!

### Step 1 — Count the orders we can migrate

We've found the orders we want to leave out. How do we turn the condition around? Add `NOT` before `IN`. This time we'll count distinct order IDs.

```sql
SELECT COUNT(DISTINCT order_id)
FROM staging.orders
WHERE order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
 count
-------
  5109
(1 row)
```

> [!WARNING]
> Make sure the list you use with [`NOT IN`](https://www.postgresql.org/docs/17/functions-subquery.html#FUNCTIONS-SUBQUERY-NOTIN) doesn't contain `NULL`. A missing value can turn the result of a comparison into **unknown** and leave you wondering where all your rows went! Our query returns two known order IDs.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

### Step 2 — Migrate the orders

We already have four orders in `public.orders`. None of them belong to Harry. How many **new** records do you expect PostgreSQL to insert?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

```sql
BEGIN;
```

```sql
INSERT INTO orders (order_id, customer_id, order_date, ship_date)
SELECT DISTINCT order_id, customer_id, order_date, ship_date
FROM staging.orders
WHERE order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
)
ON CONFLICT (order_id) DO NOTHING;
```

```text
INSERT 0 5105
```

Did you get **5,105**? The `WHERE` clause left out the two orders waiting for review. `DISTINCT` gave us one row per order because the customer and dates agree across the remaining lines of each order. Finally, `ON CONFLICT` skipped our four existing records.

### Step 3 — Look for Harry's orders

Before we save anything, try writing a query that checks whether either of the two order IDs from `staging.orders_to_review` made it into `public.orders`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Here's one way of doing it.

```sql
SELECT order_id
FROM orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
 order_id
----------
(0 rows)
```

## Check your work

```sql
SELECT COUNT(*) FROM public.orders;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 count
-------
  5109
(1 row)
```

We've got **5,109 orders** and neither of the orders under review slipped through. If your results match, commit the transaction. Otherwise, execute `ROLLBACK;` and try again.

```sql
COMMIT;
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

Open the workbook and have another look at **Row ID 9**. It tells us the product code and the product name. Our `order_items` table expects a number generated by PostgreSQL. Where are we going to get that from?

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>
