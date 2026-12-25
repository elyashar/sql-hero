# Practical Exercise: A Returned Order

You've just received an email from Superstore's IT department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** Eight tables have been returned!
>
> Hi!
>
> Could you check order `US-2023-108609`? It appears in both the Orders and Returns worksheets. We'd like you to migrate the order and record its return before we import the rest of the workbook.
>
> Please keep the original sale in the database. Our colleagues in Accounting will need it.
>
> Thanks!

Eight tables? We've only created five! 😅 Let's open the [Superstore Excel workbook](../../downloads/superstore.xls) and find out what they're talking about.

## Before you start

Search for `US-2023-108609` in the **Orders** worksheet. You should find it on **Row ID 1421**. Now search for the same order ID in **Returns**.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Did you spot the product name? **Hon 94000 Series Round Tables**. That's a relief! The customer bought eight pieces of furniture. Nobody's asking us to delete our database tables.

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

You should have thirteen customers, three orders, five products, six order items and an empty `returns` table. If you need to catch up, this lesson's **Starting point** contains those records. Restoring it replaces your current work in the course VM.

## Your assignment

### Step 1 — Find the customer

Look up the customer ID from **Row ID 1421** in your `customers` table. Write the query yourself first, then compare it with the one below.

```sql
SELECT customer_id, name
FROM customers
WHERE customer_id = 'AJ-10780';
```

```text
 customer_id |      name
-------------+----------------
 AJ-10780    | Anthony Jacobs
(1 row)
```

Anthony's already in our database. How many times will we need to insert his name during this exercise? 😉

### Step 2 — Plan your inserts

We'll need to add one row to each of four tables. Before writing any SQL, work out which rows depend on other rows. Could you record the return before creating the order? Could you add the order item before adding the product?

<p align="center"><img src="../../assets/blueprint-cat.png" width="300" alt="The SQL Hero cat sketches three connected database tables on a blueprint."></p>

### Step 3 — Migrate the order

Start a transaction using `BEGIN;`. Use the workbook to write the four `INSERT` statements yourself. Here's the information you'll need, including the figures that Excel might round when displaying them.

| Table | Details |
|---|---|
| `orders` | Order `US-2023-108609`, placed on 31 October 2023 and shipped on 2 November 2023. Use Anthony's customer ID. |
| `products` | Code `FUR-TA-10003954`, name `Hon 94000 Series Round Tables`, category `Furniture`, sub-category `Tables`. |
| `order_items` | Row ID `1421`, quantity `8`, sales `1421.664`, discount `0.4` and profit `-734.5264`. |
| `returns` | The order ID from the **Returns** worksheet. |

> [!TIP]
> Use `\d order_items` if you need a reminder of the column names. Add [`RETURNING product_id`](https://www.postgresql.org/docs/17/dml-returning.html) to your product insert so you can use the generated number in the order item. If you roll back and start again, the number may change.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

## Check your work

Before committing anything, let's check the results. Which customer placed the order and when did it ship?

```sql
SELECT order_id, customer_id, order_date, ship_date
FROM orders
WHERE order_id = 'US-2023-108609';
```

```text
    order_id    | customer_id | order_date | ship_date
----------------+-------------+------------+------------
 US-2023-108609 | AJ-10780    | 2023-10-31 | 2023-11-02
(1 row)
```

How many units did Anthony buy?

```sql
SELECT row_id, product_id, quantity, sales, discount, profit
FROM order_items
WHERE order_id = 'US-2023-108609';
```

```text
 row_id | product_id | quantity |  sales   | discount |  profit
--------+------------+----------+----------+----------+-----------
   1421 |          6 |        8 | 1421.664 |      0.4 | -734.5264
(1 row)
```

Your `product_id` might be different. Make sure it matches the number you got back when you added the round tables. Finally, did we record the return?

```sql
SELECT * FROM returns;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id
----------------
 US-2023-108609
(1 row)
```

One order, one order item, eight units and one return. We've preserved the original sale and recorded what happened afterwards.

If something went wrong, execute `ROLLBACK;` and try again from **Step 3**. Otherwise, execute `COMMIT;` to save your work. The app will check the records you've saved, so don't forget this last step!

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We now have five related tables and we've only migrated **four orders**. The **Orders** worksheet contains **10,194 rows**. How long would it take us to write all those `INSERT` statements by hand? 😱

<p align="center"><img src="../../assets/endless-inserts-cat.png" width="350" alt="The SQL Hero cat has grown a long white beard while typing one INSERT statement after another."></p>

Before we find a better way of getting the data out of Excel and into PostgreSQL, let's see how much you remember about relationships.
