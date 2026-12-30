# The CHECK Constraint

Remember the three customer segments we mentioned in the previous lesson? Open the **Orders** worksheet in your Superstore workbook and take a look at the **Segment** column.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

If we counted how many times each segment appears throughout the worksheet, we'd get the following results:

| Segment | Number of rows |
|---|---:|
| Consumer | 5,281 |
| Corporate | 3,090 |
| Home Office | 1,823 |
| **Total** | **10,194** |

Thousands of rows, but only three different values!

<p align="center"><img src="../../assets/segments-cat.png" width="360" alt="The exhausted SQL Hero cat slumps over three piles of paperwork labelled Consumer, Corporate and Home Office."></p>

Now, imagine someone accidentally enters `Comsumer` instead of `Consumer`. Would our database accept it? Unfortunately, yes. We've defined `segment` as a `TEXT` column, which means PostgreSQL would happily accept any of the following values.

- `Consumer`
- `Comsumer`
- `Home Ofice`
- `Banana` 🍌
- `I have absolutely no idea`

How can we prevent this from happening?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## The CHECK constraint

A [**`CHECK` constraint**](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-CHECK-CONSTRAINTS) allows us to specify a condition that the data stored in a table must satisfy. For example, Superstore might establish the following business rules.

| Business rule | SQL condition |
|---|---|
| A product's price cannot be negative. | `price >= 0` |
| The quantity ordered must be greater than zero. | `quantity > 0` |
| A discount cannot exceed 100%. | `discount <= 100` |
| A customer's segment must be one of three permitted values, if provided. | `segment IN ('Consumer', 'Corporate', 'Home Office')` |

Some of these expressions probably look familiar from your maths classes. But what's that `IN` thing?

## The IN operator

The [**`IN` operator**](https://www.postgresql.org/docs/17/functions-comparisons.html#FUNCTIONS-COMPARISONS-IN) allows us to check whether a value appears in a list of possible values. Let's experiment! Connect to your Superstore database.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

> [!NOTE]
> In these experiments, we type the value ourselves as a string literal to see how `IN` behaves. In a real constraint, we would use a column name. Column names don't need quotes, so we'd write `segment IN ('Consumer', 'Corporate', 'Home Office')`.

Execute the following query.

```sql
SELECT 'Consumer' IN ('Consumer', 'Corporate', 'Home Office');
```

```text
 ?column?
----------
 t
(1 row)
```

Remember the [**Boolean data type**](https://www.postgresql.org/docs/17/datatype-boolean.html) we discussed a few lessons ago? PostgreSQL displays `TRUE` as `t` and `FALSE` as `f`.

Let's deliberately introduce a typo.

```sql
SELECT 'Comsumer' IN ('Consumer', 'Corporate', 'Home Office');
```

```text
 ?column?
----------
 f
(1 row)
```

Exactly what we expected! Let's try a few more examples.

```sql
SELECT 'Banana' IN ('Consumer', 'Corporate', 'Home Office');
```

```sql
SELECT 'consumer' IN ('Consumer', 'Corporate', 'Home Office');
```

```sql
SELECT 'Home Office' IN ('Consumer', 'Corporate', 'Home Office');
```

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

| Value | Result |
|---|---|
| `'Banana'` | `FALSE` |
| `'consumer'` | `FALSE` |
| `'Home Office'` | `TRUE` |

> [!IMPORTANT]
> In our database, text comparisons are case-sensitive. `Consumer` and `consumer` are two different strings. This also helps us maintain consistent capitalisation throughout our data.

## Combining CHECK and IN

If we were creating our `customers` table from scratch, we could define it like this.

```sql
CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    segment TEXT CHECK (
        segment IN ('Consumer', 'Corporate', 'Home Office')
    )
);
```

Whenever someone attempts to insert or update a customer, PostgreSQL will evaluate the condition inside `CHECK`. If the condition returns `FALSE`, PostgreSQL will reject the operation.

> [!WARNING]
> Don't execute the previous statement. We've already created our `customers` table!

### Wait, what about NULL?

Good question! Remember that we deliberately decided to make the `segment` column optional? What happens if we don't know which segment a customer belongs to?

Let's make null values visible again.

```text
\pset null '[NULL]'
```

Now execute the following query.

```sql
SELECT NULL IN ('Consumer', 'Corporate', 'Home Office');
```

```text
 ?column?
----------
 [NULL]
(1 row)
```

Interesting! We didn't get `TRUE` or `FALSE`. We got `NULL`. If we don't know the customer's segment, we can't determine whether it belongs to our list of permitted values. PostgreSQL evaluates `CHECK` constraints according to the following rules.

| Condition result | Will PostgreSQL accept the value? |
|---|---|
| `TRUE` | ✅ Yes |
| `FALSE` | ❌ No |
| `NULL` | ✅ Yes |

Which means our `segment` column will remain optional. Exactly what we wanted!

> [!TIP]
> If we wanted to make the segment mandatory as well, we could combine the `NOT NULL` and `CHECK` constraints on the same column.

### And what about empty strings?

Remember the pitfalls of using empty strings to represent missing information? Let's see what happens now.

```sql
SELECT '' IN ('Consumer', 'Corporate', 'Home Office');
```

```text
 ?column?
----------
 f
(1 row)
```

An empty string is a known value, and it doesn't appear in our list of permitted segments. Consequently, our new constraint would reject it.

## Your turn!

Let's add the constraint to our existing table.

### Step 1 — Inspect the customers table

```text
\d customers
```

Make sure that `customer_id` is the primary key and that `name` has a `NOT NULL` constraint.

### Step 2 — Add the CHECK constraint

If you run the following query:

```sql
ALTER TABLE customers
ADD CONSTRAINT customers_segment_check
CHECK (segment IN ('Consumer', 'Corporate', 'Home Office'));
```

PostgreSQL should respond with:

```text
ALTER TABLE
```

Let's break down the statement.

| Element | Description |
|---|---|
| `ALTER TABLE customers` | Modify our existing table. |
| `ADD CONSTRAINT` | Add a new constraint. |
| `customers_segment_check` | The name we've chosen for our constraint. |
| `CHECK` | The type of constraint we're adding. |
| `segment IN (...)` | The condition we want PostgreSQL to evaluate. |

### Why are we naming our constraint?

Remember how PostgreSQL automatically assigned the name `customers_pkey` to our primary key? We can also choose our own constraint names. Giving constraints descriptive names makes them easier to identify when something goes wrong, or when we need to modify or remove them later. A common **naming convention** is:

```text
<table_name>_<column_name>_<constraint_type>
```

For example:

```text
customers_segment_check
products_price_check
order_items_quantity_check
```

> [!NOTE]
> When we [add a `CHECK` constraint to an existing table](https://www.postgresql.org/docs/17/ddl-alter.html), PostgreSQL normally checks the existing rows as well. If any of them violate the new constraint, the operation fails. Luckily for us, our table is still empty!

### Step 3 — Verify your changes

```text
\d customers
```

You should now see an additional section at the bottom.

```text
Check constraints:
    "customers_segment_check" CHECK (segment = ANY (ARRAY['Consumer'::text, 'Corporate'::text, 'Home Office'::text]))
```

Wait, what happened to our `IN` operator? And where did `ANY`, `ARRAY` and `::text` come from? 😅 Don't worry! PostgreSQL has rewritten our condition into an equivalent expression. We'll explore these concepts later in the course. For now, just verify that the constraint exists and contains all three permitted segments.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

Our `customers` table should now enforce the following business rules.

| Column | Data type | Constraints |
|---|---|---|
| `customer_id` | `TEXT` | Primary key |
| `name` | `TEXT` | Mandatory |
| `segment` | `TEXT` | Optional, restricted to three permitted values |

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We've designed our first table, chosen appropriate data types and established rules to protect the integrity of our data. There's just one small problem. Our table is still empty! 😅

<p align="center"><img src="../../assets/empty-tables-cat.png" width="320" alt="The teary-eyed SQL Hero cat shrugs between two empty tables."></p>

Before we start populating it with actual Superstore customers, let's put everything we've learned in this section to the test.
