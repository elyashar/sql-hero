# Missing Values and Apostrophes

Remember **Sarah O'Connor**? We made Sarah up, but we didn't have to look far to find a real example. Open the **Orders** worksheet in your [Superstore Excel workbook](../../downloads/superstore.xls) and look at **Row ID 8**. It's the very next row after the seven we worked with in the previous lesson.

| Row ID | Customer ID | Customer Name | Segment |
|---|---|---|---|
| 8 | JO-15145 | Jack O'Briant | Corporate |

How do we tell PostgreSQL that the apostrophe in `O'Briant` is part of Jack's name? 🤔

## Your turn!

### Step 1 — Connect to Superstore

Open your Linux terminal and connect to your **Superstore** database.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

### Step 2 — Insert a name containing an apostrophe

Before adding Jack to our table, let's try something with Sarah's name. Execute the following query.

```sql
SELECT 'Sarah O''Connor' AS name;
```

```text
      name
----------------
 Sarah O'Connor
(1 row)
```

How many single quotation marks did we type between the `O` and the `C`? And how many do you see in the output?

To include an apostrophe in a [string](https://www.postgresql.org/docs/17/sql-syntax-lexical.html#SQL-SYNTAX-STRINGS), we write **two single quotation marks** next to each other (`''`). PostgreSQL reads the pair as a single apostrophe. The quotation marks at the beginning and end tell PostgreSQL where the string starts and ends.

> [!WARNING]
> **Forgot to double the apostrophe?** If you type `'Sarah O'Connor'`, the quote after the `O` ends the string too soon. The last quote then starts a new string! If your prompt changes to `superstore'>`, `psql` is waiting for you to close it. Press **Ctrl+C** to cancel the unfinished statement and try again.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

Let's do the same with Jack's surname and add him to our `customers` table.

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('JO-15145', 'Jack O''Briant', 'Corporate');
```

```text
INSERT 0 1
```

### Step 3 — Insert a missing value

The next two customers we haven't added yet are **Lycoris Saunders** and **Vivek Sundaresam**. If you're wondering why we've skipped a few rows, take a look at the customer IDs. We've already added Maria Etezadi!

| Row ID | Customer ID | Customer Name | Segment |
|---|---|---|---|
| 12 | LS-17230 | Lycoris Saunders | Consumer |
| 15 | VS-21820 | Vivek Sundaresam | Consumer |

Both belong to the **Consumer** segment. Now imagine you've just received the following email from Superstore's Sales department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** Hold on a second!
>
> Hi!
>
> We're double-checking the segments for Lycoris Saunders and Vivek Sundaresam. Could you add both customers to the database but leave their segments unassigned for now? We'll get back to you as soon as we've confirmed them.
>
> Thanks!

Remember what we used to represent missing information? Let's insert a `NULL` value for Lycoris's segment.

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('LS-17230', 'Lycoris Saunders', NULL);
```

```text
INSERT 0 1
```

Notice that we didn't put single quotation marks around `NULL`. If we wrote `'NULL'`, we'd be trying to store the word **NULL** as a customer segment. Our `CHECK` constraint only accepts `Consumer`, `Corporate` or `Home Office` as segment names, so PostgreSQL would reject the row.

### Step 4 — Omit a column

Do we have to explicitly write `NULL` every time we're missing a piece of information? Let's try leaving `segment` out of the [`INSERT` statement](https://www.postgresql.org/docs/17/sql-insert.html) altogether.

Try adding **Vivek Sundaresam** yourself. Include only `customer_id` and `name` in the list of columns. How many values will you need to supply?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Your statement should look like this. If you've already inserted Vivek, skip this command.

```sql
INSERT INTO customers (customer_id, name)
VALUES ('VS-21820', 'Vivek Sundaresam');
```

```text
INSERT 0 1
```

When we omit a column, PostgreSQL uses its [**default value**](https://www.postgresql.org/docs/17/ddl-default.html). We didn't specify a default value for `segment` when we created our table, so PostgreSQL uses `NULL`. Our `segment` column allows `NULL`, so the insert succeeds.

## Can we omit any column?

What would happen if we tried to insert a customer without a name? Let's find out! We'll use a made-up customer ID for this experiment.

```sql
INSERT INTO customers (customer_id)
VALUES ('TEST-001');
```

```text
ERROR:  null value in column "name" of relation "customers" violates not-null constraint
DETAIL:  Failing row contains (TEST-001, null, null).
```

Remember the [`NOT NULL` constraint](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-NOT-NULL) we added to `name`? PostgreSQL tried to use `NULL` for both missing columns. That's fine for `segment`, but every customer **must have a name**, so PostgreSQL rejected the entire row.

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

## Check your work

By default, `psql` displays `NULL` values as blank spaces. Let's make them easier to spot in our current session using [`\pset`](https://www.postgresql.org/docs/17/app-psql.html).

```text
\pset null '[NULL]'
```

Now let's take a look at our seven customers.

```sql
SELECT * FROM customers;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |       name       |   segment
-------------+------------------+-------------
 DP-13000    | Darren Powers    | Consumer
 PO-19195    | Phillina Ober    | Home Office
 MB-18085    | Mick Brown       | Consumer
 ME-17320    | Maria Etezadi    | Home Office
 JO-15145    | Jack O'Briant    | Corporate
 LS-17230    | Lycoris Saunders | [NULL]
 VS-21820    | Vivek Sundaresam | [NULL]
(7 rows)
```

Can you see the single apostrophe in Jack's surname? We explicitly supplied `NULL` for Lycoris and omitted `segment` for Vivek. In both cases, `psql` displays `[NULL]` in the **segment** column. Remember that the rows might appear in a different order on your machine.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

Imagine someone from Sales asks you for a list of customers whose segment is still missing. With only seven customers, we can easily spot Lycoris and Vivek. What if we had **70,000** customers?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

How could we ask PostgreSQL to return **only** the customers whose segment is missing?
