# Practical Exercise: The Year-End Review

You've spent the week answering questions from Sales, Finance, Logistics, Customer Service and Marketing. Word has reached the top floor. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Management\
> **Subject:** Year-end review
>
> Hi!
>
> We're preparing our review of 2026, and we've heard you're the person to ask. We need two lists.
>
> **1. Express December.** The orders placed in December 2026 that we shipped on the same day or the day after. We need the order ID, both dates and the number of days we took to ship.
>
> **2. Deep discounts.** The order lines from 2026 with a discount of 50% or more and a sales amount of 500 dollars or more. We need the row ID, the order ID, the sales amount, the discount and the price per unit, rounded to two decimal places.
>
> Please keep both lists in the database so we can refer to them during the meeting.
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
| Express December | `reports.express_december` | `order_id`, `order_date`, `ship_date`, `days_to_ship` |
| Deep discounts | `reports.deep_discounts_2026` | `row_id`, `order_id`, `sales`, `discount`, `unit_price` |

### Step 1 — Find December's express orders

Write a query that retrieves the orders placed in **December 2026** that took **one day or less** to ship. Calculate the number of days and name the column `days_to_ship`.

Sort your results by date while you're working on the query. It'll make them much easier to review.

### Step 2 — Save your first report

Once you're happy with your results, save them as `reports.express_december`.

### Step 3 — Find the year

Take a look at the columns in `order_items` using `\d order_items`. There's no date in there! How are we supposed to know which lines belong to 2026?

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Retrieve a few order IDs and study them carefully. Notice anything about the middle part? Write a query that counts the order lines from 2026 using a **pattern**.

You should find **3,375 lines**. Did you get 3,376? One order from 2025 happens to have `2026` in the last part of its ID. Make your pattern a little more precise by including the hyphens.

### Step 4 — Find the deep discounts

Add the remaining conditions to your query. Calculate the price per unit, round it to two decimal places and name the column `unit_price`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 5 — Save your second report

Save your results as `reports.deep_discounts_2026`.

> [!TIP]
> If you need to save a report again, remove the previous version first using `DROP TABLE` followed by the name of the table.

## Check your work

Let's see how you did! Start by counting the rows in each report.

```sql
SELECT COUNT(*) FROM reports.express_december;
```

```text
 count
-------
    19
(1 row)
```

```sql
SELECT COUNT(*) FROM reports.deep_discounts_2026;
```

```text
 count
-------
    17
(1 row)
```

Now let's look at the five largest discounted sales.

```sql
SELECT * FROM reports.deep_discounts_2026
ORDER BY sales DESC
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 row_id |    order_id    |  sales   | discount | unit_price
--------+----------------+----------+----------+------------
   9319 | US-2026-168116 |  7999.98 |      0.5 |    2000.00
   7442 | US-2026-134845 | 2549.985 |      0.7 |     510.00
   9846 | US-2026-122714 |  1889.99 |      0.8 |     378.00
   9120 | US-2026-120390 | 1633.188 |      0.7 |     408.30
   8332 | US-2026-128363 | 1614.582 |      0.7 |     269.10
(5 rows)
```

Recognise any of those row IDs? Four of them also appear in the list of our **worst margins**. Management is going to have a lot to talk about!

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Every question we've answered in this section was about **individual rows**. The biggest sale. The slowest order. The worst margin. But what if Management asked how much we sold in 2026 **altogether**? Or which month was our busiest?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Before we start adding things up, let's put everything we've learned about asking questions to the test!
