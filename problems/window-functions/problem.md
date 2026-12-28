# Window Functions

We sold 27 DMI bookcases and 15 Sauder bookcases. We also know that the average for Furniture was 21.85 units per product. Wouldn't it be nice if PostgreSQL could put that average right next to each product?

| Product | Units | Category average |
|---|---:|---:|
| DMI bookcase | 27 | 21.85 |
| Sauder bookcase | 15 | 21.85 |

There's a little problem. When we used `GROUP BY category` in the previous lesson, all 383 Furniture products disappeared into a single row. How do we keep them?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## Keeping the individual rows

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's use a much smaller example first. Remember the three items in Phillina's order? Try this.

```sql
SELECT row_id, sales, SUM(sales) OVER () AS order_total
FROM reports.workbook
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

```text
 row_id |  sales  | order_total
--------+---------+-------------
      2 |    3.54 |     288.060
      3 |  11.784 |     288.060
      4 | 272.736 |     288.060
(3 rows)
```

See the difference? `SUM(sales)` adds up the amounts, and `OVER ()` tells PostgreSQL to do that calculation across all the rows left by our `WHERE` clause. We get to see the total **and** the individual amounts. We've just used our first [window function](https://www.postgresql.org/docs/17/tutorial-window.html)! 🥳

## A window for each order

What would happen if we removed `WHERE`? Every row would show the sales total for the whole company. Let's give PostgreSQL a way to tell where one order ends and the next begins.

```sql
SELECT row_id, order_id, sales,
       SUM(sales) OVER (PARTITION BY order_id) AS order_total
FROM reports.workbook
ORDER BY row_id
LIMIT 5;
```

```text
 row_id |    order_id    |  sales  | order_total
--------+----------------+---------+-------------
      1 | US-2023-103800 |  16.448 |      16.448
      2 | US-2023-112326 |    3.54 |     288.060
      3 | US-2023-112326 |  11.784 |     288.060
      4 | US-2023-112326 | 272.736 |     288.060
      5 | US-2023-141817 |  19.536 |      19.536
(5 rows)
```

`PARTITION BY order_id` puts rows with the same order ID together for the calculation. Rows 2, 3 and 4 share one total. Row 5 belongs to another order, so it gets its own order's total. The `LIMIT` only affects how many rows we see.

## Back to our bookcases

We can use exactly the same idea with `AVG`. First we'll give each product a row, then we'll calculate the average for its category. Notice the comma between the two CTEs. We only write `WITH` once.

```sql
WITH product_totals AS (
    SELECT category, product_code, product_name, SUM(quantity) AS units
    FROM reports.workbook
    GROUP BY category, product_code, product_name
), compared AS (
    SELECT *,
           AVG(units) OVER (PARTITION BY category) AS average_units
    FROM product_totals
)
SELECT product_name, units, ROUND(average_units, 2) AS average_units
FROM compared
WHERE product_code = 'FUR-BO-10002213'
ORDER BY units DESC;
```

```text
                   product_name                   | units | average_units
--------------------------------------------------+-------+---------------
 DMI Eclipse Executive Suite Bookcases            |    27 |         21.85
 Sauder Forest Hills Library, Woodland Oak Finish |    15 |         21.85
(2 rows)
```

Why did we leave the `WHERE` clause until the end? Try moving it inside `compared`, immediately after `FROM product_totals`. What average do you get?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat points at the screen, inviting you to have a go."></p>

**21.00**! We've accidentally thrown away the other 381 Furniture products before calculating the average. PostgreSQL applies `WHERE` before calculating window functions in the same `SELECT`. The extra CTE lets us calculate the average first and filter the result afterwards.

## Your turn!

Sales would like a list of **all the products that sold more units than the average for their own category**.

1. Go back to the original query with both CTEs. Remove the filter for the two bookcases.
2. In the final `SELECT`, keep the rows where `units` is greater than the full category average. Return `category`, `product_code`, `product_name`, `units` and `average_units`, in that order. Round only the displayed average to two decimal places.
3. Save the query as `reports.above_average_products`.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT category, COUNT(*) AS products
FROM reports.above_average_products
GROUP BY category
ORDER BY category;
```

```text
    category     | products
-----------------+----------
 Furniture       |      162
 Office Supplies |      492
 Technology      |      186
(3 rows)
```

```sql
SELECT product_name, units, average_units
FROM reports.above_average_products
WHERE product_code = 'FUR-BO-10002213';
```

```text
             product_name              | units | average_units
---------------------------------------+-------+---------------
 DMI Eclipse Executive Suite Bookcases |    27 |         21.85
(1 row)
```

One bookcase made it! Now we can answer the same question about every product in Superstore's catalogue.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

The regional managers would each like a list of their three biggest customers. We've used `LIMIT 3` plenty of times. How do we get three rows **per region**?
