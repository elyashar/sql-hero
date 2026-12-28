# Indexes

Superstore is growing, and somebody in Customer Service is already worried about it. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Customer Service\
> **Subject:** Will it stay this fast?
>
> Hi!
>
> When a customer phones us, we look up the lines of their order while they're waiting. Right now, the answer appears straight away.
>
> Our old Excel file was quick in the beginning, too. Then it grew. What's going to happen to the database when we have a hundred times more orders?
>
> Thanks!

That's a very good question. To answer it, we need to find out **how** PostgreSQL looks for a row.

## Asking PostgreSQL for its plan

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Here's the query Customer Service runs all day long.

```sql
SELECT * FROM order_items
WHERE order_id = 'US-2023-112326';
```

```text
 row_id |    order_id    | product_id | quantity |  sales  | discount |  profit
--------+----------------+------------+----------+---------+----------+----------
      2 | US-2023-112326 |          1 |        2 |    3.54 |      0.8 |   -5.487
      3 | US-2023-112326 |          2 |        3 |  11.784 |      0.2 |   4.2717
      4 | US-2023-112326 |          3 |        3 | 272.736 |      0.2 | -64.7748
(3 rows)
```

Three lines out of 10,194. How did PostgreSQL find them? We can ask! If we write [`EXPLAIN`](https://www.postgresql.org/docs/17/sql-explain.html) in front of a query, PostgreSQL doesn't run it. It tells us its **plan** instead.

```sql
EXPLAIN (COSTS OFF)
SELECT * FROM order_items
WHERE order_id = 'US-2023-112326';
```

```text
                  QUERY PLAN
-----------------------------------------------
 Seq Scan on order_items
   Filter: (order_id = 'US-2023-112326'::text)
(2 rows)
```

`Seq Scan` is short for **sequential scan**. PostgreSQL starts at the first row of `order_items` and reads **every single one** of them, keeping the rows that pass the filter.

Imagine looking for every page that mentions Phillina in a book of 10,194 pages by reading it from cover to cover. That's what we've just asked PostgreSQL to do. It's quick today. It won't be when the book has a million pages.

<p align="center"><img src="../../assets/endless-inserts-cat.png" width="350" alt="The SQL Hero cat has grown a long white beard while typing one INSERT statement after another."></p>

> [!NOTE]
> `(COSTS OFF)` hides PostgreSQL's estimates of how much work each step takes. They're useful, but we don't need them today.

## The index we never created

Let's look for a single order in `orders`.

```sql
EXPLAIN (COSTS OFF)
SELECT * FROM orders
WHERE order_id = 'US-2023-112326';
```

```text
                    QUERY PLAN
---------------------------------------------------
 Index Scan using orders_pkey on orders
   Index Cond: (order_id = 'US-2023-112326'::text)
(2 rows)
```

That's a different plan. An `Index Scan`, using something called `orders_pkey`.

Most thick books have an **index** on their last pages. It's a sorted list of words, and next to each word are the pages where it appears. We don't read the book to find Phillina. We look her up under P and go straight to the right pages.

A database index is the same idea. It's a sorted copy of one column, where every value points at the rows that contain it.

But who created `orders_pkey`? We did, without knowing it. Have another look at what `\d orders` has been telling us all along.

```text
Indexes:
    "orders_pkey" PRIMARY KEY, btree (order_id)
```

PostgreSQL builds an index for **every primary key**. It has to. Each time we insert an order, it must make sure that the ID isn't already taken, and reading the whole table for every `INSERT` would take forever.

`\di` lists the indexes in our database.

```text
\di
```

```text
                            List of relations
 Schema |              Name              | Type  |  Owner  |    Table
--------+--------------------------------+-------+---------+-------------
 public | customers_pkey                 | index | analyst | customers
 public | order_items_pkey               | index | analyst | order_items
 public | orders_pkey                    | index | analyst | orders
 public | products_pkey                  | index | analyst | products
 public | products_product_code_name_key | index | analyst | products
 public | regions_pkey                   | index | analyst | regions
 public | returns_pkey                   | index | analyst | returns
 public | states_pkey                    | index | analyst | states
(8 rows)
```

Eight indexes, and we didn't ask for any of them. Seven belong to our primary keys, and the eighth enforces the `UNIQUE` constraint of our catalogue.

Can you see what's missing? `order_items` has an index on `row_id`, its primary key. It has nothing for `order_id`.

> [!WARNING]
> PostgreSQL creates an index for a primary key and for a `UNIQUE` constraint. It **doesn't** create one for a foreign key. If we often search or join using a foreign key, the index is up to us.

## Creating an index

```sql
CREATE INDEX order_items_order_id_idx
ON order_items (order_id);
```

```text
CREATE INDEX
```

| Element | Description |
|---|---|
| `CREATE INDEX` | Create a new index. |
| `order_items_order_id_idx` | Its name. We're following our convention: the table, the column and `idx`. |
| `ON order_items` | The table it belongs to. |
| `(order_id)` | The column we want to look things up by. |

Let's ask for the plan again.

```sql
EXPLAIN (COSTS OFF)
SELECT * FROM order_items
WHERE order_id = 'US-2023-112326';
```

```text
                        QUERY PLAN
----------------------------------------------------------
 Index Scan using order_items_order_id_idx on order_items
   Index Cond: (order_id = 'US-2023-112326'::text)
(2 rows)
```

No more reading from cover to cover! 🎉 PostgreSQL looks the order up in our new index and goes straight to its three lines.

Does your plan say `Bitmap Index Scan` instead? Don't worry, that's our index at work too. We'll come back to it in a minute.

Our query hasn't changed at all. We didn't have to mention the index, and neither does Customer Service. PostgreSQL finds out which indexes exist and decides by itself whether one of them is worth using.

That goes for every query that looks for an order's lines, including our joins and the views we built in the previous lesson.

## Why not index everything?

If indexes are this good, why doesn't PostgreSQL put one on every column?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Because an index is a copy, and copies have to be **kept up to date**.

| An index... | What does that mean for us? |
|---|---|
| Speeds up searches | Queries that filter or join using its column find their rows faster. |
| Slows down changes | Every `INSERT`, `UPDATE` and `DELETE` has to update the index as well as the table. |
| Takes up space | It's stored on disk next to the table. |

An index also needs a column with **plenty of different values**. Think of `ship_mode`. Three out of every five orders travel in `Standard Class`, so an index would send PostgreSQL to more than half the table. It's quicker to read the whole thing, and PostgreSQL knows it. It would simply ignore our index.

> [!TIP]
> Good candidates for an index are the columns we search or join by **all the time**, such as foreign keys. If nobody ever filters by a column, leave it alone.

## Your turn!

Customer Service isn't the only department with a favourite search.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 1 — Find a customer's orders

Sales looks up the orders of a customer many times a day. Ask PostgreSQL how it finds Phillina's.

```sql
EXPLAIN (COSTS OFF)
SELECT * FROM orders
WHERE customer_id = 'PO-19195';
```

```text
                 QUERY PLAN
--------------------------------------------
 Seq Scan on orders
   Filter: (customer_id = 'PO-19195'::text)
(2 rows)
```

Another sequential scan. Create an index called `orders_customer_id_idx` that puts an end to it.

### Step 2 — Find a product's order lines

The Purchasing Department wants to know how well a product sells, so it searches `order_items` by `product_id`. Create an index called `order_items_product_id_idx` for them.

### Step 3 — Ask for the plan again

```sql
EXPLAIN (COSTS OFF)
SELECT * FROM orders
WHERE customer_id = 'PO-19195';
```

```text
                      QUERY PLAN
------------------------------------------------------
 Bitmap Heap Scan on orders
   Recheck Cond: (customer_id = 'PO-19195'::text)
   ->  Bitmap Index Scan on orders_customer_id_idx
         Index Cond: (customer_id = 'PO-19195'::text)
(4 rows)
```

Can you see the name of your index in the plan? Then PostgreSQL is using it.

> [!NOTE]
> A `Bitmap Index Scan` is a variation of the same idea. PostgreSQL first collects all the matching rows from the index and then fetches them from the table in one go. Depending on how much it knows about your data, you might see a plain `Index Scan` here instead. Both are good news.

## Check your work

Let's list the indexes that we created ourselves. They're the ones whose names end in `idx`.

```text
\di *_idx
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
                          List of relations
 Schema |            Name            | Type  |  Owner  |    Table
--------+----------------------------+-------+---------+-------------
 public | order_items_order_id_idx   | index | analyst | order_items
 public | order_items_product_id_idx | index | analyst | order_items
 public | orders_customer_id_idx     | index | analyst | orders
(3 rows)
```

Did you make a mistake in one of them? Remove it using `DROP INDEX` followed by its name, and create it again. Dropping an index never deletes any data. The rows stay safely in their table.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 Now we can answer Customer Service. With an index on the columns they search by, a hundred times more orders won't keep anybody waiting!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

We've closed the Harry Olson case. We've added the shipping modes, the addresses, the regions and their managers. Is there anything left in `staging` that our tables don't know?

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

If the answer is no, we don't need `staging` any more. But we're not going to delete three worksheets on a hunch. In the practical exercise, you'll **prove** that nothing is missing, and then you'll say goodbye to the staging area for good.
