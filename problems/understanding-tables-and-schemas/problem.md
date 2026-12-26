# Understanding Tables and Schemas

We've created a **database** for **Superstore**, but we haven't defined how we're going to organise the information inside it. So let's reopen our [Superstore Excel workbook](../../downloads/superstore.xls) and take another look at the **Orders** worksheet. This time, we'll focus on three columns:

| Customer ID | Customer Name | Segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| PO-19195 | Phillina Ober | Home Office |
| PO-19195 | Phillina Ober | Home Office |
| PO-19195 | Phillina Ober | Home Office |

Remember the **data duplication** problem we discussed in our first lesson? Phillina's information appears three times because she purchased three different products in the same order. Let's start solving that problem, by storing customer data **once**!.

<p align="center"><img src="../../assets/data-duplication.png" width="270" alt="The SQL Hero cat looks dizzy. Two rows say Phillina, but the third says Philina with one l."></p>

## Designing the customers table

We'll create a dedicated table to store information about our **customers**. Before writing any SQL, let's think about what information we need to store. For now, we'll keep things simple.

| Column | Description | Example |
|---|---|---|
| `customer_id` | A unique identifier for each customer | DP-13000 |
| `name` | The customer's full name | Darren Powers |
| `segment` | The customer segment | Consumer |

<p align="center"><img src="../../assets/blueprint-cat.png" width="300" alt="The SQL Hero cat sketches three connected database tables on a blueprint."></p>

Our table will be called `customers`, and if we were to populate it using the four rows from our previous example, it would look like this:

### customers

| customer_id | name | segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| PO-19195 | Phillina Ober | Home Office |

Four rows have become two! Regardless of how many orders Phillina places in the future, we'll only need to store her customer information **once** (no data duplication 👍).

## Naming conventions

You might have noticed that we've changed the original column names from the spreadsheet.

| Excel | PostgreSQL |
|---|---|
| Customer ID | `customer_id` |
| Customer Name | `name` |
| Segment | `segment` |

Why? Although PostgreSQL allows [names containing spaces](https://www.postgresql.org/docs/17/sql-syntax-lexical.html#SQL-SYNTAX-IDENTIFIERS) and preserves capital letters when names are enclosed in double quotes, we'll follow a common **naming convention** known as **snake_case**.

> [!NOTE]
> In programming, there are several common naming conventions:
>
> - `snake_case` — e.g. `product_name`
> - `camelCase`, also known as **lower camel case** — e.g. `productName`
> - `PascalCase`, also known as **upper camel case** — e.g. `ProductName`
> - `kebab-case` — e.g. `product-name`
> - `SCREAMING_SNAKE_CASE` — e.g. `PRODUCT_NAME`
>
> Throughout this course, we'll use `snake_case` for database, table and column names, and uppercase for SQL keywords, such as `SELECT`, `FROM` and `WHERE`.
>
> This is a common convention in PostgreSQL and helps keep our SQL readable and consistent.


Throughout this course, we'll use:

- Lowercase letters (`customers` instead of `Customers`).
- Underscores to separate words (`order_items` instead of `orderItems`).
- Plural names for tables (`customers` instead of `customer`).
- Descriptive names for columns (`unit_price` instead of `price`, `order_date` instead of `date`, `customer_id` instead of `cid`).

<p align="center"><img src="../../assets/handshake-cats.png" width="270" alt="The SQL Hero cat and a colleague shake paws to agree on naming conventions."></p>

| Recommended | Avoid |
|---|---|
| `customers` | `Customers` |
| `order_items` | `Order Items` |
| `customer_id` | `Customer ID` |
| `order_date` | `OrderDate` |
| `unit_price` | `Unit Price` |

These are conventions we've chosen for our project. PostgreSQL doesn't require us to follow all of them. **Consistency** makes a database easier to understand and maintain, especially when several people work on it.

## What's a schema?

Imagine you're organising files on your computer. You could store every document in a single folder, but as the number of files grows, finding and managing them becomes increasingly difficult. Instead, you might organise them into separate folders.

```text
Superstore/
├── Sales/
├── Marketing/
├── Accounting/
└── Human Resources/
```

PostgreSQL provides a similar way to organise database objects called [**schemas**](https://www.postgresql.org/docs/17/ddl-schemas.html). A schema is a named container inside a database that can hold tables and other database objects. For example, **Superstore** could organise its database like this.

```mermaid
---
config:
  flowchart:
    nodeSpacing: 12
    rankSpacing: 26
    padding: 8
---
flowchart LR
    accTitle: Superstore database, schemas and tables
    A[(superstore)] --> B[sales]
    A --> C[accounting]
    A --> D[human_resources]

    B --> E[customers]
    B --> F[orders]
    B --> G[products]

    C --> H[invoices]
    C --> I[payments]

    D --> J[employees]
    D --> K[departments]
```

In this example, we have one database, three schemas and seven tables. Schemas allow us to group related tables together and control access to different parts of a database.

### Wait, haven't we already talked about schemas?

In our first lesson, we used the word *schema* to describe the overall structure of our database, including its tables and relationships. But the word has two related meanings:

| Term | Meaning |
|---|---|
| Database schema | The overall design and structure of a database. |
| [PostgreSQL schema](https://www.postgresql.org/docs/17/sql-createschema.html) | A named container used to organise database objects. |

You'll encounter both meanings throughout your SQL journey.

<p align="center"><img src="../../assets/two-meanings-of-schema.png" width="360" alt="A puzzled cat considers two meanings of schema. Blue shows the database design and red shows a named container for tables."></p>

## The public schema

When we created our `superstore` database, PostgreSQL already provided us with a default schema called `public`. We didn't need to create it ourselves. At the beginning, we'll keep our tables inside this [**default schema**](https://www.postgresql.org/docs/17/ddl-schemas.html#DDL-SCHEMAS-PUBLIC).

```mermaid
---
config:
  flowchart:
    nodeSpacing: 12
    rankSpacing: 26
    padding: 8
---
flowchart LR
    accTitle: Tables in the public schema of the Superstore database
    A[PostgreSQL server]
    A --> B[(superstore)]
    B --> C[public]
    C --> D[customers]
    C --> E[products]
    C --> F[orders]
    C --> G[order_items]
    C --> H[returns]
```

This is the structure we're working towards. We haven't created any of these tables yet.

## Exploring our database

Let's see what we currently have. Open your terminal and connect to PostgreSQL:

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

### Listing schemas

Execute the following [psql command](https://www.postgresql.org/docs/17/app-psql.html#APP-PSQL-META-COMMANDS).

```text
\dn
```

You should see something similar to this.

```text
      List of schemas
  Name  |       Owner
--------+-------------------
 public | pg_database_owner
(1 row)
```

There's our `public` schema!

### Listing tables

Now execute:

```text
\dt
```

You should see:

```text
Did not find any relations.
```

Don't worry. This is exactly what we expected. In PostgreSQL, a table is a type of object known as a **relation**. We haven't created any tables yet, so there's nothing to display.

## Where does everything live?

Let's put everything we've learned together.

```text
PostgreSQL Server
└── Database
    └── Schema
        └── Table
            ├── Column
            ├── Column
            └── Column
```

And here's how that hierarchy will apply to our first table.

```text
PostgreSQL Server
└── superstore
    └── public
        └── customers
            ├── customer_id
            ├── name
            └── segment
```

We can refer to a table by including its schema name, separated by a period.

```sql
public.customers
```

This is known as a **schema-qualified table name**. We'll see it in action shortly.

✅ Exit `psql` using `\q` and click **Mark as done** below the lesson.

## What's next?

We've decided what our first table will be called and which columns it will contain. But there's still an important question to answer:

> **What kind of information can each column store?**

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Can a **customer ID** contain letters? Can a **price** contain decimal numbers? How should we store a date? And remember those two calculations from the previous lesson?

```sql
SELECT 5 / 2;
SELECT 5.0 / 2;
```

In the next lesson, we'll discover why they returned different results.
