# Summarising Joined Tables

Our 22 worst lines have landed on the Finance floor, and they've raised more questions than they answered. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** Where do we make our money?
>
> Hi!
>
> Printers, binding systems, conference tables... That list was an eye-opener! Now we'd like to see the whole picture.
>
> How much do we sell and earn in each **category**? And in each **sub-category**?
>
> By the way, the board has asked whether we could redo the problem products slide. With names, please!
>
> Thanks!

We know how to make piles with `GROUP BY`, and we know how to join tables. The profit lives in `order_items` and the category lives in `products`. Can we do both at once?

## Piles from another table

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's join our order lines to the catalogue and group the result by category.

```sql
SELECT p.category,
       COUNT(*) AS lines,
       ROUND(SUM(i.sales), 2) AS total_sales,
       ROUND(SUM(i.profit), 2) AS total_profit
FROM order_items AS i
JOIN products AS p ON i.product_id = p.product_id
GROUP BY p.category
ORDER BY total_profit DESC;
```

```text
    category     | lines | total_sales | total_profit
-----------------+-------+-------------+--------------
 Technology      |  1865 |   839893.28 |    146543.38
 Office Supplies |  6124 |   731132.15 |    125816.38
 Furniture       |  2197 |   754427.06 |     19606.50
(3 rows)
```

It works! The amounts come from one table and the piles from another. PostgreSQL **joins first**. It places each order line next to its product, and only then sorts those wide rows into piles.

<p align="center"><img src="../../assets/segments-cat.png" width="360" alt="The exhausted SQL Hero cat slumps over three piles of paperwork labelled Consumer, Corporate and Home Office."></p>

Our list of steps has grown a little.

| Step | Clause | What happens? |
|---|---|---|
| 1 | `FROM` and `JOIN` | PostgreSQL reads the tables and matches their rows. |
| 2 | `WHERE` | It removes the rows we don't want. |
| 3 | `GROUP BY` | It sorts the remaining rows into groups. |
| 4 | `HAVING` | It removes the groups we don't want. |
| 5 | `SELECT` | It calculates one row for each group. |
| 6 | `ORDER BY` | It sorts the results. |
| 7 | `LIMIT` | It keeps the first few. |

And look at those figures. Our three categories sell roughly the same, but **Furniture** has earned less than 20,000 dollars in four years!

## Names for the board

Let's redo the problem products slide. Last time we grouped our order lines by `product_id` and kept the products that lost more than 1,000 dollars in total. All we have to add is the join.

```sql
SELECT p.name AS product,
       COUNT(*) AS lines,
       SUM(i.quantity) AS units,
       ROUND(SUM(i.profit), 2) AS total_profit
FROM order_items AS i
JOIN products AS p ON i.product_id = p.product_id
GROUP BY p.product_id, p.name
HAVING SUM(i.profit) < -1000
ORDER BY total_profit
LIMIT 5;
```

```text
                         product                          | lines | units | total_profit
----------------------------------------------------------+-------+-------+--------------
 Cubify CubeX 3D Printer Double Head Print                |     3 |     9 |     -8879.97
 Lexmark MX611dhe Monochrome Laser Printer                |     4 |    18 |     -4589.97
 Cubify CubeX 3D Printer Triple Head Print                |     1 |     4 |     -3839.99
 Chromcraft Bull-Nose Wood Oval Conference Tables & Bases |     5 |    27 |     -2876.12
 Bush Advantage Collection Racetrack Conference Table     |     7 |    33 |     -1934.40
(5 rows)
```

The product that lost us almost 9,000 dollars in three lines is a **3D printer**. The board will be pleased. Well, pleased to know. 😅

### Why did we group by the ID as well?

We only wanted to show the name. Couldn't we have written `GROUP BY p.name`? Let's check something in our catalogue first.

```sql
SELECT name, COUNT(*) AS products
FROM products
GROUP BY name
HAVING COUNT(*) > 1
ORDER BY products DESC, name
LIMIT 3;
```

```text
       name        | products
-------------------+----------
 Staples           |       10
 Staple envelope   |        9
 Easy-staple paper |        8
(3 rows)
```

Ten different products are simply called **Staples**! Had we grouped by name alone, all ten would've landed on the same pile, and we'd never have noticed.

<p align="center"><img src="../../assets/five-harry-olsons.png" width="310" alt="The SQL Hero cat stares in disbelief at five rows that all say Harry Olson."></p>

We've been here before. Five customers share the name Harry Olson. Names are for people to read. **Keys** are what tell our rows apart.

> [!TIP]
> Group by the **key** and add the name next to it. The key keeps the piles apart. The name is there because of the golden rule, which says that every column we show must appear in `GROUP BY` or be used inside an aggregate function.

## Three tables, one total

Who are our biggest customers of all time? The name lives in `customers` and the sales in `order_items`, so we'll have to travel through `orders`.

```sql
SELECT c.name,
       ROUND(SUM(i.sales), 2) AS total_sales,
       ROUND(SUM(i.profit), 2) AS total_profit
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS i ON o.order_id = i.order_id
GROUP BY c.customer_id, c.name
ORDER BY total_sales DESC
LIMIT 5;
```

```text
     name      | total_sales | total_profit
---------------+-------------+--------------
 Sean Miller   |    25043.05 |     -1980.74
 Tamara Chand  |    19052.22 |      8981.32
 Raymond Buch  |    15117.34 |      6976.10
 Tom Ashbrook  |    14595.62 |      4703.79
 Adrian Barton |    14473.57 |      5444.81
(5 rows)
```

Our biggest customer is **Sean Miller**, and we've **lost** almost 2,000 dollars on him. That videoconferencing unit again!

## Mind what you count

Management would also like to know how each segment is doing. How many orders has each of them placed, and how much have they spent? Let's take our three tables and count.

```sql
SELECT c.segment,
       COUNT(*) AS orders,
       ROUND(SUM(i.sales), 2) AS total_sales
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS i ON o.order_id = i.order_id
GROUP BY c.segment
ORDER BY c.segment;
```

```text
   segment   | orders | total_sales
-------------+--------+-------------
 Consumer    |   5273 |  1169577.92
 Corporate   |   3090 |   715806.13
 Home Office |   1823 |   440068.43
(3 rows)
```

Wait a minute! Add up that second column and you'll get **10,186** orders. We've only got 5,109! 😱

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

Our sales are fine. It's the count that's wrong. An order with seven lines has been joined to seven rows of `order_items`, so it appears **seven times** in the wide rows PostgreSQL is counting. `COUNT(*)` hasn't counted our orders. It has counted our order lines.

We met the cure when we learned to count. `COUNT(DISTINCT ...)` counts each order only once, however many times it's repeated.

```sql
SELECT c.segment,
       COUNT(DISTINCT o.order_id) AS orders,
       COUNT(*) AS lines,
       ROUND(SUM(i.sales), 2) AS total_sales
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS i ON o.order_id = i.order_id
GROUP BY c.segment
ORDER BY c.segment;
```

```text
   segment   | orders | lines | total_sales
-------------+--------+-------+-------------
 Consumer    |   2626 |  5273 |  1169577.92
 Corporate   |   1552 |  3090 |   715806.13
 Home Office |    931 |  1823 |   440068.43
(3 rows)
```

That's more like it. 2,626 + 1,552 + 931 makes exactly 5,109 orders.

> [!WARNING]
> Before counting anything in a query with joins, ask yourself the question we used to design our tables. **What does one row represent?** Once we've joined `order_items`, one row is one order line.

## Your turn!

Finance has its answer for the three categories. Now for the sub-categories.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that returns one row for each **sub-category**. Round both amounts to **two decimal places** and name your columns as follows.

| Column | Contents |
|---|---|
| `category` | The category the sub-category belongs to |
| `sub_category` | The sub-category |
| `lines` | The number of order lines sold |
| `total_sales` | The total sales of those lines |
| `total_profit` | The total profit of those lines |

Once you're happy with your results, save them as `reports.profit_by_sub_category` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.profit_by_sub_category
ORDER BY total_profit
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    category     | sub_category | lines | total_sales | total_profit
-----------------+--------------+-------+-------------+--------------
 Furniture       | Tables       |   326 |   208020.18 |    -17753.21
 Furniture       | Bookcases    |   232 |   115361.20 |     -3632.07
 Office Supplies | Supplies     |   192 |    46725.50 |     -1171.39
 Office Supplies | Fasteners    |   229 |     8532.24 |      2428.64
 Technology      | Machines     |   117 |   189925.03 |      3461.98
(5 rows)
```

Your report should contain **17 rows**, one for each sub-category.

There's our pattern! **Tables** have lost Superstore almost 18,000 dollars, and bookcases and supplies are in the red as well. No wonder Furniture earns so little.

If your table doesn't look right, remove it with `DROP TABLE reports.profit_by_sub_category;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Every query in this section has something in common. All of our results were made of rows that found a **match** in the other table.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

So where are the four customers who've never placed an order? They have no orders to be matched with, and they've been missing from every single one of our joins. In the next lesson, we'll finally track them down.
