# Practical Exercise: The Board Meeting

The slides are almost finished. Orders, customers, sales, profits, discounts, and a chart that goes up year after year. There's just one thing missing. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Management\
> **Subject:** Two last slides
>
> Hi!
>
> The board meets on Monday, and they always want to hear about our best customers and our worst products. We need two lists.
>
> **1. Loyal customers.** The customers who placed **six or more orders in 2026**. We need the customer ID, the number of orders, and the dates of their first and last order of the year.
>
> **2. Problem products.** The products that have lost us more than **1,000 dollars in total** since 2023. We need the product ID, the number of order lines, the number of units sold and the total profit, rounded to two decimal places.
>
> Please keep both lists in the database. We'll need them during the meeting.
>
> Thanks!

Two reports, and nobody's going to show you the queries this time. You've got this! 💪

## Before you start

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

You should have a schema called `reports`. Use `\dn` to list your schemas. If it's missing, create it using `CREATE SCHEMA reports;`.

Your five tables should contain everything we migrated from the workbook. If you're missing any of it, this lesson's **Starting point** contains the finished migration. Restoring it replaces your current work in the course VM.

## Your assignment

Management has been quite specific about the names of the tables and their columns. Make sure yours match.

| Report | Table | Columns |
|---|---|---|
| Loyal customers | `reports.loyal_customers_2026` | `customer_id`, `orders`, `first_order`, `last_order` |
| Problem products | `reports.problem_products` | `product_id`, `lines`, `units`, `total_profit` |

### Step 1 — Count the orders of each customer

Write a query that counts the orders each customer placed in **2026**. Which clause keeps the orders from other years off the piles?

Sort your results by the number of orders while you're working on the query. It'll make them much easier to review.

### Step 2 — Add the first and the last order

Add two more columns to your query, the date of each customer's **first** order of 2026 and the date of their **last** one. Remember which two aggregate functions also work with dates?

### Step 3 — Keep the loyal customers

Keep only the customers with **six or more** orders. You should be left with **15 customers**.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Did PostgreSQL complain about an aggregate function? Have another look at the clause you've used for your filter.

### Step 4 — Save your first report

Once you're happy with your results, save them as `reports.loyal_customers_2026`.

### Step 5 — Summarise every product

Our second report is about products, but the profits live in `order_items`. Take a look at its columns using `\d order_items`. Which column tells us what was sold?

Write a query that returns one row for each product, with the number of order lines, the number of units sold and the total profit. Round the profit to two decimal places.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 6 — Keep the problem products

Keep only the products whose **total** profit is below -1000. You should be left with **12 products**.

### Step 7 — Save your second report

Save your results as `reports.problem_products`.

> [!TIP]
> If you need to save a report again, remove the previous version first using `DROP TABLE` followed by the name of the table.

## Check your work

Let's see how you did! Start with our most loyal customers.

```sql
SELECT * FROM reports.loyal_customers_2026
ORDER BY orders DESC, customer_id
LIMIT 5;
```

```text
 customer_id | orders | first_order | last_order
-------------+--------+-------------+------------
 EP-13915    |      8 | 2026-03-03  | 2026-12-18
 MH-18115    |      8 | 2026-01-21  | 2026-12-25
 CV-12805    |      7 | 2026-01-20  | 2026-12-25
 DO-13645    |      7 | 2026-08-19  | 2026-12-04
 SJ-20125    |      7 | 2026-03-23  | 2026-09-26
(5 rows)
```

Customer **EP-13915** again! Our most loyal customer of all time was also one of the two most loyal customers of 2026. Now let's look at the products that cost us the most.

```sql
SELECT * FROM reports.problem_products
ORDER BY total_profit
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 product_id | lines | units | total_profit
------------+-------+-------+--------------
        151 |     3 |     9 |     -8879.97
        746 |     4 |    18 |     -4589.97
        634 |     1 |     4 |     -3839.99
        681 |     5 |    27 |     -2876.12
         44 |     7 |    33 |     -1934.40
(5 rows)
```

The first product on the list was sold only three times, and it lost Superstore almost **9,000 dollars**. 😱 The board is going to have a lot to talk about!

> [!NOTE]
> Your product IDs may be different from ours. PostgreSQL generated them during the migration, and it doesn't always hand them out in the same order. The other three columns should match.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Take another look at your two reports. A customer called EP-13915. A product that's nothing but a number. Our reports are full of **IDs**, and the first thing the board will ask is "Who is that?" and "What on earth did we sell?".

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

The names are in our database, but they live in **other tables**. So far, every one of our queries has asked a single table. Soon we'll learn how to combine several of them, and we'll finally find out who those four customers without orders are.

Before that, let's put everything we've learned about summarising data to the test!
