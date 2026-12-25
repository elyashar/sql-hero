# Inserting Your First Records

We've spent quite some time designing our database, choosing appropriate data types and establishing constraints. It's finally time to start migrating Superstore's data from Excel to PostgreSQL! 🥳

<p align="center"><img src="../../assets/excel-to-sql-cat.png" width="330" alt="The SQL Hero cat carries a box of spreadsheets from Excel to a SQL database."></p>

Open the **Orders** worksheet in your Superstore workbook and take a look at the first seven rows of data. For now, we're only interested in three columns.

| Customer ID | Customer Name | Segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| PO-19195 | Phillina Ober | Home Office |
| PO-19195 | Phillina Ober | Home Office |
| PO-19195 | Phillina Ober | Home Office |
| MB-18085 | Mick Brown | Consumer |
| ME-17320 | Maria Etezadi | Home Office |
| ME-17320 | Maria Etezadi | Home Office |

How many records should we insert into our `customers` table? Seven? 🤔

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Remember that each row in the **Orders** worksheet represents a product included in an order. Phillina Ober appears three times and Maria Etezadi appears twice. We have seven rows, but only **four distinct customers**.

| customer_id | name | segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| PO-19195 | Phillina Ober | Home Office |
| MB-18085 | Mick Brown | Consumer |
| ME-17320 | Maria Etezadi | Home Office |

These are the four customers we'll be migrating today.

## The INSERT INTO statement

SQL provides a statement called [**`INSERT INTO`**](https://www.postgresql.org/docs/17/sql-insert.html) that allows us to add new rows to an existing table. Let's take a look at its basic syntax.

```sql
INSERT INTO table_name (column1, column2, column3)
VALUES (value1, value2, value3);
```

Let's break it down.

| Element | Description |
|---|---|
| `INSERT INTO` | Instructs PostgreSQL to insert new records. |
| `table_name` | The table where we want to store the information. |
| `(column1, column2, column3)` | The columns we're providing values for. |
| `VALUES` | Introduces the information we want to insert. |
| `(value1, value2, value3)` | The values corresponding to each column. |
| `;` | Indicates the end of our SQL statement. |

## Inserting our first customer

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Before inserting anything, let's verify that our table is empty.

```sql
SELECT * FROM customers;
```

```text
 customer_id | name | segment
-------------+------+---------
(0 rows)
```

Perfect! Let's replace the placeholders in our previous example with Darren Powers' information.

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('DP-13000', 'Darren Powers', 'Consumer');
```

Execute the statement. PostgreSQL should respond with:

```text
INSERT 0 1
```

Congratulations! You've just inserted your very first record into a relational database. 🎉

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

### What does INSERT 0 1 mean?

| Element | Meaning |
|---|---|
| `INSERT` | The operation PostgreSQL performed. |
| `0` | A historical field that PostgreSQL always sets to zero. |
| `1` | The number of rows inserted. |

For now, we're particularly interested in the last number.

### Where's our customer?

Let's retrieve the contents of our table again.

```sql
SELECT * FROM customers;
```

```text
 customer_id |     name      | segment
-------------+---------------+----------
 DP-13000    | Darren Powers | Consumer
(1 row)
```

There he is! 😎

## The order of the values matters

Take another look at the statement we just executed.

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('DP-13000', 'Darren Powers', 'Consumer');
```

PostgreSQL matches each value with its corresponding column according to its **position**.

| Position | Column | Value |
|---|---|---|
| 1 | `customer_id` | `'DP-13000'` |
| 2 | `name` | `'Darren Powers'` |
| 3 | `segment` | `'Consumer'` |

What would happen if we accidentally swapped the first two values?

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('Darren Powers', 'DP-13000', 'Consumer');
```

> [!WARNING]
> Don't execute this statement!

Surprisingly, PostgreSQL would accept it. 😱

> [!NOTE]
> Both columns are of type `TEXT`, neither value is `NULL`, the customer identifier isn't already in use, and the segment is valid. As far as PostgreSQL is concerned, we've satisfied every constraint.

We would end up with the following information.

| customer_id | name | segment |
|---|---|---|
| Darren Powers | DP-13000 | Consumer |

Our database has no way of knowing that we've made a mistake. We'll learn how to enforce more sophisticated validation rules later in the course.

> [!TIP]
> Always specify the column names explicitly when writing an `INSERT` statement. It makes your SQL easier to read and helps prevent mistakes if the structure of the table changes.

## Why are we using single quotes?

Remember that all three columns in our `customers` table are of type `TEXT`? In SQL, we use **single quotation marks** to represent string values.

| Value | Meaning |
|---|---|
| `'Darren Powers'` | A string. |
| `'149.99'` | A string containing a number. |
| `149.99` | A numeric value. |
| `'NULL'` | A string containing the four letters NULL. |
| `NULL` | Missing or unknown information. |

> [!IMPORTANT]
> In PostgreSQL, single quotes and double quotes have different purposes. Single quotes delimit string values, while double quotes delimit identifiers, such as table and column names.
>
> You can read more about this distinction in the [PostgreSQL documentation](https://www.postgresql.org/docs/17/sql-syntax-lexical.html).

## Your turn!

### Step 1 — Insert our second customer

Using Darren's statement as a reference, try writing your own `INSERT` statement for Phillina Ober.

| customer_id | name | segment |
|---|---|---|
| PO-19195 | Phillina Ober | Home Office |

Give it a try before looking at the solution below.

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('PO-19195', 'Phillina Ober', 'Home Office');
```

```text
INSERT 0 1
```

### Step 2 — Verify your changes

```sql
SELECT * FROM customers;
```

You should now have two customers.

### Step 3 — Insert multiple customers at once

Imagine having to write a separate `INSERT` statement for every customer in Superstore's workbook. We'd be here for quite some time!

<p align="center"><img src="../../assets/endless-inserts-cat.png" width="350" alt="The SQL Hero cat has grown a long white beard while typing one INSERT statement after another."></p>

Fortunately, SQL allows us to [insert multiple rows using a single statement](https://www.postgresql.org/docs/17/dml-insert.html). Let's insert our two remaining customers:

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES
    ('MB-18085', 'Mick Brown', 'Consumer'),
    ('ME-17320', 'Maria Etezadi', 'Home Office');
```

```text
INSERT 0 2
```

Notice a few differences.

- We only specify the table and column names once.
- Each record is enclosed in its own pair of parentheses.
- Records are separated by commas.
- The last record is followed by a semicolon.

And remember what the last number in PostgreSQL's response represents? We've successfully inserted **two rows**.

## Let's put our primary key to the test!

Remember how we established that every customer must have a unique identifier? Let's see what happens if we accidentally attempt to insert Darren Powers again. Go ahead and execute the following statement:

```sql
INSERT INTO customers (customer_id, name, segment)
VALUES ('DP-13000', 'Darren Powers', 'Consumer');
```

```text
ERROR:  duplicate key value violates unique constraint "customers_pkey"
DETAIL:  Key (customer_id)=(DP-13000) already exists.
```

An error! Exactly what we wanted. 😏

<p align="center"><img src="../../assets/duplicate-key-cat.png" width="340" alt="The SQL Hero cat holds two keys labelled DP-13000. A green tick marks the first and a red cross marks the rejected duplicate."></p>

PostgreSQL has prevented us from inserting a duplicate customer identifier. Notice how the error message even tells us the name of the constraint we've violated, `customers_pkey`, and the value responsible for the violation.

Our primary key is doing its job!

## Check your work

Execute the following query one last time.

```sql
SELECT * FROM customers;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

The output should be:

```text
 customer_id |     name      |   segment
-------------+---------------+-------------
 DP-13000    | Darren Powers | Consumer
 PO-19195    | Phillina Ober | Home Office
 MB-18085    | Mick Brown    | Consumer
 ME-17320    | Maria Etezadi | Home Office
(4 rows)
```

> [!NOTE]
> The records might appear in a different order on your machine. SQL doesn't guarantee a particular order unless we explicitly request one using [`ORDER BY`](https://www.postgresql.org/docs/17/queries-order.html). We'll explore this later.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

> [!IMPORTANT]
> These four customers are now part of your Superstore database. We'll continue working with them in the following lessons.

## What's next?

So far, all our customers have provided their full information. But what happens when we don't know which segment a customer belongs to? Do we have to explicitly provide a `NULL` value? Can we omit a column altogether?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

And what if our next customer happens to be called **Sarah O'Connor**? Won't that apostrophe cause problems with our single quotation marks? 🤔
