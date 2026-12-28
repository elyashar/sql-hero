# Ranking Customers

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** A small thank you
>
> Hi!
>
> Each of our four regional managers would like to send a gift to the three customers who spent the most in their region. We've bought twelve gifts. Please don't send us a list of thirteen names! 😅
>
> Thanks!

## Whose customer is Alex?

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
SELECT region, ROUND(SUM(sales), 2) AS total_sales
FROM reports.workbook
WHERE customer_id = 'AA-10315'
GROUP BY region
ORDER BY region;
```

```text
 region  | total_sales
---------+-------------
 Central |     4780.55
 East    |       29.50
 West    |      753.51
(3 rows)
```

Alex Avila has had orders delivered to three regions. Which manager gets to count his purchases? We've checked with Sales. Each manager gets credit for the orders **delivered to their region**. We're using the sales recorded in the workbook, with no adjustments for returns.

Let's calculate the total for each customer in each region.

```sql
SELECT region, customer_id, customer_name, SUM(sales) AS total_sales
FROM reports.workbook
GROUP BY region, customer_id, customer_name
ORDER BY total_sales DESC, customer_id
LIMIT 3;
```

```text
 region  | customer_id | customer_name | total_sales
---------+-------------+---------------+-------------
 South   | SM-20320    | Sean Miller   |   23669.196
 Central | TC-20980    | Tamara Chand  |   18437.138
 West    | RB-19360    | Raymond Buch  |   14345.276
(3 rows)
```

Three rows. We have nine presents left! 🎁

## Numbering the rows

[`ROW_NUMBER()`](https://www.postgresql.org/docs/17/functions-window.html) assigns a number to each row. Let's see what happens if we ask it to start counting again whenever the region changes.

```sql
WITH customer_totals AS (
    SELECT region, customer_id, customer_name, SUM(sales) AS total_sales
    FROM reports.workbook
    GROUP BY region, customer_id, customer_name
)
SELECT region, customer_name, ROUND(total_sales, 2) AS sales,
       ROW_NUMBER() OVER (
           PARTITION BY region
           ORDER BY total_sales DESC, customer_id
       ) AS place
FROM customer_totals
ORDER BY place, region
LIMIT 8;
```

```text
 region  | customer_name |  sales   | place
---------+---------------+----------+-------
 Central | Tamara Chand  | 18437.14 |     1
 East    | Tom Ashbrook  | 13723.50 |     1
 South   | Sean Miller   | 23669.20 |     1
 West    | Raymond Buch  | 14345.28 |     1
 Central | Adrian Barton | 12181.59 |     2
 East    | Hunter Lopez  | 10522.55 |     2
 South   | Sanjit Engle  |  8805.04 |     2
 West    | Ken Lonsdale  |  8472.39 |     2
(8 rows)
```

Notice the two `ORDER BY` clauses. The one **inside** `OVER` decides who gets first place. The one **outside** decides how to display the results. Try changing the last one to `ORDER BY region, place`. Does the winner in Central change?

## What if there's a tie?

Suppose Ana and Ben both spent $100 and Cleo spent $80. We can try this in `psql` without adding any customers to Superstore. [`VALUES`](https://www.postgresql.org/docs/17/queries-values.html) lets us supply a few rows ourselves.

```sql
WITH spending(name, amount) AS (
    VALUES ('Ana', 100), ('Ben', 100), ('Cleo', 80)
)
SELECT name, amount,
       ROW_NUMBER() OVER (ORDER BY amount DESC, name) AS position,
       RANK() OVER (ORDER BY amount DESC) AS place
FROM spending
ORDER BY position;
```

```text
 name | amount | position | place
------+--------+----------+-------
 Ana  |    100 |        1 |     1
 Ben  |    100 |        2 |     1
 Cleo |     80 |        3 |     3
(3 rows)
```

`RANK()` gives Ana and Ben the same place because we asked it to compare only the amounts. Cleo comes third. `ROW_NUMBER()` gives everybody a different number. We used the name to decide who goes first when two amounts are equal.

For Superstore, we'll use `customer_id` in ascending order to settle ties. Remember Harry Olson? Using the customer's name could leave us exactly where we started. 😉

## Your turn!

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat points at the screen, inviting you to have a go."></p>

Create a view called `reports.regional_top_three`. Give each manager **exactly three** customers, ranked by their total sales in that region.

1. Keep `customer_totals` from the example. Put the query that assigns the row numbers in a second CTE called `ranked`. Include the customer ID this time and remove the final `LIMIT`.
2. In the outer query, keep places 1 to 3 in each region. Remember where we filtered the bookcases.
3. Return `region`, `place`, `customer_id`, `customer_name` and `total_sales`, in that order. Rank using the full amounts and round the sales to two decimal places for display.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT region, COUNT(*) AS gifts
FROM reports.regional_top_three
GROUP BY region
ORDER BY region;
```

```text
 region  | gifts
---------+-------
 Central |     3
 East    |     3
 South   |     3
 West    |     3
(4 rows)
```

```sql
SELECT region, customer_name, total_sales
FROM reports.regional_top_three
WHERE place = 1
ORDER BY region;
```

```text
 region  | customer_name | total_sales
---------+---------------+-------------
 Central | Tamara Chand  |    18437.14
 East    | Tom Ashbrook  |    13723.50
 South   | Sean Miller   |    23669.20
 West    | Raymond Buch  |    14345.28
(4 rows)
```

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We used `ORDER BY` inside a window to put customers in order of spending. If we put our monthly sales in chronological order instead, could we ask PostgreSQL to look at the previous row?
