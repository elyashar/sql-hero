# Transactions and Rollbacks

Imagine you've just executed a `DELETE` statement. PostgreSQL responds with `DELETE 1` and, a split second later, you realise you've copied the wrong customer ID. You've just deleted Melanie's real record! 😱

Can we undo what we've just done? Well, that depends on what we did **before** executing the statement.

## What's a transaction?

A [**transaction**](https://www.postgresql.org/docs/17/tutorial-transactions.html) allows us to group several SQL statements together and treat them as a single unit. We can either keep all the changes or discard them all.

Imagine transferring $100 from one bank account to another. We need to subtract $100 from the first account and add $100 to the second one. What if the first operation succeeds but the second one fails? Where did our money go?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We'd want **both operations to succeed or neither of them to take effect**. That's exactly what a transaction allows us to do.

| Statement | What does it do? |
|---|---|
| [`BEGIN;`](https://www.postgresql.org/docs/17/sql-begin.html) | Starts a transaction. |
| [`ROLLBACK;`](https://www.postgresql.org/docs/17/sql-rollback.html) | Discards the changes made during the transaction and ends it. |
| [`COMMIT;`](https://www.postgresql.org/docs/17/sql-commit.html) | Saves the changes made during the transaction and ends it. |

## Haven't we been saving our changes?

We've been inserting, updating and deleting records without ever typing `COMMIT;`. How come all our changes are still there?

By default, `psql` has [**autocommit**](https://www.postgresql.org/docs/17/app-psql.html#APP-PSQL-VARIABLES-AUTOCOMMIT) enabled. When we execute a statement on its own, outside an explicit transaction, PostgreSQL automatically commits it if it succeeds.

> [!WARNING]
> You can't undo a change that's already been committed by typing `ROLLBACK;` afterwards. If you want to review your changes first, start the transaction **before** making them.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Let's bring Melanie back!

### Step 1 — Start a transaction

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

First, make sure Melanie is still there.

```sql
SELECT * FROM customers
WHERE customer_id = 'MS-17830';
```

```text
 customer_id |     name      | segment
-------------+---------------+----------
 MS-17830    | Melanie Seite | Consumer
(1 row)
```

This time we'll deliberately delete her record and then undo the deletion. Before we touch anything, execute the following statement.

```sql
BEGIN;
```

```text
BEGIN
```

Take a closer look at your prompt. Can you spot the asterisk?

```text
superstore=*>
```

That `*` tells us we're inside a transaction. **Make sure you see it before continuing.** Stay in this same `psql` session throughout the experiment.

### Step 2 — Delete Melanie's record

```sql
DELETE FROM customers
WHERE customer_id = 'MS-17830';
```

```text
DELETE 1
```

Let's check whether we can still find her.

```sql
SELECT * FROM customers
WHERE customer_id = 'MS-17830';
```

```text
 customer_id | name | segment
-------------+------+---------
(0 rows)
```

She's gone! We can already see the effect of our `DELETE` statement in our own session, even though we haven't committed the change.

### Step 3 — Undo the deletion

```sql
ROLLBACK;
```

```text
ROLLBACK
```

The asterisk has disappeared. Let's run the very same query again.

```sql
SELECT * FROM customers
WHERE customer_id = 'MS-17830';
```

```text
 customer_id |     name      | segment
-------------+---------------+----------
 MS-17830    | Melanie Seite | Consumer
(1 row)
```

Welcome back, Melanie! 🥳

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## Your turn!

Open the **Orders** worksheet in your [Superstore Excel workbook](../../downloads/superstore.xls). Our next two customers are **Anthony Jacobs** and **Seth Vernon**.

| Row ID | Customer ID | Customer Name | Segment |
|---|---|---|---|
| 19 | AJ-10780 | Anthony Jacobs | Corporate |
| 21 | SV-20365 | Seth Vernon | Consumer |

Let's add them in two separate statements. This time we'd like to keep both records, provided we've entered their details correctly.

### Step 1 — Add both customers

```sql
BEGIN;
```

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('AJ-10780', 'Anthony Jacobs', 'Corporate');
```

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('SV-20365', 'Seth Vernon', 'Consumer');
```

Each `INSERT` should return `INSERT 0 1`. What would happen to Anthony's record if we executed `ROLLBACK;` at this point? Remember that both statements belong to the same transaction!

### Step 2 — Review your changes

```sql
SELECT *
FROM customers
WHERE customer_id IN ('AJ-10780', 'SV-20365');
```

```text
 customer_id |      name      |  segment
-------------+----------------+-----------
 AJ-10780    | Anthony Jacobs | Corporate
 SV-20365    | Seth Vernon    | Consumer
(2 rows)
```

Compare both rows with the workbook. If you spot a mistake, execute `ROLLBACK;` and start again from **Step 1 — Add both customers**.

> [!NOTE]
> If a statement fails and your prompt changes to `superstore=!>`, the transaction is in an error state. Execute `ROLLBACK;` before trying again. Any successful inserts you made in that transaction will also be discarded.

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

### Step 3 — Keep your changes

Everything looks good? Let's make it official!

```sql
COMMIT;
```

```text
COMMIT
```

## Check your work

Exit `psql` using `\q` and reconnect from your Linux terminal. Let's make sure we can still find Melanie, Anthony and Seth in a **new session**.

```bash
psql -U analyst -d superstore
```

```sql
SELECT *
FROM customers
WHERE customer_id IN ('MS-17830', 'AJ-10780', 'SV-20365');
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |      name      |  segment
-------------+----------------+-----------
 MS-17830    | Melanie Seite  | Consumer
 AJ-10780    | Anthony Jacobs | Corporate
 SV-20365    | Seth Vernon    | Consumer
(3 rows)
```

Melanie is still with us because we rolled back the deletion. Anthony and Seth are here because we committed both inserts. We now have **ten customers** in our database.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

So far, we've worked through each task together. In the next lesson, Superstore's IT department has a little assignment for you. This time, you'll be writing the SQL yourself!
