# Totals and Averages

1,722 orders from 700 customers. The opening slide is ready, and you know what comes after **how many**, don't you? 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** The money slide
>
> Hi!
>
> Management has asked us for the second slide of the presentation, and it's all about money.
>
> Before we look at 2026, we'd like a few figures for all four years. How much have we sold altogether? What's our total profit? And how big is a typical sale?
>
> Thanks!

Back in Excel, we'd have scrolled all the way down to the bottom of the **Sales** column and typed a `SUM` formula. Let's see how PostgreSQL does it.

## Adding up a column

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We met `SUM` briefly at the end of the migration, when we made sure that not a single cent had gone missing. It's an aggregate function, just like `COUNT`. Instead of counting the rows, it **adds up** the values of a column.

```sql
SELECT SUM(sales) FROM order_items;
```

```text
     sum
--------------
 2325452.4863
(1 row)
```

More than **2.3 million dollars**! 🎉 Let's add our total profit, round both amounts and give them proper names.

```sql
SELECT ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM order_items;
```

```text
 total_sales | total_profit
-------------+--------------
  2325452.49 |    291966.25
(1 row)
```

We've placed one function inside another. PostgreSQL works from the **inside out**. It adds up all 10,186 values first and then rounds the total.

> [!WARNING]
> Don't do it the other way round! `SUM(ROUND(sales, 2))` rounds every sale before adding it, and 10,186 tiny differences add up. We'd end up with 2,325,452.66 instead of 2,325,452.49. Add first, round last.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## The typical sale

How big is a typical sale? We could divide our total by the number of rows. PostgreSQL has a function that does exactly that.

```sql
SELECT ROUND(AVG(sales), 2) AS average_sale
FROM order_items;
```

```text
 average_sale
--------------
       228.30
(1 row)
```

`AVG` calculates the **average** of a column. On average, each order line brings in about **228 dollars**.

## The smallest and the largest

An average doesn't tell the whole story. How far apart are our smallest and our largest sales?

```sql
SELECT MIN(sales) AS smallest_sale,
       MAX(sales) AS largest_sale
FROM order_items;
```

```text
 smallest_sale | largest_sale
---------------+--------------
         0.444 |     22638.48
(1 row)
```

Recognise those two? The sale of **44 cents** and our old friend **Row ID 227**. In the previous section, we found them using `ORDER BY` and `LIMIT`. `MIN` and `MAX` are quicker, but they only return the **value**. They can't tell us which row it came from.

`MIN` and `MAX` aren't just for numbers. They also work with dates.

```sql
SELECT MIN(order_date) AS first_order,
       MAX(order_date) AS last_order
FROM orders;
```

```text
 first_order | last_order
-------------+------------
 2023-01-03  | 2026-12-30
(1 row)
```

Our very first order arrived on **3 January 2023** and our most recent one on **30 December 2026**. Here are the five aggregate functions we'll be using throughout the course.

| Function | What does it return? |
|---|---|
| `COUNT` | The number of rows |
| `SUM` | The total of a column |
| `AVG` | The average of a column |
| `MIN` | The smallest value in a column |
| `MAX` | The largest value in a column |

## Summarising some of the rows

Remember what we discovered about full-price sales? Whenever Superstore sold something without a discount, it made money. Let's see how much.

```sql
SELECT COUNT(*) AS lines,
       ROUND(SUM(profit), 2) AS total_profit
FROM order_items
WHERE discount = 0;
```

```text
 lines | total_profit
-------+--------------
  4921 |    326447.60
(1 row)
```

Wait a minute. Our full-price sales made a profit of **326,447 dollars**, but our total profit is only 291,966. Where did the rest go?

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Let's look at the other end of the scale, the lines sold with a discount of 50% or more.

```sql
SELECT COUNT(*) AS lines,
       ROUND(SUM(profit), 2) AS total_profit
FROM order_items
WHERE discount >= 0.5;
```

```text
 lines | total_profit
-------+--------------
   940 |    -97536.62
(1 row)
```

There it is! 😱 Those 940 lines **lost** more than 97,000 dollars. That's a third of everything Superstore earned in four years. The Finance department will definitely want to hear about this.

## Your turn!

But first, they'd like their slide.

> **From:** Finance Department\
> **Subject:** Re: The money slide
>
> Thanks for the totals!
>
> Could we have the same figures for **2026** on its own? We need the number of order lines, the total sales, the total profit and the average sale. Please round the three amounts to **two decimal places**.
>
> Call the columns `lines`, `total_sales`, `total_profit` and `average_sale`, and keep them with our other reports.
>
> Thanks!

Write a query that returns **one row** with the four figures. Once you're happy with it, save the result as `reports.sales_2026` using `CREATE TABLE AS`.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

> [!TIP]
> There's no date in `order_items`. Remember how we found the lines from 2026 in the year-end review? The year is hiding in the middle of every order ID, so `order_id LIKE '%-2026-%'` will do the trick. And if you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.sales_2026;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 lines | total_sales | total_profit | average_sale
-------+-------------+--------------+--------------
  3375 |   745026.60 |     95761.07 |       220.75
(1 row)
```

Almost a third of four years' sales in a single year! If your figures are different, remove the table with `DROP TABLE reports.sales_2026;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

We needed one query for the full-price lines and another for the deep discounts. Superstore offers **twelve** different discounts. Do we need twelve queries? Couldn't we ask for the discount and its total side by side?

```sql
SELECT discount, SUM(profit)
FROM order_items;
```

```text
ERROR:  column "order_items.discount" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT discount, SUM(profit)
               ^
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

PostgreSQL is confused, and it has a point. `SUM(profit)` is **one** value, while `discount` has 10,186 of them. Which one should it show next to the total?

In the next lesson, we'll learn how to ask for one total **per discount**.
