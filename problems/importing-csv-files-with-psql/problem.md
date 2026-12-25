# Importing CSV Files with psql

Let's see what the IT department has sent us. Open the **Linux terminal** alongside this lesson and execute the following command.

```bash
ls data
```

You should see three files called `orders.csv`, `people.csv` and `returns.csv`. Let's take a look at the smallest one.

```bash
cat data/people.csv
```

```text
regional_manager,region
Sadie Pawthorne,West
Chuck Magee,East
Roxanne Rodriguez,Central
Fred Suzuki,South
```

`ls` lists the contents of a directory and `cat` displays the contents of a file. You might want to resist the temptation to try that last command on `orders.csv`! 😅

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

> [!NOTE]
> The `data` directory belongs to this exercise. It'll be available when you open **this lesson's terminal**. Once we've imported the data, we'll be able to access it from any lesson using our persistent PostgreSQL database.

## Your turn!

### Step 1 — Create a staging area

Connect to Superstore from the same terminal.

```bash
psql -U analyst -d superstore
```

Let's put our three imports in a single transaction. If something goes wrong, we'll be able to undo the whole operation.

```sql
BEGIN;
```

```sql
CREATE SCHEMA staging;
```

```text
CREATE SCHEMA
```

We've just created a [schema](https://www.postgresql.org/docs/17/ddl-schemas.html) called `staging`. Now let's create our first table inside it.

```sql
CREATE TABLE staging.people (
    regional_manager TEXT NOT NULL,
    region TEXT PRIMARY KEY
);
```

```text
CREATE TABLE
```

### Step 2 — Import the regional managers

Type the following command in `psql`. Keep it on **one line** and press **Enter**.

```text
\copy staging.people FROM 'data/people.csv' WITH (FORMAT csv, HEADER MATCH)
```

```text
COPY 4
```

Four rows imported! 🎉

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

Let's break down the command.

| Part | Meaning |
|---|---|
| [`\copy`](https://www.postgresql.org/docs/17/app-psql.html#APP-PSQL-META-COMMANDS-COPY) | Ask the `psql` client to read the file and send the data to PostgreSQL. |
| `staging.people` | The table we're going to populate. |
| `FROM 'data/people.csv'` | Where the client will find our file. |
| `FORMAT csv` | Tell PostgreSQL how to interpret the contents. |
| `HEADER MATCH` | Check that the names in the header match the table's column names in the same order. |

Notice the backslash at the beginning? Like `\conninfo` and `\d`, `\copy` is a **psql command**. Don't add a semicolon at the end.

Let's meet our regional managers.

```sql
SELECT * FROM staging.people ORDER BY region;
```

```text
 regional_manager  | region
-------------------+---------
 Roxanne Rodriguez | Central
 Chuck Magee       | East
 Fred Suzuki       | South
 Sadie Pawthorne   | West
(4 rows)
```

### Step 3 — Import the Orders worksheet

We'll need a column for each of the 21 fields in the file. Have a look at the primary key before executing the statement. Why did we choose `row_id` instead of `order_id`?

<p align="center"><img src="../../assets/blueprint-cat.png" width="300" alt="The SQL Hero cat sketches three connected database tables on a blueprint."></p>

```sql
CREATE TABLE staging.orders (
    row_id INTEGER PRIMARY KEY,
    order_id TEXT NOT NULL,
    order_date DATE,
    ship_date DATE,
    ship_mode TEXT,
    customer_id TEXT NOT NULL,
    customer_name TEXT,
    segment TEXT,
    country TEXT,
    city TEXT,
    state_province TEXT,
    postal_code TEXT,
    region TEXT,
    product_code TEXT,
    category TEXT,
    sub_category TEXT,
    product_name TEXT,
    sales NUMERIC,
    quantity INTEGER,
    discount NUMERIC,
    profit NUMERIC
);
```

Notice that we've defined `postal_code` as `TEXT`. Canadian entries such as `M7A` would give us a bit of trouble if we'd chosen `INTEGER`!

Let's import the file.

```text
\copy staging.orders FROM 'data/orders.csv' WITH (FORMAT csv, HEADER MATCH)
```

```text
COPY 10194
```

That's it! The command is practically identical to the one we used to import four records.

### Step 4 — Import the Returns worksheet

We've included both columns from Excel in our staging table, even though we only need one in `public.returns`. We'll check the **Returned** column before deciding which records to migrate.

```sql
CREATE TABLE staging.returns (
    order_id TEXT PRIMARY KEY,
    returned TEXT NOT NULL
);
```

Can you work out the command to import `data/returns.csv`?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Compare your command with the one below. If you've already imported the file, skip this command.

```text
\copy staging.returns FROM 'data/returns.csv' WITH (FORMAT csv, HEADER MATCH)
```

```text
COPY 296
```

> [!WARNING]
> Import each file **once**. If your prompt changes to `superstore=!>`, execute `ROLLBACK;` and start again from **Step 1**. If you've already committed all three imports, skip straight to the checks below. Running `ROLLBACK;` can't undo a completed transaction.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Check your work

Let's use [`COUNT(*)`](https://www.postgresql.org/docs/17/functions-aggregate.html) to count the rows in our two `orders` tables.

```sql
SELECT COUNT(*) FROM staging.orders;
```

```text
 count
-------
 10194
(1 row)
```

```sql
SELECT COUNT(*) FROM public.orders;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 count
-------
     4
(1 row)
```

We've imported all 10,194 lines and our four original orders are still there. If all three imports succeeded and your prompt still shows the asterisk, save your work.

```sql
COMMIT;
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

Search for **Row ID 99** in the **Orders** worksheet. The postal code for Linden, New Jersey, is stored as `7036`. What might have happened to the first digit?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>
