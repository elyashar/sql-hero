# Understanding NULL and NOT NULL

In the previous lesson, we created our very first table.

```sql
CREATE TABLE customers (
    customer_id TEXT,
    name TEXT,
    segment TEXT
);
```

Everything looks good, right? Well, imagine Superstore receives the following customer information.

| customer_id | name | segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| PO-19195 | Phillina Ober | Home Office |
| AB-10465 | | Corporate |
| JD-15200 | Jane Doe | |

Something's missing. We don't know the name of the third customer, and we don't know which segment Jane Doe belongs to! 😱 How do we represent missing information in a relational database?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## What's NULL?

In SQL, **`NULL`** represents missing or unknown information. It's an important concept that you'll encounter frequently when working with databases. Consider the following examples.

| Value | Meaning |
|---|---|
| `0` | A known numeric value of zero. |
| `''` | An empty string containing zero characters. |
| `'NULL'` | A string containing the four letters NULL. |
| `NULL` | Missing or unknown information. |

These are four different things:

- We would use `0` for a product with a price of `$0.00`. Perhaps Superstore is giving it away as part of a promotion.
- Now imagine a product whose price hasn't been decided yet. We would use `NULL` in this case.
- Imagine a customer whose name hasn't been provided. We could be tempted to store an empty string (`''`) or even the word `'NULL'` in the `name` column.

> [!WARNING]
> Both `''` and `'NULL'` are perfectly valid strings. As far as the database is concerned, we've provided a value.
>
> This can lead to unexpected behaviour. For example, if we ask the database to retrieve all customers whose names are missing using `IS NULL`, neither of these customers will appear in the results.
>
> Even worse, both values would satisfy a `NOT NULL` constraint, despite neither containing an actual customer's name.

> [!TIP]
> Whenever information is missing or unknown, use `NULL` without **quotation marks**.

The first product is free. The second product's price is unknown.

| Product | Price |
|---|---|
| Promotional Notebook | 0.00 |
| Upcoming Office Chair | `NULL` |

## Let's experiment!

Connect to your Superstore database.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Execute the following query.

```sql
SELECT NULL AS customer_name;
```

You should see something similar to this.

```text
 customer_name
---------------

(1 row)
```

Wait, where's the `NULL`? By default, `psql` displays null values as **blank spaces**, which can make them difficult to distinguish from empty strings. Fortunately, we can change that behaviour.

```text
\pset null '[NULL]'
```

Now execute:

```sql
SELECT
    NULL AS missing_value,
    '' AS empty_string,
    0 AS zero,
    'NULL' AS ordinary_text;
```

```text
 missing_value | empty_string | zero | ordinary_text
---------------+--------------+------+---------------
 [NULL]        |              |    0 | NULL
(1 row)
```

Much better!

> [!NOTE]
> [`\pset`](https://www.postgresql.org/docs/17/app-psql.html) is a psql command that controls how query results are displayed. It doesn't modify the information stored in our database. This setting applies to your **current `psql` session**.

## What happens when we calculate something with NULL?

Imagine we want to calculate the total price of three office chairs, but we don't know their individual price.

```sql
SELECT 3 * NULL AS total_price;
```

```text
 total_price
-------------
 [NULL]
(1 row)
```

Makes sense, doesn't it? If we don't know the price of an individual chair, we can't determine the total price of three chairs. Try these examples yourself:

```sql
SELECT 100 + NULL;
```

```sql
SELECT 50 - NULL;
```

```sql
SELECT 0 * NULL;
```

All three return `NULL`.

## What's a constraint?

A [**constraint**](https://www.postgresql.org/docs/17/ddl-constraints.html) is a rule that restricts the data we can store in a table. For example, Superstore might establish the following **business rules**:

- Every customer must have a name.
- Every customer must have a unique identifier.
- A product's price cannot be negative.
- An order must contain at least one product.

<p align="center"><img src="../../assets/constraints-cat.png" width="340" alt="The SQL Hero cat accepts Ana and stops a customer record with a NULL name."></p>

PostgreSQL provides several types of constraints that help us enforce rules like these. Let's start with one of the simplest.

## The NOT NULL constraint

The [**`NOT NULL`**](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-NOT-NULL) constraint prevents a column from containing null values. If we were creating our `customers` table from scratch, we could define it like this:

```sql
CREATE TABLE customers (
    customer_id TEXT NOT NULL,
    name TEXT NOT NULL,
    segment TEXT
);
```

Our table would now enforce the following rules.

| Column | Data type | Required? |
|---|---|---|
| `customer_id` | `TEXT` | Yes |
| `name` | `TEXT` | Yes |
| `segment` | `TEXT` | No |

> [!WARNING]
> Don't execute the previous statement. We've already created our `customers` table!

So how do we modify an existing table?

## Your turn!

SQL provides another statement called [**`ALTER TABLE`**](https://www.postgresql.org/docs/17/ddl-alter.html), which allows us to modify the structure of an existing table. We'll explore this statement in more detail later. For now, let's use it to add our first constraints.

### Step 1 — Inspect the current table

```text
\d customers
```

Pay particular attention to the **Nullable** column.

### Step 2 — Make the customer ID mandatory

```sql
ALTER TABLE customers
ALTER COLUMN customer_id SET NOT NULL;
```

PostgreSQL should respond with:

```text
ALTER TABLE
```

### Step 3 — Make the customer name mandatory

```sql
ALTER TABLE customers
ALTER COLUMN name SET NOT NULL;
```

### Step 4 — Verify your changes

```text
\d customers
```

```text
              Table "public.customers"
   Column    | Type | Collation | Nullable | Default
-------------+------+-----------+----------+---------
 customer_id | text |           | not null |
 name        | text |           | not null |
 segment     | text |           |          |
```

Notice how the **Nullable** column has changed.

From now on, PostgreSQL will reject any attempt to store a null value in either `customer_id` or `name`.

> [!IMPORTANT]
> `NOT NULL` still allows empty strings. An empty string is a value, even though it contains no characters. We'll learn how to enforce additional restrictions later.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

Your table should now have the following structure.

```text
customers
├── customer_id (TEXT, NOT NULL)
├── name        (TEXT, NOT NULL)
└── segment     (TEXT)
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We've made sure that every customer has an identifier and a name. But what prevents us from accidentally assigning the same identifier to two different customers?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Absolutely nothing. Yet! In the next lesson, we'll discover **primary keys** and **unique constraints**.
