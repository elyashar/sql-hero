# Practical Exercise: Finishing the Migration

You've just received an email from Superstore's Accounting department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Accounting Department\
> **Subject:** Do the figures add up?
>
> Hi!
>
> Could you finish importing the returns and check that our sales figures match the workbook? We've been told that two orders are waiting for review. How much of the difference do they account for?
>
> Please keep the original sales figures, even when an order was returned.
>
> Thanks!

## Your assignment

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

### Step 1 — Check the returns

The original **Returns** worksheet lives in `staging.returns`. The table we created to record actual returns is `public.returns`. Remember why the second table only has one column?

Write two queries before inserting anything.

- How many rows in `staging.returns` have `'Yes'` in the `returned` column?
- Are there any order IDs in `staging.returns` that don't exist in `public.orders`?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Compare your queries with the ones below.

```sql
SELECT COUNT(*) FROM staging.returns WHERE returned = 'Yes';
```

```text
 count
-------
   296
(1 row)
```

```sql
SELECT order_id FROM staging.returns
WHERE order_id NOT IN (SELECT order_id FROM orders);
```

```text
 order_id
----------
(0 rows)
```

That's a relief! Every order we're about to reference exists, including Anthony's. Our foreign key would have rejected the insert if we'd tried to record a return for a missing order.

### Step 2 — Import the returns

Start a transaction using `BEGIN;`. Write an `INSERT` statement that retrieves the order IDs marked `'Yes'` from `staging.returns` and inserts them into `public.returns`.

Remember Anthony's order? We've already recorded its return. How do we tell PostgreSQL to skip it?

> [!TIP]
> Use `ON CONFLICT (order_id) DO NOTHING`. If a statement fails and your prompt changes to `superstore=!>`, execute `ROLLBACK;` and start again from **Step 2**.

You should see the following response.

```text
INSERT 0 295
```

Let's check how many returns we have now.

```sql
SELECT COUNT(*) FROM public.returns;
```

```text
 count
-------
   296
(1 row)
```

### Step 3 — Compare the sales figures

Counting rows is a good start. But if we'd accidentally imported a sale worth `100` as `10`, would the number of rows tell us anything was wrong?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Let's use [`SUM`](https://www.postgresql.org/docs/17/functions-aggregate.html) to add up the values in a column. First, we'll calculate the figures we expect from the workbook, leaving out the two orders under review.

```sql
SELECT COUNT(*) AS lines, SUM(quantity) AS units, SUM(sales) AS sales
FROM staging.orders
WHERE order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
 lines | units |    sales
-------+-------+--------------
 10186 | 38622 | 2325452.4863
(1 row)
```

Now it's your turn. Write a query that calculates the same three figures using `order_items`. Do we need to exclude Harry's orders again?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

## Check your work

```sql
SELECT COUNT(*) AS lines, SUM(quantity) AS units, SUM(sales) AS sales
FROM order_items;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 lines | units |    sales
-------+-------+--------------
 10186 | 38622 | 2325452.4863
(1 row)
```

The figures match! We've got **10,186 lines**, **38,622 units** and the same total sales amount. The two orders under review never made it into `order_items`, so we didn't need a `WHERE` clause this time.

### What about the rest of the money?

Let's calculate the total sales amount for the **entire** worksheet.

```sql
SELECT SUM(sales) AS sales FROM staging.orders;
```

```text
    sales
--------------
 2326534.3543
(1 row)
```

Now change the `NOT IN` condition from Step 3 to `IN` so we can see how much belongs to the two orders we're investigating.

```sql
SELECT SUM(sales) AS sales
FROM staging.orders
WHERE order_id IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
  sales
----------
 1081.868
(1 row)
```

There's our answer for Accounting! The difference is **1,081.868**. We've kept the workbook's precision throughout the calculation.

| Where are the sales recorded? | Amount |
|---|---:|
| Migrated order items | 2,325,452.4863 |
| Eight lines waiting for review | 1,081.8680 |
| **Original workbook** | **2,326,534.3543** |

> [!NOTE]
> These figures add up the **Sales** column. We've kept the original sale when recording a return. The workbook doesn't tell us how much money was refunded.

If your totals match and you've got 296 returns, execute `COMMIT;`. Otherwise, execute `ROLLBACK;` and investigate the difference before trying again.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

🎉 You've just migrated Superstore's workbook into PostgreSQL!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

All three worksheets are available in `staging`, including the regional managers and shipping details. Our five tables in `public` now contain **804 customers**, **1,894 catalogue entries**, **5,109 orders**, **10,186 order items** and **296 returns**. The two orders awaiting confirmation are still in staging.

We've spent quite some time getting information **into** our database. After a quick quiz, we'll start finding out what we can get **out of it**!
