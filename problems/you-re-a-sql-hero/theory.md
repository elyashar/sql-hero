# You're a SQL Hero!

So, who got the phone call? 📞

<p align="center"><img src="../../assets/youve-got-mail.webp" width="300" alt="The tabby delivers a sealed airmail envelope."></p>

> **To:** Board of Directors\
> **Subject:** Re: Before we send those congratulations…
>
> Hi!
>
> In November 2026, sales in the South rose by **$16,580.47** compared with October, but the region lost **$1,624.81** that month. I'd speak to **Fred Suzuki**.
>
> The other three regions all made a profit in the month of their biggest increase.

Here's one way to get the figures for that reply. You can run it in `psql` in the final project's terminal.

```sql
SELECT region, manager, month_start, sales_change, profit
FROM reports.regional_months
WHERE place = 1
ORDER BY region;
```

```text
 region  |      manager      | month_start | sales_change |  profit
---------+-------------------+-------------+--------------+----------
 Central | Roxanne Rodriguez | 2026-03-01  |     12169.76 |  2054.64
 East    | Chuck Magee       | 2026-11-01  |     13294.07 |  9392.26
 South   | Fred Suzuki       | 2026-11-01  |     16580.47 | -1624.81
 West    | Sadie Pawthorne   | 2026-03-01  |     20452.08 |  9309.77
(4 rows)
```

Did you get the same answer? Then congratulations! You've just finished your Superstore migration project. 🥳

<p align="center"><img src="../../assets/sql-hero.webp" width="340" alt="SQL Hero — The Primary Key. An orange tabby carries a key across the rooftops towards a database."></p>

## Remember your first day?

We opened an Excel workbook and found Phillina Ober three times in the first four rows. Today we can change her name in **one place**, find every order she's placed and tell the directors how much her region sold last November. We can even show them the original worksheet again, straight from the tables you built.

You created a PostgreSQL user and a database, designed the tables, imported the data, caught mistakes in the workbook and changed the design without losing the orders. And when the directors asked a question nobody had thought of on day one, you knew where to look.

## One for the road

Imagine Fred calls back. “OK, I see the loss. Which products should I look at first?”

<p align="center"><img src="../../assets/detective-cat.webp" width="270" alt="The tabby inspects a highlighted column through a magnifying glass."></p>

Here's where I'd start.

```sql
SELECT sub_category, ROUND(SUM(profit), 2) AS profit
FROM reports.workbook
WHERE region = 'South'
  AND order_date >= DATE '2026-11-01'
  AND order_date < DATE '2026-12-01'
GROUP BY sub_category
ORDER BY profit
LIMIT 3;
```

```text
 sub_category |  profit
--------------+----------
 Machines     | -3839.99
 Tables       |  -845.33
 Bookcases    |   -81.44
(3 rows)
```

Hang on a minute. How could Machines alone lose $3,839.99 if the whole region only lost $1,624.81? Try removing `LIMIT 3`. Which other products helped make up the difference?

That one's yours. Thanks for spending your first days at Superstore with us! 🐾
