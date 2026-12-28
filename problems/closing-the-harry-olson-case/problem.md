# Closing the Harry Olson Case

Somebody at Superstore has finally opened the right filing cabinet. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** Re: Re: Which Harry Olson?
>
> Hi!
>
> Sorry it took so long! Sales has found the original paperwork. Both orders were placed by the same customer, **HO-15231**.
>
> The other three IDs never existed. It looks like somebody typed `HO-15231` into a cell and dragged it, and Excel helpfully continued the series. 🙈
>
> Could you add the two orders to the database and remove the three customers who aren't real?
>
> Thanks!

We've been waiting for this email since the migration! Two orders, eight lines and one mystery, all of them still sitting in `staging`.

In this section, we're going to **change** the database we designed. Before we touch its structure, though, let's finish what we started.

## Back to the scene

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's take another look at the lines we put aside.

```sql
SELECT order_id, row_id, customer_id, customer_name
FROM staging.orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
)
ORDER BY order_id, customer_id;
```

```text
    order_id    | row_id | customer_id | customer_name
----------------+--------+-------------+---------------
 CA-2025-121465 |   5013 | HO-15231    | Harry Olson
 CA-2025-121465 |   5012 | HO-15232    | Harry Olson
 CA-2025-121465 |   5011 | HO-15233    | Harry Olson
 CA-2025-121465 |   5010 | HO-15234    | Harry Olson
 CA-2026-130494 |   7195 | HO-15231    | Harry Olson
 CA-2026-130494 |   7194 | HO-15232    | Harry Olson
 CA-2026-130494 |   7193 | HO-15233    | Harry Olson
 CA-2026-130494 |   7192 | HO-15234    | Harry Olson
(8 rows)
```

`HO-15231`, `HO-15232`, `HO-15233`, `HO-15234`. Twice! That's exactly what Excel does when we drag a cell that ends in a number.

<p align="center"><img src="../../assets/five-harry-olsons.png" width="310" alt="The SQL Hero cat stares in disbelief at five rows that all say Harry Olson."></p>

So three of our five Harry Olsons were never customers at all. They were a slip of the mouse.

## A value that isn't in the worksheet

When we migrated our orders, we asked for one row per order using `DISTINCT`. Let's try the same thing with Harry's.

```sql
SELECT DISTINCT order_id, customer_id, order_date, ship_date
FROM staging.orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
)
ORDER BY order_id, customer_id;
```

```text
    order_id    | customer_id | order_date | ship_date
----------------+-------------+------------+------------
 CA-2025-121465 | HO-15231    | 2025-06-12 | 2025-06-17
 CA-2025-121465 | HO-15232    | 2025-06-12 | 2025-06-17
 CA-2025-121465 | HO-15233    | 2025-06-12 | 2025-06-17
 CA-2025-121465 | HO-15234    | 2025-06-12 | 2025-06-17
 CA-2026-130494 | HO-15231    | 2026-03-16 | 2026-03-21
 CA-2026-130494 | HO-15232    | 2026-03-16 | 2026-03-21
 CA-2026-130494 | HO-15233    | 2026-03-16 | 2026-03-21
 CA-2026-130494 | HO-15234    | 2026-03-16 | 2026-03-21
(8 rows)
```

Eight rows for two orders. `DISTINCT` can't help us while every line names a different customer, and the primary key of `orders` would never accept the same order ID four times.

But we don't need the worksheet's customer IDs any more. We know who placed these orders, so we can write his ID **ourselves**.

```sql
SELECT DISTINCT order_id, 'HO-15231' AS customer_id, order_date, ship_date
FROM staging.orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
)
ORDER BY order_id;
```

```text
    order_id    | customer_id | order_date | ship_date
----------------+-------------+------------+------------
 CA-2025-121465 | HO-15231    | 2025-06-12 | 2025-06-17
 CA-2026-130494 | HO-15231    | 2026-03-16 | 2026-03-21
(2 rows)
```

Two orders, two rows. 🎉

A `SELECT` list doesn't have to contain columns only. We can also write a **fixed value**, and PostgreSQL repeats it on every row. Once all eight lines agree on the customer, `DISTINCT` finds just two different rows.

## Adding Harry's orders

We're about to write to two tables, and we want **both** changes or **neither**. Do you remember what that calls for?

```sql
BEGIN;
```

```sql
INSERT INTO orders (order_id, customer_id, order_date, ship_date)
SELECT DISTINCT order_id, 'HO-15231', order_date, ship_date
FROM staging.orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
INSERT 0 2
```

Does this look familiar? It's the statement we used to migrate the other 5,105 orders, with two differences. `NOT IN` has become `IN`, and the customer ID is now our fixed value.

## Your turn!

The orders are in. Their eight lines aren't.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 1 — Add the eight order lines

Stay inside your transaction and insert the lines of both orders into `order_items`.

We've done this before as well. Each line needs the `product_id` from our catalogue, so we joined `staging.orders` to `products` using the product code **and** the product name. Write that statement again, this time for the two orders under review.

PostgreSQL should answer with `INSERT 0 8`.

> [!TIP]
> The seven columns of `order_items` are `row_id`, `order_id`, `product_id`, `quantity`, `sales`, `discount` and `profit`. All of them come from the worksheet except `product_id`.

### Step 2 — Compare your figures with the workbook

At the end of the migration, our database and the workbook were **1,081.87 dollars** apart. Let's see what the workbook says.

```sql
SELECT COUNT(*) AS lines,
       SUM(quantity) AS units,
       SUM(sales) AS total_sales
FROM staging.orders;
```

```text
 lines | units | total_sales
-------+-------+--------------
 10194 | 38654 | 2326534.3543
(1 row)
```

Now calculate the same three figures using `order_items`.

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 lines | units | total_sales
-------+-------+--------------
 10194 | 38654 | 2326534.3543
(1 row)
```

Do your figures match the workbook's, down to the last decimal? Then save your work.

```sql
COMMIT;
```

If they don't match, execute `ROLLBACK;` and start again from `BEGIN;`.

### Step 3 — Find the customers who never existed

In the previous section, a `LEFT JOIN` found four customers without any orders. Let's run that query again.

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
 HO-15232    | Harry Olson | Consumer
 HO-15233    | Harry Olson | Consumer
 HO-15234    | Harry Olson | Consumer
(3 rows)
```

Only three this time. `HO-15231` has two orders to his name now, so he's left the list.

Before we delete anyone, let's find out what would happen if we picked the wrong Harry.

```sql
DELETE FROM customers
WHERE customer_id = 'HO-15231';
```

```text
ERROR:  update or delete on table "customers" violates foreign key constraint "orders_customer_id_fkey" on table "orders"
DETAIL:  Key (customer_id)=(HO-15231) is still referenced from table "orders".
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

Our foreign key is still on duty! A customer with orders can't be deleted. That's good to know, because it means we can't remove a real customer by accident.

Now it's up to you. Write a `DELETE` statement that removes the **three customers who never placed an order**. PostgreSQL should answer with `DELETE 3`.

### Step 4 — Throw away the review list

`staging.orders_to_review` has done its job. There's nothing left to review!

```sql
DROP TABLE staging.orders_to_review;
```

```text
DROP TABLE
```

## Check your work

How many Harry Olsons do we have now?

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
 HO-15231    | Harry Olson | CA-2025-121465 | 2025-06-12
 HO-15231    | Harry Olson | CA-2026-130494 | 2026-03-16
(4 rows)
```

Two Harrys, two orders each, and not an empty cell in sight.

Here's what has changed in our database.

| Table | Before | After |
|---|---|---|
| `customers` | 804 | **801** |
| `orders` | 5,109 | **5,111** |
| `order_items` | 10,186 | **10,194** |

Every one of the workbook's 10,194 lines now lives in our five tables.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 Case closed! And this time it really is.

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

While we were busy with Harry, another email arrived. The Logistics Department wants to know **how our orders are shipped**.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Have a look at the `orders` table using `\d orders`. Can you see a column that could answer that question?

Neither can we. The answer is still in `staging`, in a column we decided to leave behind. In the next lesson, we'll make room for it.
