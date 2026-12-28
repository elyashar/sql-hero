# Practical Exercise: Retiring the Staging Area

This email was bound to arrive sooner or later. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** Spring cleaning
>
> Hi!
>
> We're tidying up the server, and we've noticed that the `staging` schema still holds a full copy of the Excel workbook. Do you still need it?
>
> If everything in it is safely stored in the real tables, we'd like you to **remove it**. But please make sure first. We'd rather not phone Harry Olson to ask what he ordered.
>
> Thanks!

Our staging area has served us well. It received the three worksheets, it let us clean postal codes and addresses, and it kept two orders safe while Sales looked for the paperwork.

Is it time to let it go? Only if we can **prove** that nothing would be lost. You've got this! 💪

## Before you start

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Your `orders` table should have eight columns, and you should have a `regions` table, a `states` table and a schema called `reports`. If you're missing any of them, this lesson's **Starting point** contains everything we've built in this section. Restoring it replaces your current work in the course VM.

## One new tool

A schema is removed using [`DROP SCHEMA`](https://www.postgresql.org/docs/17/sql-dropschema.html). Let's see what PostgreSQL thinks of that.

```sql
DROP SCHEMA staging;
```

```text
ERROR:  cannot drop schema staging because other objects depend on it
DETAIL:  table staging.people depends on schema staging
table staging.orders depends on schema staging
table staging.returns depends on schema staging
HINT:  Use DROP ... CASCADE to drop the dependent objects too.
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

PostgreSQL won't remove a schema that still has tables in it, and nothing has been deleted. The hint tells us how to insist. If we add the word `CASCADE`, the schema disappears **together with everything inside it**.

> [!WARNING]
> There's no undo for `DROP SCHEMA staging CASCADE;`. Three tables and 10,194 lines would be gone for good. Don't run it until you've reached the last step.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your assignment

The plan is simple. For each worksheet, we'll ask our real tables to tell us everything it contains, and we'll use `EXCEPT` to look for a single row they can't account for.

| Worksheet | Table in `staging` | Where does its data live now? |
|---|---|---|
| People | `staging.people` | `regions` |
| Returns | `staging.returns` | `returns` |
| Orders | `staging.orders` | Five different tables! |

### Step 1 — Check the regional managers

Write a query that returns the region and the manager of every row in `staging.people`, **except** the ones that appear in `regions`.

An empty result means that every manager is safe. The two tables don't use the same column names. Does that matter to `EXCEPT`?

### Step 2 — Check the returns

Do the same for the returned orders. The worksheet marks them with a `Yes` in its `returned` column, and our `returns` table simply lists their order IDs.

Again, you're hoping for an empty result.

### Step 3 — Find every column of the Orders worksheet

This is the big one. Ask PostgreSQL to describe `staging.orders` using `\d staging.orders`. It has **21 columns**, and each of them has moved to one of our tables.

| Columns of the worksheet | Where do they live now? |
|---|---|
| `row_id`, `sales`, `quantity`, `discount`, `profit` | `order_items` |
| `order_id`, `order_date`, `ship_date`, `ship_mode`, `city`, `state_province`, `postal_code` | `orders` |
| `customer_id`, `customer_name`, `segment` | `customers` |
| `country`, `region` | `states` |
| `product_code`, `category`, `sub_category`, `product_name` | `products` |

Write a query that joins these five tables and returns **one row for each order line**. Take a look at a few of its rows using `LIMIT`.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Which table should you start from? Ask yourself which one has a row for every line of the worksheet.

### Step 4 — Rebuild the worksheet as a view

Now turn your query into a view called `reports.workbook`. It should return the same 21 columns as `staging.orders`, with the **same names** and in the **same order**.

```text
row_id, order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
segment, country, city, state_province, postal_code, region, product_code,
category, sub_category, product_name, sales, quantity, discount, profit
```

Two of our tables have a column called `name`. The worksheet called them `customer_name` and `product_name`.

### Step 5 — Compare your view with the worksheet

The moment of truth! Write a query that returns every row of `staging.orders` **except** the ones your view returns. Since both have the same columns in the same order, you can use `SELECT *` on both sides.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Were you hoping for an empty result? You should get **six rows**. Don't panic! Read them carefully. Which customer are they all about, and which of their columns can't be right?

> [!TIP]
> Twenty-one columns don't fit on a screen. Type `\x` before your query and PostgreSQL shows each row as a list. Type `\x` again to switch it off.

Did you get more than six rows, or rows about other customers? Then your view has a column in the wrong place. Compare one of the rows with the same `row_id` in your view, find the column that differs, remove the view using `DROP VIEW reports.workbook;` and create it again.

### Step 6 — Explain the difference

A difference isn't always a mistake. Sometimes it's a **correction**.

Remember the three customers who never existed? We removed them from our tables at the beginning of this section, but the worksheet still carries their IDs on six of Harry's lines. Our tables are right, and the worksheet is wrong.

Correct those six lines in `staging.orders` so that they name the customer who really placed the two orders. PostgreSQL should answer with `UPDATE 6`.

Now run your comparison again. This time, PostgreSQL should answer with `(0 rows)`.

Then swap the two queries around. Does your view return any row that the worksheet doesn't have? You should get `(0 rows)` once more.

### Step 7 — Count what you're keeping

Count the rows of your view and add up its sales. You should get the two figures we've been chasing since the migration: **10,194 lines** and **2,326,534.3543 dollars**.

### Step 8 — Say goodbye

Three worksheets, three empty results. Every difference we found has an explanation, and nothing in `staging` is missing from our tables.

Remove the `staging` schema and everything inside it.

## Check your work

The worksheet is gone. Or is it?

```sql
SELECT row_id, order_id, customer_name, city, region, product_name, sales
FROM reports.workbook
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 row_id |    order_id    | customer_name |    city    | region  |                product_name                |  sales
--------+----------------+---------------+------------+---------+--------------------------------------------+---------
      2 | US-2023-112326 | Phillina Ober | Naperville | Central | GBC Standard Plastic Binding Systems Combs |    3.54
      3 | US-2023-112326 | Phillina Ober | Naperville | Central | Avery 508                                  |  11.784
      4 | US-2023-112326 | Phillina Ober | Naperville | Central | SAFCO Boltless Steel Shelving              | 272.736
(3 rows)
```

Phillina's first order, exactly as Excel showed it to us on our first day. Only this time, no cell is typed twice. Her name is stored once, Naperville is stored once and the Central region is stored once. The view puts them back together whenever we ask.

Now list your schemas.

```text
\dn
```

```text
       List of schemas
  Name   |       Owner
---------+-------------------
 public  | pg_database_owner
 reports | analyst
(2 rows)
```

No more `staging`. Finally, let's make sure that our view didn't need it.

```sql
SELECT COUNT(*) AS lines, SUM(sales) AS total_sales
FROM reports.workbook;
```

```text
 lines | total_sales
-------+--------------
 10194 | 2326534.3543
(1 row)
```

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 The migration is over. Every cell of the workbook lives in a table designed for it, and you've got the proof!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

Look how far our database has come in this section.

| | Before | After |
|---|---|---|
| Tables | 5 | **7** |
| Columns in `orders` | 4 | **8** |
| Reports that keep themselves up to date | 0 | **3** |
| Indexes we created ourselves | 0 | **3** |
| Worksheets waiting in `staging` | 3 | **0** |

We didn't start again once. That's what it means for a database to **evolve**.

Management has noticed, and their questions are getting harder. Who are the three best customers of each region? Which products sell better than the average of their category? How does each month compare with the one before?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Those questions need more than one `SELECT`. We'll take them on in the final section. Before that, let's put everything we've learned about changing a database to the test!
