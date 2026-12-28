# Practical Exercise: The Action Plan

The board has read every one of our reports, and they've stopped asking questions. Now they want to **do** something. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Management\
> **Subject:** Two decisions
>
> Hi!
>
> The board has approved two actions for the new year, and each of them needs a list.
>
> **1. A gift for our best customers.** Every customer who spent more than **5,000 dollars in 2026** will receive one. We need the customer ID, the name, the segment, the number of orders they placed in 2026 and their total sales, rounded to two decimal places.
>
> **2. A phone call to our unhappiest customers.** Customer Service will ring everyone who has returned **three or more orders** since 2023. We need the customer ID, the name, the number of orders they've placed, how many of them were returned and their return rate, rounded to one decimal place.
>
> Names on both lists this time, please!
>
> Thanks!

Two reports, and nobody's going to show you the queries. You've got this! 💪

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
| Best customers | `reports.best_customers_2026` | `customer_id`, `name`, `segment`, `orders`, `total_sales` |
| Frequent returners | `reports.frequent_returners` | `customer_id`, `name`, `orders`, `returned`, `return_rate` |

### Step 1 — Travel from customers to sales

The names live in `customers` and the sales in `order_items`. Which table sits between them? Write a query that joins all three and take a look at a few of its rows using `LIMIT`.

### Step 2 — Keep the orders of 2026

Only the orders placed in **2026** count for the gift. Which of your three tables knows when an order was placed?

### Step 3 — Summarise each customer

Turn your rows into **one row per customer**, with the number of orders and the total sales. Remember which columns keep our piles apart and which ones are only there to be shown.

Sort your results by total sales while you're working. Raymond Buch should be at the top, with **3 orders** and 14,203.28 dollars.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Did Raymond get 6 orders instead of 3? Ask yourself what one row of your join represents.

### Step 4 — Keep the big spenders

Keep only the customers whose total sales are **above 5000**. You should be left with **22 customers**.

### Step 5 — Save your first report

Once you're happy with your results, save them as `reports.best_customers_2026`.

### Step 6 — Find out which orders came back

The second report is about returns, so we can leave `order_items` alone. Write a query that shows every order next to its customer, with something that tells us whether the order was returned.

Most orders never came back. Which kind of join keeps them in your results?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 7 — Summarise each customer

Turn your rows into one row per customer, with the number of orders, the number of returned orders and the **return rate** as a percentage. Round the rate to one decimal place.

Is every rate 0? We ran into that in the previous lesson.

### Step 8 — Keep the frequent returners

Keep only the customers with **three or more** returned orders. You should be left with **6 customers**.

### Step 9 — Save your second report

Save your results as `reports.frequent_returners`.

> [!TIP]
> If you need to save a report again, remove the previous version first using `DROP TABLE` followed by the name of the table.

## Check your work

Let's see how you did! Start with the customers who'll be getting a gift.

```sql
SELECT * FROM reports.best_customers_2026
ORDER BY total_sales DESC
LIMIT 5;
```

```text
 customer_id |      name      |   segment   | orders | total_sales
-------------+----------------+-------------+--------+-------------
 RB-19360    | Raymond Buch   | Consumer    |      3 |    14203.28
 TA-21385    | Tom Ashbrook   | Home Office |      2 |    13723.50
 HL-15040    | Hunter Lopez   | Consumer    |      2 |    10522.55
 SV-20365    | Seth Vernon    | Consumer    |      4 |     8459.94
 GT-14635    | Grant Thornton | Corporate   |      1 |     8167.42
(5 rows)
```

Take a look at the last of those five. Grant Thornton placed a single order in 2026, and it's the one with the 3D printer that lost us 3,840 dollars. He's getting a gift anyway. 😅

Now for the customers who'll be getting a phone call.

```sql
SELECT * FROM reports.frequent_returners
ORDER BY return_rate DESC;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |       name        | orders | returned | return_rate
-------------+-------------------+--------+----------+-------------
 DE-13255    | Deanra Eno        |      5 |        3 |        60.0
 BS-11755    | Bruce Stewart     |      7 |        3 |        42.9
 BH-11710    | Brosina Hoffman   |      8 |        3 |        37.5
 MV-17485    | Mark Van Huff     |      9 |        3 |        33.3
 KB-16585    | Ken Black         |     12 |        3 |        25.0
 EH-14125    | Eugene Hildebrand |     14 |        3 |        21.4
(6 rows)
```

Deanra Eno has sent back **three of her five orders**. Customer Service will want to start with her. And there's Brosina Hoffman, whose orders we looked at in the previous lesson.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 Your reports are no longer full of IDs. They're full of people and products!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

We've spent three sections asking questions, and our five tables have answered every one of them. But a few things never made it out of `staging`. The shipping details. The regional managers. And two orders that still don't know which Harry Olson they belong to.

To give them a proper home, we'll have to **change** the database we designed. That's where we're heading next.

Before that, let's put everything we've learned about joining tables to the test!
