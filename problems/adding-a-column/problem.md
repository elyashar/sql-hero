# Adding a Column

Here's the email that arrived while we were busy with Harry. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Logistics Department\
> **Subject:** How do we ship?
>
> Hi!
>
> We're renegotiating our contracts with the couriers, and we need two figures for each **shipping mode**. How many orders used it, and how many days did those orders take to leave the warehouse, on average?
>
> Thanks!

The days are easy. We've subtracted `order_date` from `ship_date` before. The shipping mode is another story.

## Something's missing

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's ask PostgreSQL to describe our `orders` table.

```text
\d orders
```

```text
                Table "public.orders"
   Column    | Type | Collation | Nullable | Default
-------------+------+-----------+----------+---------
 order_id    | text |           | not null |
 customer_id | text |           | not null |
 order_date  | date |           | not null |
 ship_date   | date |           |          |
Indexes:
    "orders_pkey" PRIMARY KEY, btree (order_id)
Check constraints:
    "orders_check" CHECK (ship_date >= order_date)
Foreign-key constraints:
    "orders_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
Referenced by:
    TABLE "order_items" CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(order_id)
    TABLE "returns" CONSTRAINT "returns_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(order_id)
```

Four columns, and none of them knows how an order was shipped.

The worksheet does, though. Here's Phillina's first order.

```sql
SELECT row_id, order_id, ship_date, ship_mode
FROM staging.orders
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

```text
 row_id |    order_id    | ship_date  |   ship_mode
--------+----------------+------------+----------------
      2 | US-2023-112326 | 2023-01-08 | Standard Class
      3 | US-2023-112326 | 2023-01-08 | Standard Class
      4 | US-2023-112326 | 2023-01-08 | Standard Class
(3 rows)
```

When we designed `orders`, nobody was asking about shipping, so we left `ship_mode` behind. That wasn't a mistake. A database is **never finished**. The business changes, people ask new questions, and the design has to keep up.

<p align="center"><img src="../../assets/blueprint-cat.png" width="300" alt="The SQL Hero cat sketches three connected database tables on a blueprint."></p>

The good news? We don't have to start again. We met `ALTER TABLE` when we added constraints to `customers`. It can do a lot more than that.

## Where does the new column belong?

Phillina's order has three lines, and all three say `Standard Class`. That makes sense. A whole order travels in the same parcel.

Is that true for every order? Let's look for orders whose lines disagree.

```sql
SELECT order_id
FROM staging.orders
GROUP BY order_id
HAVING COUNT(DISTINCT ship_mode) > 1;
```

```text
 order_id
----------
(0 rows)
```

Not a single one. The shipping mode is a fact about the **order**, not about each of its lines. It belongs in `orders`.

## Adding the column

```sql
ALTER TABLE orders
ADD COLUMN ship_mode TEXT;
```

```text
ALTER TABLE
```

| Element | Description |
|---|---|
| `ALTER TABLE orders` | Modify our existing table. |
| `ADD COLUMN` | Add a new column. |
| `ship_mode` | The name of the column. |
| `TEXT` | Its data type, exactly as we'd write it in `CREATE TABLE`. |

Let's see what our orders look like now.

```sql
SELECT * FROM orders
ORDER BY order_id
LIMIT 3;
```

```text
    order_id    | customer_id | order_date | ship_date  | ship_mode
----------------+-------------+------------+------------+-----------
 CA-2023-100867 | EH-14125    | 2023-10-19 | 2023-10-24 |
 CA-2023-107153 | GZ-14545    | 2023-09-28 | 2023-10-03 |
 CA-2023-115238 | JW-15220    | 2023-01-21 | 2023-01-24 |
(3 rows)
```

The column is there, and it's **empty**. PostgreSQL has made room for the shipping mode in all 5,111 orders, but it can't guess the values. Every one of them is `NULL`.

## Filling the column

We know how to change values using `UPDATE`. So far, though, we've always written the new value ourselves, and every row we updated received the same one.

This time, each order needs **its own** value, and those values live in another table. That's what [`UPDATE ... FROM`](https://www.postgresql.org/docs/17/sql-update.html) is for.

```sql
UPDATE orders AS o
SET ship_mode = s.ship_mode
FROM staging.orders AS s
WHERE o.order_id = s.order_id;
```

```text
UPDATE 5111
```

All 5,111 orders in one go! Let's break down the statement.

| Element | Description |
|---|---|
| `UPDATE orders AS o` | The table we're changing. |
| `SET ship_mode = s.ship_mode` | Copy the shipping mode from the worksheet. |
| `FROM staging.orders AS s` | The table we're reading the new values from. |
| `WHERE o.order_id = s.order_id` | How to pair each order with its lines in the worksheet. |

It's a join in disguise. The `WHERE` clause does the job that `ON` does in a `JOIN`.

> [!NOTE]
> The column we're setting is written **without** its alias. PostgreSQL already knows it belongs to the table we're updating, and `SET o.ship_mode` would give us an error.

Most orders have several lines in the worksheet, so PostgreSQL finds several candidates for the same order and simply uses one of them. That's fine here, because we've just checked that the lines of an order always agree.

> [!WARNING]
> Don't skip that check. If the lines of an order disagreed, `UPDATE ... FROM` wouldn't complain. It would pick one of the values and we'd never know which.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

Did it work?

```sql
SELECT ship_mode, COUNT(*) AS orders
FROM orders
GROUP BY ship_mode
ORDER BY orders DESC;
```

```text
   ship_mode    | orders
----------------+--------
 Standard Class |   3068
 Second Class   |    982
 First Class    |    795
 Same Day       |    266
(4 rows)
```

Four shipping modes and no empty group. Every order has been filled in.

## Why not NOT NULL from the start?

Every order has a shipping mode, so the column should be mandatory. Couldn't we have said so when we added it? Let's try with another column.

```sql
ALTER TABLE orders
ADD COLUMN courier TEXT NOT NULL;
```

```text
ERROR:  column "courier" of relation "orders" contains null values
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

PostgreSQL has refused, and nothing has been added. A new column starts out full of `NULL`s, and `NOT NULL` doesn't allow a single one. Our 5,111 existing orders would break the rule straight away.

That's why changes like this one are made in three moves.

| Move | What do we do? |
|---|---|
| 1. **Add** | Create the column and let it accept `NULL` for now. |
| 2. **Fill** | Give every existing row its value. |
| 3. **Protect** | Add the constraints, now that every row can meet them. |

We've made the first two. The third one is yours.

## Your turn!

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 1 — Make the shipping mode mandatory

Add a `NOT NULL` constraint to `ship_mode`. We did the same thing for the customer's name a long time ago.

### Step 2 — Only accept the four shipping modes

Add a `CHECK` constraint called `orders_ship_mode_check`. It should only accept `Standard Class`, `Second Class`, `First Class` and `Same Day`.

Remember the constraint that protects our customers' segments? This one's its twin.

### Step 3 — Try to break it

Let's see whether your constraints are doing their job.

```sql
UPDATE orders
SET ship_mode = 'Teleport'
WHERE order_id = 'US-2023-112326';
```

```text
ERROR:  new row for relation "orders" violates check constraint "orders_ship_mode_check"
DETAIL:  Failing row contains (US-2023-112326, PO-19195, 2023-01-04, 2023-01-08, Teleport).
```

No teleporting! 😄 What about no shipping mode at all?

```sql
UPDATE orders
SET ship_mode = NULL
WHERE order_id = 'US-2023-112326';
```

```text
ERROR:  null value in column "ship_mode" of relation "orders" violates not-null constraint
DETAIL:  Failing row contains (US-2023-112326, PO-19195, 2023-01-04, 2023-01-08, null).
```

Both changes have been rejected, so Phillina's order is still travelling in `Standard Class`.

### Step 4 — Answer Logistics

Write a query that returns one row for each shipping mode, with the number of orders and the average number of days between the order date and the ship date. Round the average to one decimal place.

Here's what you should get.

```text
   ship_mode    | orders | avg_days
----------------+--------+----------
 Standard Class |   3068 |      5.0
 Second Class   |    982 |      3.2
 First Class    |    795 |      2.2
 Same Day       |    266 |      0.0
(4 rows)
```

`Same Day` really does mean the same day. And three out of every five orders travel in `Standard Class`, which takes five days to leave the warehouse.

## Check your work

Ask PostgreSQL to describe the table again.

```text
\d orders
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
                Table "public.orders"
   Column    | Type | Collation | Nullable | Default
-------------+------+-----------+----------+---------
 order_id    | text |           | not null |
 customer_id | text |           | not null |
 order_date  | date |           | not null |
 ship_date   | date |           |          |
 ship_mode   | text |           | not null |
Indexes:
    "orders_pkey" PRIMARY KEY, btree (order_id)
Check constraints:
    "orders_check" CHECK (ship_date >= order_date)
    "orders_ship_mode_check" CHECK (ship_mode = ANY (ARRAY['Standard Class'::text, 'Second Class'::text, 'First Class'::text, 'Same Day'::text]))
Foreign-key constraints:
    "orders_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
Referenced by:
    TABLE "order_items" CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(order_id)
    TABLE "returns" CONSTRAINT "returns_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(order_id)
```

Compare this with the description at the top of the lesson. There's a fifth column, it's `not null`, and a second check constraint has appeared at the bottom.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 You've just changed a table that already held thousands of rows, and you didn't lose a single one!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

Logistics liked the figures so much that they've replied with another question. Which **region** do our orders go to, and who's the **regional manager** responsible for each of them?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We imported four regional managers a long time ago, and they've been waiting in `staging.people` ever since. Should the region become another column of `orders`? Not so fast. In the next lesson, we'll ask ourselves where it really belongs.
