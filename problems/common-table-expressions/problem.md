# Common Table Expressions

We have a new request from Sales. This time they'd like to know how many units of a product Superstore sells on average. There's a small catch. Would it be fair to compare the number of pencils we sell with the number of desks? ✏️

Let's calculate a separate average for each category. Before we do that, let's see how we could have answered the previous question without saving `reports.order_totals`.

## A name for part of a query

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
WITH order_totals AS (
    SELECT order_id, SUM(sales) AS order_total
    FROM reports.workbook
    GROUP BY order_id
)
SELECT COUNT(*) AS orders, ROUND(AVG(order_total), 2) AS average
FROM order_totals;
```

```text
 orders | average
--------+---------
   5111 |  455.20
(1 row)
```

Look familiar? The query inside the parentheses gives us one row per order. `WITH` gives that result a name, `order_totals`, and the final `SELECT` uses it just as it would use a table. This is called a [common table expression](https://www.postgresql.org/docs/17/queries-with.html), or **CTE**.

Notice where the semicolon goes. This is **one SQL statement**. Once it's finished, the name we introduced with `WITH` disappears. Our saved view, `reports.order_totals`, is still there.

## What counts as a product?

Remember those product codes we found in Excel that belonged to more than one product? Let's have a look at one of them.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat examines a clue with a magnifying glass."></p>

```sql
SELECT product_name, SUM(quantity) AS units
FROM reports.workbook
WHERE product_code = 'FUR-BO-10002213'
GROUP BY product_name
ORDER BY units DESC;
```

```text
                   product_name                   | units
--------------------------------------------------+-------
 DMI Eclipse Executive Suite Bookcases            |    27
 Sauder Forest Hills Library, Woodland Oak Finish |    15
(2 rows)
```

If we grouped by `product_code` alone, the two bookcases would become one very popular bookcase! Our view contains the original workbook columns, so we'll use both the product code and the product name to tell them apart.

## Your turn!

### Step 1 — Count the units sold

Run the following query. What does each row represent?

```sql
WITH product_totals AS (
    SELECT category, product_code, product_name, SUM(quantity) AS units
    FROM reports.workbook
    GROUP BY category, product_code, product_name
)
SELECT category, product_code, units
FROM product_totals
ORDER BY units DESC, product_code, product_name
LIMIT 3;
```

```text
    category     |  product_code   | units
-----------------+-----------------+-------
 Furniture       | FUR-FU-10002501 |    84
 Office Supplies | OFF-BI-10001718 |    72
 Office Supplies | OFF-BI-10001524 |    67
(3 rows)
```

Each row represents one product. If a customer ordered five notebooks, that purchase contributed **five** to `SUM(quantity)`. `COUNT(*)` on the original worksheet would have counted just one line.

### Step 2 — Calculate the averages

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat points at the screen, inviting you to have a go."></p>

Keep the CTE and replace the final `SELECT` query, including its `ORDER BY` and `LIMIT` clauses. Group the products by `category` and return these three columns in order.

| Column | What Sales wants |
|---|---|
| `category` | The product category |
| `products` | The number of different products sold |
| `average_units` | The average number of units sold per product, rounded to two decimal places |

Which function can we use to count products now that each row represents a single product?

### Step 3 — Save the report

Put `CREATE OR REPLACE VIEW reports.category_benchmarks AS` **before** `WITH`. Although the CTE only lives for one statement, the view remembers the whole query.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT *
FROM reports.category_benchmarks
ORDER BY category;
```

```text
    category     | products | average_units
-----------------+----------+---------------
 Furniture       |      383 |         21.85
 Office Supplies |     1098 |         21.19
 Technology      |      413 |         16.99
(3 rows)
```

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We've sold an average of 21.85 units per Furniture product. Which of our two bookcases sold more than that? Easy enough to work out by eye. How about all 1,894 products?
