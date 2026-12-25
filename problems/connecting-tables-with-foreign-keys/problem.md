# Connecting Tables with Foreign Keys

In the previous lesson, we decided that every order should tell us who placed it. Let's take another look at Phillina's order from **4 January 2023**.

| order_id | customer_id | order_date | ship_date |
|---|---|---|---|
| US-2023-112326 | PO-19195 | 2023-01-04 | 2023-01-08 |

We've already stored `PO-19195` in our `customers` table. How do we tell PostgreSQL that the value we put in `orders.customer_id` has to exist in `customers.customer_id`?

<p align="center"><img src="../../assets/primary-key-cat.png" width="230" alt="The SQL Hero cat raises a giant golden key like a sword."></p>

## What's a foreign key?

A [**foreign key**](https://www.postgresql.org/docs/17/tutorial-fk.html) is a column or a combination of columns that references a key in another table. In our example, the same customer ID plays two different roles.

| Column | What does it do? |
|---|---|
| `customers.customer_id` | Identifies a customer. It's the **primary key** of `customers`. |
| `orders.customer_id` | Tells us which customer placed the order. It's a **foreign key** in `orders`. |

Notice that we're writing the name of the table followed by a dot and the name of the column. This comes in handy when two tables have columns with the same name.

Would giving both columns the same name be enough to connect the tables? Unfortunately, PostgreSQL isn't going to read our minds. We'll have to tell it what the relationship is!

## Your turn!

### Step 1 — Find our customer

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Before creating any orders, let's make sure we can find Phillina.

```sql
SELECT customer_id, name
FROM customers
WHERE customer_id = 'PO-19195';
```

```text
 customer_id |     name
-------------+---------------
 PO-19195    | Phillina Ober
(1 row)
```

### Step 2 — Create the orders table

We're going to use four columns. We already know the order date when a customer places an order, but we might have to wait a few days to find out when it ships. Which of our columns should allow `NULL`?

<p align="center"><img src="../../assets/blueprint-cat.png" width="300" alt="The SQL Hero cat sketches three connected database tables on a blueprint."></p>

Execute the following statement.

```sql
CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL REFERENCES customers (customer_id),
    order_date DATE NOT NULL,
    ship_date DATE,
    CHECK (ship_date >= order_date)
);
```

```text
CREATE TABLE
```

Let's take a closer look at the second column.

```sql
customer_id TEXT NOT NULL REFERENCES customers (customer_id)
```

- `TEXT` allows us to store an ID such as `PO-19195`.
- `NOT NULL` means we can't leave the customer ID out.
- [`REFERENCES customers (customer_id)`](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-FK) tells PostgreSQL where to look for that ID.

The **primary key** of this new table is `order_id`. If we made `customer_id` the primary key instead, how many orders would Phillina be allowed to place? Just one! 😅

### Can a CHECK constraint use two columns?

Have another look at the last line of our table definition.

```sql
CHECK (ship_date >= order_date)
```

We don't want to record an order as shipped **before** it was placed. The `>=` operator means **greater than or equal to**, so shipping on the same day is perfectly fine.

> [!NOTE]
> We left `ship_date` optional. If the order hasn't shipped yet, the comparison with `NULL` gives us an unknown result. A `CHECK` constraint rejects a row when its condition is **false**, so PostgreSQL will accept an order without a shipping date.

### Step 3 — Insert Phillina's order

Open the **Orders** worksheet in your [Superstore Excel workbook](../../downloads/superstore.xls) and look at **Row IDs 2, 3 and 4**. How many times should we execute the following statement?

```sql
INSERT INTO orders (order_id, customer_id, order_date, ship_date)
VALUES
    ('US-2023-112326', 'PO-19195', '2023-01-04', '2023-01-08');
```

```text
INSERT 0 1
```

Just once! All three products were purchased in the same order. We'll store the individual products a little later.

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

> [!TIP]
> We're writing [dates](https://www.postgresql.org/docs/17/datatype-datetime.html#DATATYPE-DATETIME-INPUT-DATES) using the `YYYY-MM-DD` format. Is `04/01/2023` the fourth of January or the first of April? That depends on who's reading it. Writing `2023-01-04` avoids the confusion.

## Check your work

Remember Phillina's phone call? Let's see whether we can finally answer her question without opening Excel.

```sql
SELECT order_id, order_date, ship_date
FROM orders
WHERE customer_id = 'PO-19195';
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | order_date | ship_date
----------------+------------+------------
 US-2023-112326 | 2023-01-04 | 2023-01-08
(1 row)
```

Her order was shipped on **8 January 2023**. We've just retrieved the answer from our very own database! 🎉

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

What would happen if we tried to insert an order for a customer who doesn't exist? And could we delete Phillina now that one of our orders depends on her?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Let's put our foreign key to the test!
