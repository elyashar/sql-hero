# Primary Keys and Unique Constraints

In the previous lesson, we made sure that every customer has an identifier and a name. However, there's still a small problem with our `customers` table. PostgreSQL would happily accept the following records.

| customer_id | name | segment |
|---|---|---|
| DP-13000 | Darren Powers | Consumer |
| DP-13000 | Phillina Ober | Home Office |

Both customers have an identifier and a name, so neither of our `NOT NULL` constraints would be violated.

<p align="center"><img src="../../assets/primary-key-cat.png" width="230" alt="The SQL Hero cat raises a giant golden key like a sword."></p>

Now imagine we receive an order from customer `DP-13000`. Who placed it? Darren or Phillina? 🤔 We need a way to guarantee that every customer has a **unique identifier**.

## Why can't we use the customer's name?

Good question! Open the **Orders** worksheet in your Superstore workbook and search for `Harry Olson`. Here's what you'll find if you look at the different customer IDs associated with that name.

| Customer ID | Customer Name | Segment |
|---|---|---|
| HO-15230 | Harry Olson | Consumer |
| HO-15231 | Harry Olson | Consumer |
| HO-15232 | Harry Olson | Consumer |
| HO-15233 | Harry Olson | Consumer |
| HO-15234 | Harry Olson | Consumer |

Wait a minute! Five Harry Olsons? 😱

<p align="center"><img src="../../assets/five-harry-olsons.png" width="310" alt="The SQL Hero cat stares in disbelief at five rows that all say Harry Olson."></p>

Perhaps they're different people who happen to share the same name. Perhaps someone accidentally registered the same customer multiple times. We'd have to investigate further to find out. Either way, we can't reliably identify a customer using their name alone. Besides, people can change their names!

## What's a primary key?

A [**primary key**](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-PRIMARY-KEYS) is a column, or a combination of columns, that uniquely identifies each row in a table. A primary key has three important properties:

- **Unique** — Two rows cannot have the same primary key value.
- **Mandatory** — A primary key cannot contain `NULL`.
- **One per table** — A table can have only one primary key.

Which column would make a good primary key for our `customers` table?

| Column | Suitable? | Why? |
|---|---|---|
| `customer_id` | ✅ | Each customer should have a unique identifier. |
| `name` | ❌ | Multiple customers can share the same name. |
| `segment` | ❌ | Multiple customers belong to the same segment. |

Looks like we have a winner! 🏆

### But aren't customer IDs repeated in Excel?

Remember Phillina Ober's order from our very first lesson?

| Order ID | Customer ID | Customer Name | Sub-Category |
|---|---|---|---|
| US-2023-112326 | PO-19195 | Phillina Ober | Binders |
| US-2023-112326 | PO-19195 | Phillina Ober | Labels |
| US-2023-112326 | PO-19195 | Phillina Ober | Storage |

If you search for `PO-19195` throughout the worksheet, you'll find **10 rows corresponding to 5 different orders**. Doesn't that contradict what we've just learned?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Well, think about what each row represents. In the **Orders** worksheet, each row represents a product included in an order. In our `customers` table, each row represents a customer.

> [!IMPORTANT]
> A primary key must be unique within its own table. The same identifier can appear multiple times in other tables. In fact, we'll take advantage of this when we start connecting tables.

Phillina can place as many orders as she likes, but she should only appear **once** in our `customers` table.

## Defining a primary key

If we were creating our table from scratch, we could define it like this.

```sql
CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    segment TEXT
);
```

Notice anything different? We've replaced `NOT NULL` with `PRIMARY KEY` in the `customer_id` column. That's because a primary key already guarantees that its values are unique and cannot be `NULL`.

> [!NOTE]
> Primary keys don't have to be numbers. Our customer IDs contain letters, numbers and a hyphen, so `TEXT` is a perfectly valid choice.

### An alternative syntax

We could also define the primary key separately, after declaring all our columns.

```sql
CREATE TABLE customers (
    customer_id TEXT,
    name TEXT NOT NULL,
    segment TEXT,
    PRIMARY KEY (customer_id)
);
```

Both statements produce the same result. The second syntax is particularly useful when a primary key consists of multiple columns. This is known as a **composite primary key**, which we'll explore later.

> [!WARNING]
> Don't execute either of the previous statements. We've already created our `customers` table!

## The UNIQUE constraint

Imagine Superstore launches a loyalty programme. Customers can sign up voluntarily and receive a membership card with a unique number.

| customer_id | name | membership_number |
|---|---|---|
| DP-13000 | Darren Powers | M-001 |
| PO-19195 | Phillina Ober | M-002 |
| MB-18085 | Mick Brown | `NULL` |
| ME-17320 | Maria Etezadi | `NULL` |

We now have two pieces of information that should be unique. However, we've just learned that a table can only have one primary key. How do we enforce uniqueness on another column?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

That's where the [**`UNIQUE` constraint**](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-UNIQUE) comes into play.

```sql
CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    segment TEXT,
    membership_number TEXT UNIQUE
);
```

With this definition, PostgreSQL would prevent two customers from sharing the same membership number, while allowing customers to remain outside the loyalty programme.

> [!NOTE]
> By default, PostgreSQL considers null values distinct when enforcing a `UNIQUE` constraint. This means multiple customers can have a `NULL` membership number.

### PRIMARY KEY vs UNIQUE

| | `PRIMARY KEY` | `UNIQUE` |
|---|---|---|
| Prevents duplicate non-null values | ✅ | ✅ |
| Allows `NULL` | ❌ | ✅ By default |
| Multiple constraints per table | ❌ | ✅ |
| Can span multiple columns | ✅ | ✅ |

We won't be implementing the loyalty programme just yet. Let's get back to our actual database.

## Your turn!

### Step 1 — Connect to Superstore

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

### Step 2 — Inspect the customers table

```text
\d customers
```

Your table should look like this.

```text
              Table "public.customers"
   Column    | Type | Collation | Nullable | Default
-------------+------+-----------+----------+---------
 customer_id | text |           | not null |
 name        | text |           | not null |
 segment     | text |           |          |
```

### Step 3 — Add the primary key

Remember the [`ALTER TABLE` statement](https://www.postgresql.org/docs/17/ddl-alter.html) from the previous lesson? Let's use it again.

```sql
ALTER TABLE customers
ADD PRIMARY KEY (customer_id);
```

PostgreSQL should respond with:

```text
ALTER TABLE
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
Indexes:
    "customers_pkey" PRIMARY KEY, btree (customer_id)
```

We've got a new section at the bottom! 🎉

| Element | Meaning |
|---|---|
| `customers_pkey` | The name PostgreSQL automatically assigned to our primary key constraint. |
| `PRIMARY KEY` | The type of constraint. |
| `btree` | The type of index PostgreSQL created. |
| `(customer_id)` | The column that forms our primary key. |

### Wait, what's an index?

Think about the index at the back of a textbook. If you wanted to find every page that mentions PostgreSQL, you could read the entire book or look it up in the index.

> [!IMPORTANT]
> Database [**indexes**](https://www.postgresql.org/docs/17/indexes.html) serve a similar purpose. They help the database locate information efficiently.

When we create a **primary key**, PostgreSQL automatically creates a **unique index** to enforce it. We'll explore indexes in more detail later in the course.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

Your `customers` table should now have the following structure.

```text
customers
├── customer_id (TEXT, PRIMARY KEY)
├── name        (TEXT, NOT NULL)
└── segment     (TEXT)
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We've made sure that every customer has a unique identifier and a name. But there's still something we haven't addressed. Superstore currently classifies its customers into three segments:

- Consumer
- Corporate
- Home Office

What prevents someone from accidentally entering `Comsumer`, `Home Ofice` or even `Banana`? 🍌

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next lesson, we'll discover the **`CHECK` constraint**.
