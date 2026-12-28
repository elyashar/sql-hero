# Grouping Rows

Our numbers have caused quite a stir on the Finance floor. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** Do our discounts pay off?
>
> Hi!
>
> We can't stop thinking about those 940 lines. A discount of 50% or more, and almost 100,000 dollars lost!
>
> We'd like to see the whole picture. For **every discount** we offer, could you tell us how many order lines we sold, the total sales and the total profit?
>
> Thanks!

Superstore offers twelve different discounts. With what we know so far, that's twelve queries, each with a different `WHERE` clause.

<p align="center"><img src="../../assets/endless-inserts-cat.png" width="350" alt="The SQL Hero cat has grown a long white beard while typing one INSERT statement after another."></p>

There must be a better way!

## Making piles

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's start with something smaller. Our customers belong to one of three segments. How many customers are there in each?

Imagine printing every customer on a sheet of paper and sorting the sheets into **three piles**, one for each segment. Once the piles are ready, we'd only need to count the sheets in each of them.

<p align="center"><img src="../../assets/segments-cat.png" width="360" alt="The exhausted SQL Hero cat slumps over three piles of paperwork labelled Consumer, Corporate and Home Office."></p>

That's exactly what `GROUP BY` does.

```sql
SELECT segment, COUNT(*) AS customers
FROM customers
GROUP BY segment
ORDER BY segment;
```

```text
   segment   | customers
-------------+-----------
 Consumer    |       416
 Corporate   |       239
 Home Office |       149
(3 rows)
```

One query, three answers! We bumped into [`GROUP BY`](https://www.postgresql.org/docs/17/queries-table-expressions.html#QUERIES-GROUP) while we were untangling our Harry Olsons, and we promised we'd come back to it. Let's break down our query.

| Clause | Meaning |
|---|---|
| `FROM customers` | Which table do we want to retrieve the rows from? |
| `GROUP BY segment` | Put the rows with the same segment on the same pile. |
| `SELECT segment, COUNT(*)` | For each pile, show its segment and count its rows. |
| `ORDER BY segment` | Sort the results. |

Without `GROUP BY`, an aggregate function summarises the whole table into one row. With `GROUP BY`, we get **one row per pile**. From now on, we'll call those piles **groups**.

## Sorting the groups

We can sort our groups by the result of an aggregate function. Let's count the products in each category and place the largest category at the top.

```sql
SELECT category, COUNT(*) AS products
FROM products
GROUP BY category
ORDER BY products DESC;
```

```text
    category     | products
-----------------+----------
 Office Supplies |     1098
 Technology      |      413
 Furniture       |      383
(3 rows)
```

More than half of our catalogue consists of office supplies.

## Grouping by more than one column

Every category is divided into sub-categories. If we group by both columns, PostgreSQL makes a pile for each **combination** it finds. Office supplies have quite a few sub-categories, so let's leave them out using `WHERE`.

```sql
SELECT category, sub_category, COUNT(*) AS products
FROM products
WHERE category <> 'Office Supplies'
GROUP BY category, sub_category
ORDER BY category, products DESC;
```

```text
  category  | sub_category | products
------------+--------------+----------
 Furniture  | Furnishings  |      188
 Furniture  | Chairs       |       88
 Furniture  | Tables       |       57
 Furniture  | Bookcases    |       50
 Technology | Phones       |      189
 Technology | Accessories  |      147
 Technology | Machines     |       64
 Technology | Copiers      |       13
(8 rows)
```

Did you notice where `WHERE` goes? It comes **before** `GROUP BY`. PostgreSQL removes the office supplies first and only then sorts the remaining products into piles.

## The golden rule

What happens if we forget to mention one of our columns in `GROUP BY`?

```sql
SELECT category, sub_category, COUNT(*) AS products
FROM products
GROUP BY category;
```

```text
ERROR:  column "products.sub_category" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT category, sub_category, COUNT(*) AS products
                         ^
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

That's the error we ran into at the end of the previous lesson, and now it makes sense. We've asked for one row per category, but the **Furniture** pile contains bookcases, chairs, furnishings and tables. Which sub-category should PostgreSQL show?

> [!WARNING]
> Every column in our `SELECT` clause must either appear in `GROUP BY` or be used inside an aggregate function.

## Summarising every order

Groups get really interesting when we combine them with `SUM`. Our biggest sale, Row ID 227, was only one line of a larger order. Which are our five biggest **orders**?

```sql
SELECT order_id,
       COUNT(*) AS lines,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM order_items
GROUP BY order_id
ORDER BY total_sales DESC
LIMIT 5;
```

```text
    order_id    | lines | total_sales | total_profit
----------------+-------+-------------+--------------
 US-2023-145317 |     7 |    23661.23 |     -1789.73
 US-2025-118689 |     5 |    18336.74 |      8762.39
 US-2026-140151 |     3 |    14052.48 |      6734.47
 US-2026-127180 |     4 |    13716.46 |      4597.17
 US-2023-139892 |     7 |    10539.90 |     -1878.79
(5 rows)
```

PostgreSQL has made **5,109 piles**, one for each order. It has counted the lines in each pile, added up their sales and their profits, sorted the piles by their total and handed us the first five.

Take a look at the first one. That's the order Row ID 227 belongs to. Seven lines, more than **23,000 dollars**, and the order as a whole **still lost money**. 😱

Do you remember the order in which PostgreSQL processes a query? `GROUP BY` has its own place in the list.

| Step | Clause | What happens? |
|---|---|---|
| 1 | `FROM` | PostgreSQL reads the table. |
| 2 | `WHERE` | It removes the rows we don't want. |
| 3 | `GROUP BY` | It sorts the remaining rows into groups. |
| 4 | `SELECT` | It calculates one row for each group. |
| 5 | `ORDER BY` | It sorts the results. |
| 6 | `LIMIT` | It keeps the first few. |

## Your turn!

Time to answer Finance. For every discount, they'd like the number of order lines, the total sales and the total profit.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that groups our order items by `discount`. Round both amounts to **two decimal places** and name your columns as follows.

| Column | Contents |
|---|---|
| `discount` | The discount |
| `lines` | The number of order lines sold with that discount |
| `total_sales` | The total sales of those lines |
| `total_profit` | The total profit of those lines |

Once you're happy with your results, save them as `reports.profit_by_discount` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.profit_by_discount ORDER BY discount;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 discount | lines | total_sales | total_profit
----------+-------+-------------+--------------
        0 |  4921 |  1104422.21 |    326447.60
      0.1 |    96 |    54952.50 |      9099.97
     0.15 |    52 |    27558.52 |      1418.99
      0.2 |  3702 |   773759.11 |     91020.37
      0.3 |   230 |   104474.07 |    -10513.45
     0.32 |    27 |    14493.46 |     -2391.14
      0.4 |   207 |   116497.76 |    -23086.37
     0.45 |    11 |     5484.97 |     -2493.11
      0.5 |    66 |    58918.54 |    -20506.43
      0.6 |   149 |     7105.94 |     -6164.35
      0.7 |   424 |    40805.27 |    -40300.57
      0.8 |   301 |    16980.15 |    -30565.27
(12 rows)
```

Read the last column from top to bottom. Up to a discount of 20%, Superstore makes money. From **30%** onwards, every single discount **loses** money! 😱

If your table doesn't look right, remove it with `DROP TABLE reports.profit_by_discount;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Finance now knows **which discounts** are costing us money. Their next question is easy to guess. Which **orders** are responsible for the biggest losses?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We know how to calculate the total profit of every order. But how do we keep only the orders that lost more than 1,000 dollars? `WHERE` removes rows **before** the groups are made, when there are no totals to look at yet. We'll need a new clause for that.
