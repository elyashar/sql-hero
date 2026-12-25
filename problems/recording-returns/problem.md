# Recording Returns

Did you find any orders marked as `No`? There are **296 rows** in the **Returns** worksheet of our [Superstore Excel workbook](../../downloads/superstore.xls). Every single one of them says `Yes`!

| Order ID | Returned |
|---|---|
| US-2023-100762 | Yes |
| US-2023-100867 | Yes |
| US-2023-102652 | Yes |

Here's a question. If we covered the **Returned** column with a piece of paper, would we lose any information?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We'd still have a list of all the orders recorded as returned. In our first diagram, we included a `returned` column of type `BOOLEAN`. Now that we've inspected the worksheet, we can simplify our design. We'll record a return by adding the order's ID to a table called `returns`.

## How many returns can an order have?

In the workbook, each returned order appears only once. An order can have **zero or one** matching record in `returns`. Every record in `returns` must belong to **exactly one** order.

```mermaid
erDiagram
    accTitle: An order can have at most one return
    orders ||--o| returns : has
    orders {
        string order_id PK
    }
    returns {
        string order_id PK, FK
    }
```

This is an **optional one-to-one relationship**. Notice the little circle and the single vertical line next to `returns`. What do you think those two labels, **PK** and **FK**, are doing next to the very same column?

<p align="center"><img src="../../assets/primary-key-cat.png" width="230" alt="The SQL Hero cat raises a giant golden key like a sword."></p>

## Your turn!

### Step 1 — Create the returns table

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
CREATE TABLE returns (
    order_id TEXT PRIMARY KEY REFERENCES orders (order_id)
);
```

```text
CREATE TABLE
```

That has to be the shortest table definition we've written so far! Our only column has two jobs.

- As a **foreign key**, `order_id` prevents us from recording a return for an order that doesn't exist in `orders`.
- As a **primary key**, `order_id` prevents us from recording the same return twice.

> [!NOTE]
> The workbook tells us which orders were returned. It doesn't tell us which particular products came back, how many units were returned or when it happened. We'd need more information to track individual returns.

### Step 2 — Try recording a return

Imagine Phillina phones us to return her first order. This is just an experiment. Her order doesn't appear in the **Returns** worksheet, so we don't want to keep this change.

Start a transaction and make sure you see the asterisk in your prompt before continuing.

```sql
BEGIN;
```

```sql
INSERT INTO returns (order_id)
VALUES ('US-2023-112326');
```

```text
INSERT 0 1
```

Let's see how we'd answer the question “Which orders have been returned?”

```sql
SELECT * FROM returns;
```

```text
    order_id
----------------
 US-2023-112326
(1 row)
```

### Step 3 — Try recording the same return twice

What would happen if another member of staff picked up the phone and recorded Phillina's return again? Execute the same `INSERT` statement a second time.

```sql
INSERT INTO returns (order_id)
VALUES ('US-2023-112326');
```

```text
ERROR:  duplicate key value violates unique constraint "returns_pkey"
DETAIL:  Key (order_id)=(US-2023-112326) already exists.
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

Which constraint stopped us? The order exists, so the foreign key is perfectly happy. It's the **primary key** that prevents the second record from being inserted.

### Step 4 — Undo the experiment

Our transaction is now in an error state. Let's discard the whole experiment, including the first successful insert.

```sql
ROLLBACK;
```

```text
ROLLBACK
```

## Check your work

```sql
SELECT * FROM returns;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 order_id
----------
(0 rows)
```

Perfect! We've got an empty table ready for our first real return. An empty table here simply means we haven't migrated any returns yet.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We've created all five tables from our original diagram. Could you take a real order from the workbook, find its customer, add its products and record its return?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Superstore's IT department has just the order for you!
