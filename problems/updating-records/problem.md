# Updating Records

Good news! Sales has confirmed that **Lycoris Saunders** and **Vivek Sundaresam** both belong to the **Consumer** segment. We already have their customer IDs and names in our database. All we need to do is change the value of one column in two records.

Could we use `INSERT` again? Remember what happened when we tried to insert Darren Powers twice? We'd run into exactly the same problem with Lycoris and Vivek. Their customer IDs already exist!

## The UPDATE statement

To modify an existing record, we use the [`UPDATE` statement](https://www.postgresql.org/docs/17/sql-update.html). Here's how we can change a column for the rows that meet a particular condition.

```text
UPDATE table_name
SET column_name = new_value
WHERE condition;
```

| Clause | Meaning |
|---|---|
| `UPDATE` | Which table do we want to modify? |
| `SET` | Which column do we want to change and what should its new value be? |
| `WHERE` | Which rows do we want to modify? |

That last one looks familiar, doesn't it? We can use the very same condition to **find** a record and to **update** it.

## Your turn!

### Step 1 — Find Lycoris

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's start with Lycoris. Her customer ID is `LS-17230`, so we can use it to retrieve her record.

```sql
SELECT *
FROM customers
WHERE customer_id = 'LS-17230';
```

```text
 customer_id |       name       | segment
-------------+------------------+---------
 LS-17230    | Lycoris Saunders |
(1 row)
```

Remember why the segment appears blank? We're in a new `psql` session, so we're back to the default way of displaying `NULL` values.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Why did we use Lycoris's customer ID instead of her name? Think back to the five Harry Olsons we found in the **Orders** worksheet. Our **primary key** guarantees that this condition can match at most one customer.

### Step 2 — Update her segment

Let's keep the `WHERE` clause exactly as it is and replace the first two lines of our query.

```sql
UPDATE customers
SET segment = 'Consumer'
WHERE customer_id = 'LS-17230';
```

```text
UPDATE 1
```

The `1` tells us that PostgreSQL updated one row. Let's run our original query again.

```sql
SELECT *
FROM customers
WHERE customer_id = 'LS-17230';
```

```text
 customer_id |       name       | segment
-------------+------------------+----------
 LS-17230    | Lycoris Saunders | Consumer
(1 row)
```

🎉 You've just updated your first record!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

### What if we forgot the WHERE clause?

Imagine we executed just the first two lines of our `UPDATE` statement and added a semicolon after `'Consumer'`. Would PostgreSQL complain?

> [!WARNING]
> An `UPDATE` statement without a `WHERE` clause applies to **every row in the table**. We'd end up moving all seven customers to the Consumer segment, including Jack O'Briant, who belongs to Corporate!

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

Would our `CHECK` constraint save us? Unfortunately, `Consumer` is a perfectly valid segment. PostgreSQL has no way of knowing which customers the Sales department asked us to update.

> [!TIP]
> Before updating records, run a `SELECT` with the same `WHERE` clause and check the results. If you see someone you weren't expecting, fix the condition before proceeding.

### Step 3 — Update Vivek's segment

Your turn! Vivek's customer ID is `VS-21820`. Retrieve his record first, then update his segment to `Consumer`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Compare your statements with the ones below. If you've already updated Vivek's record, you can move on to the next section.

```sql
SELECT *
FROM customers
WHERE customer_id = 'VS-21820';
```

```sql
UPDATE customers
SET segment = 'Consumer'
WHERE customer_id = 'VS-21820';
```

```text
UPDATE 1
```

## Could we have updated both customers at once?

Remember the [`IN` operator](https://www.postgresql.org/docs/17/functions-comparisons.html#FUNCTIONS-COMPARISONS-IN-SCALAR) we used when defining our `CHECK` constraint? We can also use it in a `WHERE` clause. Let's see which customers the following query returns.

```sql
SELECT *
FROM customers
WHERE customer_id IN ('LS-17230', 'VS-21820');
```

```text
 customer_id |       name       | segment
-------------+------------------+----------
 LS-17230    | Lycoris Saunders | Consumer
 VS-21820    | Vivek Sundaresam | Consumer
(2 rows)
```

We could have used this same condition in a single `UPDATE` statement. There's no need to run the following example, as we've already updated both customers.

```sql
UPDATE customers
SET segment = 'Consumer'
WHERE customer_id IN ('LS-17230', 'VS-21820');
```

> [!NOTE]
> If you did run it, you probably saw `UPDATE 2`. PostgreSQL counts both rows even though their segments were already set to `Consumer`.

## Check your work

Let's run the query we originally used to answer the email from Sales.

```sql
SELECT customer_id, name
FROM customers
WHERE segment IS NULL;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id | name
-------------+------
(0 rows)
```

This time, **zero rows** is exactly what we were hoping for! All seven customers now have a segment assigned.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

Imagine a colleague adds a test customer to our database and forgets to remove it. Could we get rid of the record by setting its segment to `NULL`?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We'd still have a customer ID and a name in our table. How do we remove the **entire row**?
