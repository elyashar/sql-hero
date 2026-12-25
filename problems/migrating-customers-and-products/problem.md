# Migrating Customers and Products

We've spent quite some time preparing our data. It's finally time to start filling the tables we've designed! 🎉

<p align="center"><img src="../../assets/excel-to-sql-cat.png" width="330" alt="The SQL Hero cat carries a box of spreadsheets from Excel to a SQL database."></p>

Let's start with our customers and products. Why these two tables? Could we add the rest of the orders if the customers who placed them weren't in our database yet?

## One customer, three rows

Connect to Superstore and let's pay Phillina another visit.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
SELECT customer_id, customer_name, segment
FROM staging.orders
WHERE row_id IN (2, 3, 4);
```

```text
 customer_id | customer_name |   segment
-------------+---------------+-------------
 PO-19195    | Phillina Ober | Home Office
 PO-19195    | Phillina Ober | Home Office
 PO-19195    | Phillina Ober | Home Office
(3 rows)
```

We've got three identical rows. Does that mean we should delete two of them from `staging.orders`? Remember that each one represents a different product!

<p align="center"><img src="../../assets/data-duplication.png" width="270" alt="The SQL Hero cat looks dizzy. Two rows say Phillina, but the third says Philina with one l."></p>

We only want to remove the repetitions **from the result of our query**. Let's add [`DISTINCT`](https://www.postgresql.org/docs/17/queries-select-lists.html#QUERIES-DISTINCT) immediately after `SELECT`.

```sql
SELECT DISTINCT customer_id, customer_name, segment
FROM staging.orders
WHERE row_id IN (2, 3, 4);
```

```text
 customer_id | customer_name |   segment
-------------+---------------+-------------
 PO-19195    | Phillina Ober | Home Office
(1 row)
```

Just what we needed! `DISTINCT` looks at the **combination of columns** we've selected. If we included `row_id`, we'd get three rows again because each line has a different ID.

## Inserting the results of a query

Remember how we added Phillina to our database?

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('PO-19195', 'Phillina Ober', 'Home Office');
```

Don't execute that statement again. Phillina's already there! So far, we've supplied the values ourselves. What if we could use the results of a `SELECT` statement in place of `VALUES`?

## Your turn!

### Step 1 — Migrate the customers

Start a transaction. We're going to import the customers and the product catalogue together.

```sql
BEGIN;
```

```sql
INSERT INTO customers (customer_id, name, segment)
SELECT DISTINCT customer_id, customer_name, segment
FROM staging.orders
ON CONFLICT (customer_id) DO NOTHING;
```

```text
INSERT 0 791
```

**791 new customers** in a single statement! Let's take a closer look at what just happened.

| Destination in `customers` | Source in `staging.orders` |
|---|---|
| `customer_id` | `customer_id` |
| `name` | `customer_name` |
| `segment` | `segment` |

The values are matched **by position**. That's how `customer_name` ended up in `name` even though the columns have different names.

### What happened to our thirteen customers?

`DISTINCT` takes care of repeated customers in the **source**. But what happens when we try to insert a customer whose ID already exists in the **destination**?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

The last line of our statement, [`ON CONFLICT (customer_id) DO NOTHING`](https://www.postgresql.org/docs/17/sql-insert.html#SQL-ON-CONFLICT), tells PostgreSQL to skip that particular insert and carry on with the next one.

> [!WARNING]
> `DO NOTHING` won't compare the customer's name or segment with the existing record. If someone's details have changed, we'd keep the old information. We're using it here because we checked our first thirteen customers against this very same workbook.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

### Step 2 — Inspect the product codes

Remember the binding machine and the pack of covers we found when designing our catalogue?

```sql
SELECT DISTINCT product_code, product_name
FROM staging.orders
WHERE product_code = 'OFF-BI-10004632'
ORDER BY product_name;
```

```text
  product_code   |            product_name
-----------------+-------------------------------------
 OFF-BI-10004632 | GBC Binding covers
 OFF-BI-10004632 | Ibico Hi-Tech Manual Binding System
(2 rows)
```

Which columns did we use together in our `UNIQUE` constraint? We'll need both of them to tell PostgreSQL what counts as a conflict.

### Step 3 — Migrate the products

Try writing the statement yourself. We need the product code, name, category and sub-category. Who's going to supply the value of `product_id`?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Compare your statement with the one below. If you've already imported the products, skip this command.

```sql
INSERT INTO products (product_code, name, category, sub_category)
SELECT DISTINCT product_code, product_name, category, sub_category
FROM staging.orders
ON CONFLICT (product_code, name) DO NOTHING;
```

```text
INSERT 0 1888
```

PostgreSQL generated the IDs for us. We now have a separate catalogue entry for each distinct combination of product code and name in the workbook. We've kept the original names so we can investigate those **32 conflicting codes** later.

## Check your work

```sql
SELECT COUNT(*) FROM customers;
```

```text
 count
-------
   804
(1 row)
```

```sql
SELECT COUNT(*) FROM products;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 count
-------
  1894
(1 row)
```

The numbers add up! We started with **13 customers** and added **791**. We also had **6 products** and added **1,888**. If your totals match, commit the transaction. Otherwise, execute `ROLLBACK;` and check your statements.

```sql
COMMIT;
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We've got the customers and the products. We also have a list of two orders we'd like to leave out of the migration for now. Can we use the results of one query to filter the results of another?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>
