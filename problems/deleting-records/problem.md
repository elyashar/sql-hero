# Deleting Records

Open the **Orders** worksheet in your [Superstore Excel workbook](../../downloads/superstore.xls) and take a look at **Row ID 17**. We've found our next customer!

| Customer ID | Customer Name | Segment |
|---|---|---|
| MS-17830 | Melanie Seite | Consumer |

Now imagine a colleague has been testing the migration using Melanie's details. Just as you're about to add her to the database, you receive the following email.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** Please remove my test customer
>
> Hi!
>
> I used Melanie Seite's name to test the import programme and forgot to remove the test record. The customer ID I used was `TEST-017`. Could you delete it when you get a chance?
>
> Please keep Melanie's real record. Thanks!

## Two Melanie Seites?

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's recreate the situation described in the email. We'll add Melanie's real record and our colleague's test record in a single statement. The second row is **made up for this exercise**.

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES
    ('MS-17830', 'Melanie Seite', 'Consumer'),
    ('TEST-017', 'Melanie Seite', 'Consumer');
```

```text
INSERT 0 2
```

Imagine we didn't know either customer ID. How could we find Melanie?

```sql
SELECT *
FROM customers
WHERE name = 'Melanie Seite';
```

```text
 customer_id |     name      | segment
-------------+---------------+----------
 MS-17830    | Melanie Seite | Consumer
 TEST-017    | Melanie Seite | Consumer
(2 rows)
```

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Same name, same segment, two different customer IDs. What would happen if we used this very same `WHERE` clause to delete the test record? 😱

## The DELETE statement

We use [`DELETE`](https://www.postgresql.org/docs/17/sql-delete.html) to remove entire rows from a table.

```text
DELETE FROM table_name
WHERE condition;
```

Notice that we don't need to specify any column names after `DELETE`. When we delete a customer, we remove their ID, name and segment together.

> [!WARNING]
> Without a `WHERE` clause, `DELETE` removes **every row** from the table. The table itself, along with its columns and constraints, would still exist. It would just be empty!

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

### Step 1 — Find the test record

Let's put the advice from the previous lesson into practice. Before deleting anything, retrieve the record we intend to remove using the customer ID from the email.

```sql
SELECT *
FROM customers
WHERE customer_id = 'TEST-017';
```

```text
 customer_id |     name      | segment
-------------+---------------+----------
 TEST-017    | Melanie Seite | Consumer
(1 row)
```

Perfect! We've found exactly one record and its ID matches the one our colleague sent us.

### Step 2 — Delete the test record

Can you turn the previous query into a `DELETE` statement? Keep the `WHERE` clause exactly as it is.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Here's what your statement should look like. If you've already deleted the test record, skip this command.

```sql
DELETE FROM customers
WHERE customer_id = 'TEST-017';
```

```text
DELETE 1
```

One row deleted! What would happen if we executed the same statement again? Go ahead and try it.

```sql
DELETE FROM customers
WHERE customer_id = 'TEST-017';
```

```text
DELETE 0
```

Is that an error? No! The statement is perfectly valid. PostgreSQL simply couldn't find any customers matching our condition this time around.

## Check your work

We've confirmed that the test record is gone. But there's one more thing our colleague asked us to do. Did we keep Melanie's real record?

```sql
SELECT *
FROM customers
WHERE name = 'Melanie Seite';
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |     name      | segment
-------------+---------------+----------
 MS-17830    | Melanie Seite | Consumer
(1 row)
```

There she is! Take a moment to compare her customer ID with **Row ID 17** in the workbook. We now have **eight customers** in our database.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

What if we'd accidentally deleted Melanie's real record? Could we press **Ctrl+Z** and get it back? 🤔

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next lesson, we'll learn how to inspect the results of a change **before** deciding whether to keep it.
