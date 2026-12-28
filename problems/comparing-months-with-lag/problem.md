# Comparing Months with LAG

In January 2023, Superstore recorded $14,518.06 in sales. In February, sales dropped to $4,519.89. How much did we lose in sales? Easy enough. Open the calculator, type in the two amounts and subtract one from the other.

Now do that for every month in the workbook. I'll wait. 😏

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## One row per month

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We've used `EXTRACT` to get the year and month of an order. This time we'd like a single date that represents the whole month. Let's try [`DATE_TRUNC`](https://www.postgresql.org/docs/17/functions-datetime.html#FUNCTIONS-DATETIME-TRUNC).

```sql
SELECT order_date, DATE_TRUNC('month', order_date)::date AS month_start
FROM reports.workbook
WHERE row_id = 2;
```

```text
 order_date | month_start
------------+-------------
 2023-01-04 | 2023-01-01
(1 row)
```

Phillina placed her order on 4 January. `DATE_TRUNC('month', order_date)` takes us back to midnight on the first day of that month. `::date` converts the result to a date, so we can leave out the time.

Let's group the sales by that date and round each monthly total to the nearest cent.

```sql
SELECT DATE_TRUNC('month', order_date)::date AS month_start,
       ROUND(SUM(sales), 2) AS sales
FROM reports.workbook
GROUP BY DATE_TRUNC('month', order_date)::date
ORDER BY month_start
LIMIT 3;
```

```text
 month_start |  sales
-------------+----------
 2023-01-01  | 14518.06
 2023-02-01  |  4519.89
 2023-03-01  | 56933.91
(3 rows)
```

## Looking at the previous row

Wouldn't it be handy to have January's sales right next to February's? That's exactly what [`LAG`](https://www.postgresql.org/docs/17/functions-window.html) does for us.

```sql
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_date)::date AS month_start,
           ROUND(SUM(sales), 2) AS sales
    FROM reports.workbook
    GROUP BY DATE_TRUNC('month', order_date)::date
)
SELECT month_start, sales,
       LAG(sales) OVER (ORDER BY month_start) AS previous_sales
FROM monthly
ORDER BY month_start
LIMIT 3;
```

```text
 month_start |  sales   | previous_sales
-------------+----------+----------------
 2023-01-01  | 14518.06 |
 2023-02-01  |  4519.89 |       14518.06
 2023-03-01  | 56933.91 |        4519.89
(3 rows)
```

Read the second row from left to right. We have February's sales, followed by January's. What happened to the first row? We have no sales figures for December 2022, so `LAG` returned `NULL`. Remember how `psql` displays it by default?

> [!WARNING]
> `LAG` looks at the **previous row**. If February were missing, March would be compared with January. Superstore has orders in every month from January 2023 to December 2026.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

### Step 1 — Calculate the change

Take the last query and move the `SELECT` that uses `LAG` into a second CTE called `compared`. Leave out the final `ORDER BY` and `LIMIT`. Keep the `ORDER BY` inside `OVER`, otherwise PostgreSQL won't know which month comes first.

In the outer query, return `month_start`, `sales`, `previous_sales` and a fourth column called `change`. Subtract the previous month's sales from the current month's sales. Use the rounded monthly figures, just as we would on that calculator.

### Step 2 — Save all four years

Create a view called `reports.monthly_sales_change`. Keep the first row, including its two `NULL` values. We have no idea how much sales changed in January 2023. A change of zero would mean sales stayed exactly the same!

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT *
FROM reports.monthly_sales_change
ORDER BY month_start
LIMIT 3;
```

```text
 month_start |  sales   | previous_sales |  change
-------------+----------+----------------+----------
 2023-01-01  | 14518.06 |                |
 2023-02-01  |  4519.89 |       14518.06 | -9998.17
 2023-03-01  | 56933.91 |        4519.89 | 52414.02
(3 rows)
```

So we sold $9,998.17 less in February. What happens when we cross into a new year?

```sql
SELECT *
FROM reports.monthly_sales_change
WHERE month_start BETWEEN DATE '2025-12-01' AND DATE '2026-01-01'
ORDER BY month_start;
```

```text
 month_start |  sales   | previous_sales |  change
-------------+----------+----------------+-----------
 2025-12-01  | 97502.28 |       79411.97 |  18090.31
 2026-01-01  | 44259.21 |       97502.28 | -53243.07
(2 rows)
```

January still knows how much we sold in December. Filtering the **finished report** lets us look at just two months without losing the figures we needed to do the calculation.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

A negative change means sales went down. Does it mean we lost money? To find out, we'll need a different column from our workbook.
