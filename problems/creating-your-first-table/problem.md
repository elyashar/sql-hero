# Creating Your First Table

We've spent quite some time planning our database, understanding schemas and exploring data types. It's finally time to start building something! 🎉

<p align="center"><img src="../../assets/create-table-cat.png" width="320" alt="The SQL Hero cat wears a hard hat and hammers the last nail into a wooden table with three columns on top."></p>

Remember the `customers` table we designed?

| Column | Data type | Example |
|---|---|---|
| `customer_id` | `TEXT` | DP-13000 |
| `name` | `TEXT` | Darren Powers |
| `segment` | `TEXT` | Consumer |

By the end of this lesson, this table will exist inside your very own PostgreSQL database. And it'll stay there throughout the course.

## The CREATE TABLE statement

SQL provides a statement called [**`CREATE TABLE`**](https://www.postgresql.org/docs/17/sql-createtable.html) that allows us to create new tables. Let's take a look at its basic syntax.

```sql
CREATE TABLE table_name (
    column_name data_type,
    column_name data_type,
    column_name data_type
);
```

Let's break it down.

| Element | Description |
|---|---|
| `CREATE TABLE` | Instructs PostgreSQL to create a new table. |
| `table_name` | The name of the table we want to create. |
| `(` and `)` | Enclose the column definitions. |
| `column_name` | The name of each column. |
| `data_type` | The type of information the column can store. |
| `,` | Separates column definitions. |
| `;` | Indicates the end of our SQL statement. |

We can define as many columns as we need, within PostgreSQL's limits.

> [!IMPORTANT]
> Notice that the **last column** doesn't have a comma after it. Adding one would cause a syntax error.

## Creating the customers table

Let's replace the placeholders with the information from our design.

```sql
CREATE TABLE customers (
    customer_id TEXT,
    name TEXT,
    segment TEXT
);
```

That's it! We've just written the SQL statement that will create our first table. Before executing it, there's one small detail worth discussing.

### Which schema?

Remember that a database can contain multiple schemas? We could explicitly specify the schema where we want to create our table.

```sql
CREATE TABLE public.customers (
    customer_id TEXT,
    name TEXT,
    segment TEXT
);
```

With the default configuration of our Superstore database, both statements would create the same table in the `public` schema. We'll use the shorter version for now.

> [!NOTE]
> When we don't explicitly specify a schema, PostgreSQL uses the [**schema search path**](https://www.postgresql.org/docs/17/ddl-schemas.html#DDL-SCHEMAS-PATH) to determine where to create the table.

## Your turn!

### Step 1 — Connect to Superstore

Open your Linux terminal and connect to PostgreSQL using the account we created earlier.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

If you're already connected, you can verify your connection with:

```text
\conninfo
```

Make sure you're connected to the `superstore` database as `analyst`.

### Step 2 — Create the table

Execute the following statement.

```sql
CREATE TABLE customers (
    customer_id TEXT,
    name TEXT,
    segment TEXT
);
```

You should receive the following response.

```text
CREATE TABLE
```

Congratulations! You've just created your first database table. 🥳

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

### Wait, why did my prompt change?

If you typed the statement manually, you might have noticed something interesting.

```text
superstore=> CREATE TABLE customers (
superstore(>     customer_id TEXT,
superstore(>     name TEXT,
superstore(>     segment TEXT
superstore(> );
CREATE TABLE
superstore=>
```

The PostgreSQL client changes its prompt depending on what it's expecting from you.

| Prompt | Meaning |
|---|---|
| `superstore=>` | Ready to receive a new statement. |
| `superstore->` | Waiting for the rest of an unfinished statement. |
| `superstore(>` | Waiting for a closing parenthesis. |
| `superstore'>` | Waiting for a closing single quote. |

SQL statements can span multiple lines. Pressing **Enter** doesn't necessarily execute a statement. The semicolon tells psql that we've finished writing it.

> [!TIP]
> Made a mistake halfway through writing a statement?
>
> Press **Ctrl+C** to cancel the current input and return to a fresh prompt.

### Step 3 — List your tables

Remember the command we executed earlier to list the available tables?

```text
\dt
```

This time, the result should look a little different.

```text
          List of relations
 Schema |   Name    | Type  |  Owner
--------+-----------+-------+---------
 public | customers | table | analyst
(1 row)
```

There it is! We can also confirm that the table belongs to the `public` schema and that its owner is `analyst`.

### Step 4 — Inspect the table

PostgreSQL's command-line client provides another useful command that allows us to inspect the structure of a table.

```text
\d customers
```

You should see something similar to this.

```text
              Table "public.customers"
   Column    | Type | Collation | Nullable | Default
-------------+------+-----------+----------+---------
 customer_id | text |           |          |
 name        | text |           |          |
 segment     | text |           |          |
```

We can now verify that our table contains all three columns and that each one has the expected data type. You might have noticed a few additional headings.

| Heading | Meaning |
|---|---|
| Column | The name of the column. |
| Type | The column's data type. |
| Collation | Rules used when comparing and sorting text. |
| Nullable | Whether the column allows missing values. |
| Default | The value automatically assigned when no value is supplied. |

We'll explore some of these concepts in the upcoming lessons.

> [!TIP]
> You can inspect any table by executing `\d` followed by its name.
>
> You can also use `\d+ customers` to retrieve additional information.
>
> Both commands are documented in the [official psql documentation](https://www.postgresql.org/docs/17/app-psql.html).

### Step 5 — Retrieve the contents of the table

Remember the [`SELECT` statement](https://www.postgresql.org/docs/17/sql-select.html) from our first SQL lesson? Let's use it to retrieve the information stored in our new table.

```sql
SELECT * FROM customers;
```

| Element | Description |
|---|---|
| `SELECT` | Retrieve information. |
| `*` | Include all columns. |
| `FROM` | Specify the table we're retrieving information from. |
| `customers` | The name of our table. |

The result should look like this.

```text
 customer_id | name | segment
-------------+------+---------
(0 rows)
```

**Zero rows?** 🤔 Exactly! We've created the structure of our table, but we haven't inserted any data yet. Think of it as creating a new Excel worksheet, adding the column headings and leaving everything underneath them empty.

## What happens if we create the same table twice?

Let's try something. Execute the same statement again.

```sql
CREATE TABLE customers (
    customer_id TEXT,
    name TEXT,
    segment TEXT
);
```

This time, PostgreSQL will respond with an **error** 😱.

```text
ERROR:  relation "customers" already exists
```

Don't worry! Your original table is still there 😏. PostgreSQL won't allow us to create another table with the same name inside the same schema. Remember that PostgreSQL refers to tables as a type of **relation**? That's why the error message uses that word.

### IF NOT EXISTS

Sometimes, we want to execute a statement without causing an error if the table already exists. For these situations, PostgreSQL provides the `IF NOT EXISTS` clause.

```sql
CREATE TABLE IF NOT EXISTS customers (
    customer_id TEXT,
    name TEXT,
    segment TEXT
);
```

Try executing it.

```text
NOTICE:  relation "customers" already exists, skipping
CREATE TABLE
```

PostgreSQL has detected that the table already exists and skipped its creation.

> [!WARNING]
> `IF NOT EXISTS` doesn't verify that the existing table has the columns or data types we specified. It only checks whether a relation with that name already exists.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

Before continuing, make sure your database contains the following structure.

```text
superstore
└── public
    └── customers
        ├── customer_id (TEXT)
        ├── name        (TEXT)
        └── segment     (TEXT)
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**. The app will verify the table, its owner, the column names and their data types.

> [!TIP]
> **Don't delete this table.** We'll continue working with it throughout the course.

## What's next?

We've successfully created our first table. However, our current design has a few problems.

- Could we create a customer without a name?
- Could two customers share the same customer ID?
- Could we create a completely empty customer record?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

At the moment, PostgreSQL would allow all three! In the next lesson, we'll learn how to prevent some of these situations using **constraints**.
