# Protecting Related Records

We've created our first relationship between two tables. Let's see whether it actually works!

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

## A customer who doesn't exist

Phillina's customer ID is `PO-19195`. Imagine we accidentally swap the last two digits and type `PO-19159` instead. Both IDs are valid pieces of text, so how would PostgreSQL know we'd made a mistake?

Let's try inserting a **test order** using the incorrect ID.

```sql
INSERT INTO orders (order_id, customer_id, order_date)
VALUES ('TEST-001', 'PO-19159', '2023-01-04');
```

```text
ERROR:  insert or update on table "orders" violates foreign key constraint "orders_customer_id_fkey"
DETAIL:  Key (customer_id)=(PO-19159) is not present in table "customers".
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

Read the last line of the error message. PostgreSQL looked for `PO-19159` in `customers` and couldn't find it, so it rejected the entire order. We don't need to delete `TEST-001` because it was never inserted.

Keeping references between tables valid is known as [**referential integrity**](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-FK).

> [!NOTE]
> What if we'd accidentally typed Darren Powers' ID instead? PostgreSQL would have accepted it! A foreign key can verify that the customer **exists**, but it can't tell us whether we picked the **right customer**.

## What if we delete the customer?

Imagine someone deletes Phillina's record from `customers`. Her order would still refer to `PO-19195`, but we'd have no way of finding out who that was. Would our foreign key protect us in this direction as well?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Remember Melanie? Let's start a transaction before trying anything.

```sql
BEGIN;
```

Make sure you see the asterisk in `superstore=*>`. Now try deleting Phillina.

```sql
DELETE FROM customers
WHERE customer_id = 'PO-19195';
```

```text
ERROR:  update or delete on table "customers" violates foreign key constraint "orders_customer_id_fkey" on table "orders"
DETAIL:  Key (customer_id)=(PO-19195) is still referenced from table "orders".
```

The last error told us a customer was **missing**. This time PostgreSQL is telling us that an order still **references** the customer we're trying to delete.

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

The prompt should now read `superstore=!>`. End the failed transaction before continuing.

```sql
ROLLBACK;
```

```text
ROLLBACK
```

> [!WARNING]
> The foreign key prevented the deletion in our example. PostgreSQL also lets us configure other behaviours, such as [`ON DELETE CASCADE`](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-FK), which would automatically delete the customer's orders as well. We want to keep Superstore's order history, so we've left the default behaviour in place.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

Let's add two more orders from the **Orders** worksheet. Take a look at **Row IDs 3719 and 2575** in your [Superstore Excel workbook](../../downloads/superstore.xls).

| order_id | customer_id | order_date | ship_date |
|---|---|---|---|
| US-2024-110891 | PO-19195 | 2024-11-20 | 2024-11-24 |
| US-2024-165512 | VS-21820 | 2024-05-24 | 2024-05-26 |

One belongs to Phillina and the other to Vivek Sundaresam. Can you add both orders using a single `INSERT` statement? Do we need to insert either customer again?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Compare your statement with the one below. If you've already added both orders, skip this command.

```sql
INSERT INTO orders (order_id, customer_id, order_date, ship_date)
VALUES
    ('US-2024-110891', 'PO-19195', '2024-11-20', '2024-11-24'),
    ('US-2024-165512', 'VS-21820', '2024-05-24', '2024-05-26');
```

```text
INSERT 0 2
```

## Check your work

Let's retrieve our orders, starting with the oldest one.

```sql
SELECT order_id, customer_id, order_date
FROM orders
ORDER BY order_date;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | customer_id | order_date
----------------+-------------+------------
 US-2023-112326 | PO-19195    | 2023-01-04
 US-2024-165512 | VS-21820    | 2024-05-24
 US-2024-110891 | PO-19195    | 2024-11-20
(3 rows)
```

Did you notice the new line at the end of our query? [`ORDER BY order_date`](https://www.postgresql.org/docs/17/queries-order.html) asks PostgreSQL to sort the results by date. We'll explore sorting in more detail later.

Look at the first and last rows. Phillina's customer ID appears twice in `orders` and only once in `customers`. There's our **one-to-many relationship** in action!

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

Judging by their orders, Vivek and Phillina have similar taste in office furniture. Take a look at the **Product ID** on **Row IDs 2575 and 3719**. Notice anything interesting?

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

How many times should we store the details of that chair?
