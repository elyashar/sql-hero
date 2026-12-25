# Building the Product Catalogue

Did you spot the chair? Vivek ordered seven of them in May 2024 and Phillina ordered another four in November. Let's take a closer look at the **Orders** worksheet.

| Row ID | Product ID | Product Name | Quantity |
|---|---|---|---:|
| 2575 | FUR-CH-10002880 | Global High-Back Leather Tilter, Burgundy | 7 |
| 3719 | FUR-CH-10002880 | Global High-Back Leather Tilter, Burgundy | 4 |

One product, two orders and eleven chairs. Which of those numbers tells us how many records we need in our `products` table?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Just **one**! The chair's name and category describe the product. The quantity tells us how many units a particular customer bought on a particular order. We'll deal with quantities in the next lesson.

## Choosing a primary key

We've got a column called **Product ID** in the workbook. Choosing our primary key should be fairly straightforward, right?

Open your [Superstore Excel workbook](../../downloads/superstore.xls) and search for `OFF-BI-10004632`. Compare **Row IDs 9 and 2964**.

| Row ID | Product ID | Product Name |
|---|---|---|
| 9 | OFF-BI-10004632 | Ibico Hi-Tech Manual Binding System |
| 2964 | OFF-BI-10004632 | GBC Binding covers |

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Wait a minute! A binding machine and a pack of covers have the **same product ID**? 😱 In fact, there are **32 product codes** associated with more than one product name in this workbook.

> [!NOTE]
> We've just encountered a real-world example of **data inconsistency**. When migrating data from one system to another, we can't always assume that the original information is accurate or consistent. Identifying and resolving these problems is known as **data cleaning**, a topic we'll explore in the next section.

We don't know whether someone reused a code, changed a name or made a mistake. We'll keep the original code and name together so we can investigate those cases during the migration. In the meantime, let's give each entry in our catalogue an ID of our own.

## Let PostgreSQL do the counting

Remember the diagram in our first lesson? We're going to make a small change to the original design now that we know a little more about the data.

| Column | Where does the value come from? |
|---|---|
| `product_id` | PostgreSQL will generate an integer for us. |
| `product_code` | The **Product ID** column in Excel. |
| `name` | The **Product Name** column in Excel. |
| `category` | The **Category** column in Excel. |
| `sub_category` | The **Sub-Category** column in Excel. |

<p align="center"><img src="../../assets/blueprint-cat.png" width="300" alt="The SQL Hero cat sketches three connected database tables on a blueprint."></p>

## Your turn!

### Step 1 — Create the products table

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Execute the following statement.

```sql
CREATE TABLE products (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_code TEXT NOT NULL,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    sub_category TEXT NOT NULL,
    UNIQUE (product_code, name)
);
```

```text
CREATE TABLE
```

There are two things we haven't tried before. Let's start with the first line inside the parentheses.

```sql
product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY
```

An [**identity column**](https://www.postgresql.org/docs/17/ddl-identity-columns.html) lets PostgreSQL generate a number for each new record. We can leave `product_id` out of our `INSERT` statements. The `PRIMARY KEY` constraint makes sure each ID is unique.

### What's UNIQUE doing with two columns?

Imagine we added the same chair twice. PostgreSQL would happily generate a different number for each record! How do we prevent that from happening?

```sql
UNIQUE (product_code, name)
```

We've applied a [`UNIQUE` constraint](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-UNIQUE-CONSTRAINTS) to the **combination** of two columns. Two entries can share a code or a name, but they can't share both. That's the rule we've chosen for our initial catalogue.

### Step 2 — Add the products from Phillina's first order

Let's go back to **Row IDs 2, 3 and 4**. Notice which column we've left out of the following statement.

```sql
INSERT INTO products (product_code, name, category, sub_category)
VALUES
    ('OFF-BI-10004094', 'GBC Standard Plastic Binding Systems Combs', 'Office Supplies', 'Binders'),
    ('OFF-LA-10003223', 'Avery 508', 'Office Supplies', 'Labels'),
    ('OFF-ST-10002743', 'SAFCO Boltless Steel Shelving', 'Office Supplies', 'Storage')
RETURNING product_id, product_code;
```

```text
 product_id |  product_code
------------+-----------------
          1 | OFF-BI-10004094
          2 | OFF-LA-10003223
          3 | OFF-ST-10002743
(3 rows)

INSERT 0 3
```

Where did that little table come from? We added a [`RETURNING` clause](https://www.postgresql.org/docs/17/dml-returning.html) to our `INSERT` statement so we could see the IDs PostgreSQL assigned to the products straight away.

### Step 3 — Add the remaining products

Vivek bought a binder along with his chairs. You'll find both products on **Row IDs 2575 and 2576**. Try adding them yourself. Remember that Phillina bought exactly the same chair, so we only need to add it once.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Compare your statement with the following one. If you've already added both products, skip this command.

```sql
INSERT INTO products (product_code, name, category, sub_category)
VALUES
    ('FUR-CH-10002880', 'Global High-Back Leather Tilter, Burgundy', 'Furniture', 'Chairs'),
    ('OFF-BI-10001249', 'Avery Heavy-Duty EZD View Binder with Locking Rings', 'Office Supplies', 'Binders')
RETURNING product_id, product_code;
```

```text
 product_id |  product_code
------------+-----------------
          4 | FUR-CH-10002880
          5 | OFF-BI-10001249
(2 rows)

INSERT 0 2
```

## Check your work

Let's see what we've got in our catalogue.

```sql
SELECT product_id, product_code, sub_category
FROM products
ORDER BY product_id;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 product_id |  product_code   | sub_category
------------+-----------------+--------------
          1 | OFF-BI-10004094 | Binders
          2 | OFF-LA-10003223 | Labels
          3 | OFF-ST-10002743 | Storage
          4 | FUR-CH-10002880 | Chairs
          5 | OFF-BI-10001249 | Binders
(5 rows)
```

> [!NOTE]
> Your numbers might be different. For example, an unsuccessful insert can still use up a number. That's perfectly fine! In the next lesson we'll use the IDs from **your** table.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We now know that Phillina placed an order and that Superstore sells chairs. But if someone asked us how many chairs Phillina bought, could we answer that question using our database?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We've got both pieces of information. We're missing the connection between them!
