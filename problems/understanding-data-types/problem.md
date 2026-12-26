# Understanding Data Types

In the previous lesson, we designed our first table, `customers`, and decided which columns it would contain.

| customer_id | name | segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| PO-19195 | Phillina Ober | Home Office |

But how does PostgreSQL know what kind of information we're going to store in each column? Should a **customer ID** be a number? Can a customer's name contain numbers? Can we store a date in a column intended for prices? That's where [**data types**](https://www.postgresql.org/docs/17/datatype.html) come into play.

<p align="center"><img src="../../assets/data-types-cat.png" width="390" alt="The puzzled SQL Hero cat considers six PostgreSQL data types — TEXT, INTEGER, NUMERIC, DATE, TIME and BOOLEAN."></p>

## What's a data type?

A **data type** defines what kind of values a column can store and which operations we can perform on those values. Let's take a look at some examples from our Superstore workbook.

| Column | Example | Type of information |
|---|---|---|
| Customer ID | DP-13000 | Text |
| Customer Name | Darren Powers | Text |
| Order Date | 2023-01-03 | Date |
| Quantity | 3 | Whole number |
| Sales | 16.45 | Decimal number |

Choosing the appropriate data type helps us:

- Prevent invalid data from entering our database.
- Perform calculations.
- Sort and compare values correctly.
- Use storage efficiently.

Let's explore some of the most common data types available in PostgreSQL.

## Text

PostgreSQL provides several [data types for storing text](https://www.postgresql.org/docs/17/datatype-character.html).

| Data type | Description |
|---|---|
| `TEXT` | Variable-length text without a specified length limit. |
| `VARCHAR(n)` | Variable-length text containing up to `n` characters. |
| `CHAR(n)` | Fixed-length text padded with spaces. |

For example, `VARCHAR(50)` allows us to store up to 50 characters. Throughout this course, we'll generally use `TEXT` unless there's a specific reason to limit the number of characters.

### Are customer IDs numbers?

Consider the following customer IDs:

```text
DP-13000
PO-19195
```

Although they contain numbers, they also contain letters and a hyphen. We'll therefore store them as `TEXT`. But what about a postal code like `02108`? It contains nothing but digits. Should we store it as a number? If we did, we'd lose the leading zero, and `02108` would become `2108`.

> [!TIP]
> Just because something contains **only digits** doesn't mean it should be stored as a **number**.
>
> Ask yourself whether it makes sense to perform **arithmetic operations** on that information. Would you ever add two postal codes together?

## Whole numbers

**Integers** are numbers without a fractional part. They can be positive, negative or zero. For example, a customer might purchase three office chairs, but purchasing `2.75` office chairs would be rather unusual. PostgreSQL provides three main [integer types](https://www.postgresql.org/docs/17/datatype-numeric.html#DATATYPE-INT).

| Data type | Minimum | Maximum |
|---|---:|---:|
| `SMALLINT` | −32,768 | 32,767 |
| `INTEGER` | −2,147,483,648 | 2,147,483,647 |
| `BIGINT` | −9,223,372,036,854,775,808 | 9,223,372,036,854,775,807 |

The larger the range, the more storage space each value requires. For our product quantities, `INTEGER` will be more than sufficient.

## Decimal numbers

Let's consider one of Superstore's products.

| Product | Price |
|---|---:|
| Office Chair | 149.99 |

An `INTEGER` wouldn't allow us to store the cents. For values that require exact decimal precision, PostgreSQL provides the [`NUMERIC`](https://www.postgresql.org/docs/17/datatype-numeric.html#DATATYPE-NUMERIC-DECIMAL) data type, also known as `DECIMAL`. We can define it like this:

```sql
NUMERIC(10, 2)
```

What do those two numbers mean?

- **Precision (10)** — the maximum total number of digits.
- **Scale (2)** — the number of digits after the decimal point.

```text
    12345678.90
    └──────┘ └┘
    8 digits 2 digits
```

For example:

| Value | Fits in `NUMERIC(10, 2)`? |
|---|---|
| 149.99 | ✅ |
| 4.50 | ✅ |
| 99999999.99 | ✅ |
| 100000000.00 | ❌ |

> [!NOTE]
> PostgreSQL also provides floating-point data types such as `REAL` and `DOUBLE PRECISION`. These store approximate values.
>
> For financial calculations where exact decimal values matter, we'll use `NUMERIC`.

## Dates and times

**Superstore** needs to keep track of when customers place their orders and when those orders are shipped. **PostgreSQL** provides [dedicated data types](https://www.postgresql.org/docs/17/datatype-datetime.html) for this purpose.

| Data type | Example |
|---|---|
| `DATE` | `2023-01-03` |
| `TIME` | `14:30:00` |
| `TIMESTAMP` | `2023-01-03 14:30:00` |

Storing dates using the appropriate data type allows us to answer questions such as:

- How many orders were placed last month?
- How many days did an order take to ship?
- Which orders were placed before Christmas?

We'll use the internationally recognised `YYYY-MM-DD` format throughout this course to avoid ambiguity.

## Boolean values

Sometimes, we only need to answer a yes-or-no question.

- Has an order been returned?
- Is a product available?
- Is a customer's account active?

For these situations, PostgreSQL provides the [`BOOLEAN`](https://www.postgresql.org/docs/17/datatype-boolean.html) data type. A Boolean value can be either `TRUE` or `FALSE`.

| order_id | returned |
|---|---|
| CA-2023-100001 | TRUE |
| CA-2023-100002 | FALSE |

We'll discuss how to represent missing or unknown information later in this section.

## Let's experiment!

Open your Linux terminal and connect to PostgreSQL if you're not already connected.

```bash
psql -U analyst -d superstore
```

Remember these two queries from our first SQL lesson? Why did we get different results even though we used the same numbers? In the first one we used **integers** in both operands:

```sql
SELECT 5 / 2;
```

When both operands are integers, PostgreSQL performs [**integer division**](https://www.postgresql.org/docs/17/functions-math.html), discarding the fractional part of the result.

```text
 ?column?
----------
        2
(1 row)
```

However, when we write `5.0`, PostgreSQL interprets it as a decimal number, and the division preserves the fractional part:

```sql
SELECT 5.0 / 2;
```

```text
      ?column?
--------------------
 2.5000000000000000
(1 row)
```

## Checking data types

PostgreSQL provides a function called [`pg_typeof()`](https://www.postgresql.org/docs/17/functions-info.html) that tells us the data type of an expression. Execute the following query:

```sql
SELECT pg_typeof(5);
```

The output should show us that `5` is an **integer**:

```text
 pg_typeof
-----------
 integer
(1 row)
```

Now try:

```sql
SELECT pg_typeof(5.0);
```

When the argument is `5.0`, Postgres can tell we're dealing with a `numeric` type:

```text
 pg_typeof
-----------
 numeric
(1 row)
```

And finally:

```sql
SELECT
    pg_typeof(5 / 2) AS first_result,
    pg_typeof(5.0 / 2) AS second_result;
```

```text
 first_result | second_result
--------------+---------------
 integer      | numeric
(1 row)
```

Mystery solved! 🕵️

> [!NOTE]
> `pg_typeof()` is a PostgreSQL-specific function. Other database management systems may provide different ways to inspect data types.

## Back to Superstore

We now have enough information to complete the design of our `customers` table.

| Column | Data type | Example |
|---|---|---|
| `customer_id` | `TEXT` | DP-13000 |
| `name` | `TEXT` | Darren Powers |
| `segment` | `TEXT` | Consumer |

All three columns will store text. Other tables in our database will require a greater variety of data types.

## Your turn

Before continuing, try to determine which data type would be appropriate for each of the following columns.

| Column | Example |
|---|---|
| `product_name` | Wireless Mouse |
| `quantity` | 5 |
| `unit_price` | 24.99 |
| `order_date` | 2023-01-03 |
| `postal_code` | 02108 |
| `returned` | FALSE |

✅ Exit `psql` using `\q` and click **Mark as done** below the lesson.

## What's next?

We've decided what our table will be called, which columns it will contain and what kind of information each column will store. It's finally time to create our first table!
