# Final Project: One Last Email

Remember the email asking us to create a database and a user? We've come a long way since then. There's one last message in our inbox. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Board of Directors\
> **Subject:** Before we send those congratulations…
>
> Hi!
>
> For each region, which month in 2026 had the biggest increase in sales compared with the previous month? We're interested in the increase in dollars.
>
> Did any of those four months actually end in a loss? If so, who should we speak to and how much did the region lose?
>
> Please keep the figures for all twelve months so we can follow up.
>
> Thanks!

How would you tackle this? Take a minute before scrolling down. Which tables or views would you use? What should each row of the finished report represent?

<p align="center"><img src="../../assets/blueprint-cat.png" width="270" alt="The SQL Hero cat studies a set of plans."></p>

## Your assignment

Open your terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Create a view called `reports.regional_months`. Each row should represent **one month in one region**. Use the sales and profit recorded in `reports.workbook` and look up the managers in `regions`. Here's what the directors would like to see, in this order.

| Column | Meaning |
|---|---|
| `region` | The region the orders were delivered to |
| `manager` | The regional manager's name |
| `month_start` | The first day of the month, as a date |
| `sales` | Sales for that month |
| `previous_sales` | Sales for the previous month in the same region |
| `sales_change` | This month's sales minus the previous month's sales |
| `profit` | The month's total profit |
| `result` | `Loss`, `Break-even` or `Profit`, according to the monthly profit |
| `place` | The position of this month's sales change within its region in 2026, starting at 1 for the biggest increase |

Round the monthly sales and profit totals to two decimal places. Use those rounded amounts for the rest of the report. If two changes are equal, give the earlier month the better position.

## Where do I start?

Try writing one query at a time. When it works, give it a name using `WITH` and use it in the next query. You can run `SELECT * FROM monthly ORDER BY region, month_start LIMIT 5;` after your first CTE to check it before you go any further.

### Step 1 — Add up the figures

Group the order items by region and month. Keep **all four years** for now. You should have 192 rows. Can you explain where that number comes from?

### Step 2 — Look back one month

Use `LAG` to put the previous month's sales alongside each total. What goes inside `PARTITION BY`? Which column decides the order?

> [!WARNING]
> If we throw away 2025 too early, January 2026 will have nothing to compare itself with. Keep December until you've calculated the previous sales for January.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

### Step 3 — Keep 2026 and calculate the changes

Filter the result of the previous step to keep just 2026. Calculate `sales_change`. At this point you should have 48 rows. For example, the South sold $4,815.59 in January, down from $10,897.02 in December.

### Step 4 — Find the managers and rank the months

Join the result to `regions`. Use `CASE` to label the monthly profit and `ROW_NUMBER()` to assign each month its place. The directors are interested in the **biggest increase**. A month with $30,000 in sales might have had $40,000 the month before!

Save the complete query as a view. Keep all 48 rows so the directors can look up any month they like.

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT region, COUNT(*) AS months, COUNT(previous_sales) AS comparisons
FROM reports.regional_months
GROUP BY region
ORDER BY region;
```

```text
 region  | months | comparisons
---------+--------+-------------
 Central |     12 |          12
 East    |     12 |          12
 South   |     12 |          12
 West    |     12 |          12
(4 rows)
```

Let's check January in the South.

```sql
SELECT sales, previous_sales, sales_change, place
FROM reports.regional_months
WHERE region = 'South' AND month_start = DATE '2026-01-01';
```

```text
  sales  | previous_sales | sales_change | place
---------+----------------+--------------+-------
 4815.59 |       10897.02 |     -6081.43 |    11
(1 row)
```

## Reply to the directors

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat points at the screen, inviting you to have a go."></p>

Write one last `SELECT` against your new view. Return the region, manager, month, sales change and profit for the month in first place in each region. You should have four rows. Can you spot the manager we need to speak to?

Before you leave the terminal, try writing your reply in one sentence. Include the region, month, increase in sales, loss and the manager's name. You can keep it to yourself. **Check** verifies your view, and we'll compare answers at the end of the course.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 You've just built a report for Superstore's board of directors! We started with three worksheets and a question about a customer who appeared three times. Look what you can ask your database now.

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat celebrates amid a shower of confetti."></p>

One last quiz stands between you and the end of the course. Ready?
