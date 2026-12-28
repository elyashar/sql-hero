# Views

Logistics loved the orders per region. In fact, they loved them so much that they want them again. And again. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Logistics Department\
> **Subject:** Every Monday, please
>
> Hi!
>
> Could we have the number of orders per region **every Monday morning**? Superstore receives new orders every day, so last week's figures are no use to us.
>
> Thanks!

We know how to save a report. We've filled our `reports` schema with them. So what's the problem?

## A report is a photograph

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's make sure we've got a schema for our reports. `IF NOT EXISTS` lets us run this statement even if the schema is already there.

```sql
CREATE SCHEMA IF NOT EXISTS reports;
```

Now we'll save the orders per region the way we've always done it.

```sql
CREATE TABLE reports.regions_photo AS
SELECT s.region, r.manager, COUNT(*) AS orders
FROM orders AS o
JOIN states AS s ON o.state_province = s.state_province
JOIN regions AS r ON s.region = r.region
GROUP BY s.region, r.manager;
```

```text
SELECT 4
```

```sql
SELECT * FROM reports.regions_photo
ORDER BY region;
```

```text
 region  |      manager      | orders
---------+-------------------+--------
 Central | Roxanne Rodriguez |   1179
 East    | Chuck Magee       |   1475
 South   | Fred Suzuki       |    822
 West    | Sadie Pawthorne   |   1635
(4 rows)
```

Why have we called it a **photo**? Because `CREATE TABLE AS` runs our query once, copies the rows it gets and never looks at the original tables again. Our report shows Superstore as it was at the moment we pressed the button.

Remember the list of 104 inactive customers we prepared for Sales? Since then, we've discovered that three of them never existed and that a fourth one placed an order in March 2026. The table we saved doesn't know any of that.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## A report that stays up to date

What if we saved the **query** instead of its results? That's exactly what a [**view**](https://www.postgresql.org/docs/17/sql-createview.html) is.

```sql
CREATE VIEW reports.orders_by_region AS
SELECT s.region, r.manager, COUNT(*) AS orders
FROM orders AS o
JOIN states AS s ON o.state_province = s.state_province
JOIN regions AS r ON s.region = r.region
GROUP BY s.region, r.manager;
```

```text
CREATE VIEW
```

We've only changed one word. `TABLE` has become `VIEW`.

| Element | Description |
|---|---|
| `CREATE VIEW` | Create a new view. |
| `reports.orders_by_region` | Its schema and its name. |
| `AS` | Here comes the query we want to save. |
| `SELECT ...` | Any query we like. Its columns become the columns of the view. |

Did you notice PostgreSQL's answer? `CREATE TABLE AS` told us it had copied four rows. `CREATE VIEW` didn't count anything, because it hasn't copied anything.

We query a view exactly as if it were a table.

```sql
SELECT * FROM reports.orders_by_region
ORDER BY region;
```

```text
 region  |      manager      | orders
---------+-------------------+--------
 Central | Roxanne Rodriguez |   1179
 East    | Chuck Magee       |   1475
 South   | Fred Suzuki       |    822
 West    | Sadie Pawthorne   |   1635
(4 rows)
```

Same figures. So far, we can't tell them apart.

## Spot the difference

Let's pretend it's January 2027 and Phillina has just placed a new order. We'll do it inside a transaction, so that we can make the order disappear afterwards.

```sql
BEGIN;
```

```sql
INSERT INTO orders (order_id, customer_id, order_date, ship_date,
                    ship_mode, city, state_province, postal_code)
VALUES ('US-2027-100001', 'PO-19195', '2027-01-04', '2027-01-06',
        'First Class', 'Naperville', 'Illinois', '60540');
```

```text
INSERT 0 1
```

Our orders have eight columns now, and the four new ones are just as mandatory as the old ones.

Illinois is in the Central region. Let's look at the photo first.

```sql
SELECT * FROM reports.regions_photo
WHERE region = 'Central';
```

```text
 region  |      manager      | orders
---------+-------------------+--------
 Central | Roxanne Rodriguez |   1179
(1 row)
```

Still 1,179. Now the view.

```sql
SELECT * FROM reports.orders_by_region
WHERE region = 'Central';
```

```text
 region  |      manager      | orders
---------+-------------------+--------
 Central | Roxanne Rodriguez |   1180
(1 row)
```

**1,180!** 🎉 Nobody told the view about Phillina's order. It didn't need telling. Every time we select from a view, PostgreSQL runs the query we saved, using the data as it is **right now**.

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

Now let's make the practice order disappear.

```sql
ROLLBACK;
```

```sql
SELECT * FROM reports.orders_by_region
WHERE region = 'Central';
```

```text
 region  |      manager      | orders
---------+-------------------+--------
 Central | Roxanne Rodriguez |   1179
(1 row)
```

Back to 1,179. The view follows the data wherever it goes.

| | `CREATE TABLE AS` | `CREATE VIEW` |
|---|---|---|
| What does it store? | The **rows** our query returned | The **query** itself |
| When does the query run? | Once, when we create the table | Every time we select from the view |
| Is it up to date? | Only on the day we created it | Always |

## Comparing two results

Counting rows told us that the photo and the view had drifted apart. PostgreSQL can show us the rows that differ, too.

[`EXCEPT`](https://www.postgresql.org/docs/17/queries-union.html) sits between two queries. It returns the rows of the **first** query that don't appear in the results of the **second**.

```sql
SELECT * FROM reports.regions_photo
EXCEPT
SELECT * FROM reports.orders_by_region;
```

```text
 region | manager | orders
--------+---------+--------
(0 rows)
```

No rows! Everything in the photo is also in the view, which is what we'd expect now that Phillina's practice order is gone.

> [!TIP]
> `EXCEPT` compares whole rows, so both queries must return the same number of columns, in the same order. An empty result is the good news. It means the first query has nothing that the second one lacks.

We don't need the photo any more.

```sql
DROP TABLE reports.regions_photo;
```

```text
DROP TABLE
```

## Finding your views

`\dt` lists tables. Its cousin `\dv` lists **views**.

```text
\dv reports.*
```

```text
              List of relations
 Schema  |       Name       | Type |  Owner
---------+------------------+------+---------
 reports | orders_by_region | view | analyst
(1 row)
```

Have you forgotten what a view does? Add a plus sign to `\d` and PostgreSQL shows the query it saved.

```text
\d+ reports.orders_by_region
```

```text
                      View "reports.orders_by_region"
 Column  |  Type  | Collation | Nullable | Default | Storage  | Description
---------+--------+-----------+----------+---------+----------+-------------
 region  | text   |           |          |         | extended |
 manager | text   |           |          |         | extended |
 orders  | bigint |           |          |         | plain    |
View definition:
 SELECT s.region,
    r.manager,
    count(*) AS orders
   FROM orders o
     JOIN states s ON o.state_province = s.state_province
     JOIN regions r ON s.region = r.region
  GROUP BY s.region, r.manager;
```

PostgreSQL has tidied up our query a little, but it's the one we wrote.

> [!NOTE]
> A view is removed using `DROP VIEW` followed by its name. Dropping a view never deletes any data, because a view doesn't hold any. The rows stay safely in their tables.

## Your turn!

Logistics will get its orders every Monday. Management would like something similar, with money in it.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Create a **view** called `reports.sales_by_region` that returns one row for each region, with the following columns.

| Column | Contents |
|---|---|
| `region` | The region |
| `manager` | The regional manager |
| `orders` | The number of orders sent to the region |
| `total_sales` | The total sales, rounded to two decimal places |
| `total_profit` | The total profit, rounded to two decimal places |

Write the query first and look at its results. When you're happy with them, put `CREATE VIEW reports.sales_by_region AS` in front of it.

> [!TIP]
> The sales and the profit live in `order_items`, and an order has several lines. Do you remember how we counted each order only once?

## Check your work

```sql
SELECT * FROM reports.sales_by_region
ORDER BY total_sales DESC;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 region  |      manager      | orders | total_sales | total_profit
---------+-------------------+--------+-------------+--------------
 West    | Sadie Pawthorne   |   1635 |   739813.61 |    110798.82
 East    | Chuck Magee       |   1475 |   691828.17 |     94883.26
 Central | Roxanne Rodriguez |   1179 |   503170.67 |     39865.31
 South   | Fred Suzuki       |    822 |   391721.91 |     46749.43
(4 rows)
```

Do your orders match the ones in `reports.orders_by_region`? If the West region shows 3,253 orders instead of 1,635, you've counted order lines.

Did something go wrong? Remove your view using `DROP VIEW reports.sales_by_region;` and create it again.

Now list your views one more time using `\dv reports.*`. You should see two of them.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 Your reports no longer need you. They'll still be right next Monday, and the Monday after that!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

A view runs its query every single time somebody asks. That's fine today, with five thousand orders. What will happen when Superstore has five million?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Finding one order among millions sounds like a lot of work. In the next lesson, we'll see how PostgreSQL looks for rows, and how an **index** helps it find them without reading the whole table.
