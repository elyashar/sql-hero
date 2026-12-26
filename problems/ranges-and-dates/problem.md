# Ranges and Dates

It's the first week of January, and the Logistics department has a few questions about the holidays.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Logistics Department\
> **Subject:** The Christmas rush
>
> Hi!
>
> Some customers have complained that the orders they placed in December took ages to leave our warehouse. Could you find out how long we took to ship the orders placed in **December 2026**?
>
> Thanks!

Our `orders` table has an `order_date` and a `ship_date`. That should be all we need!

## Filtering by date

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

The comparison operators we used with numbers also work with dates. An **earlier** date is smaller, and a **later** date is greater. Let's retrieve the orders placed on or after 30 December 2026.

```sql
SELECT order_id, order_date, ship_date
FROM orders
WHERE order_date >= '2026-12-30'
ORDER BY order_id;
```

```text
    order_id    | order_date | ship_date
----------------+------------+------------
 CA-2026-143500 | 2026-12-30 | 2027-01-03
 US-2026-115427 | 2026-12-30 | 2027-01-03
 US-2026-126221 | 2026-12-30 | 2027-01-05
 US-2026-143259 | 2026-12-30 | 2027-01-03
 US-2026-156720 | 2026-12-30 | 2027-01-03
(5 rows)
```

We write dates between single quotes, starting with the year, followed by the month and the day. Remember the [`DATE`](https://www.postgresql.org/docs/17/datatype-datetime.html) type? PostgreSQL knows that `order_date` contains dates, so it compares them as dates and not as text.

## The BETWEEN operator

How many orders were placed in December 2026? Using what we learned in the previous lesson, we could combine two conditions.

```sql
SELECT COUNT(*)
FROM orders
WHERE order_date >= '2026-12-01' AND order_date <= '2026-12-31';
```

```text
 count
-------
   236
(1 row)
```

That works, but we had to type `order_date` twice. When we're looking for values within a range, [`BETWEEN`](https://www.postgresql.org/docs/17/functions-comparison.html) says the same thing in fewer words.

```sql
SELECT COUNT(*)
FROM orders
WHERE order_date BETWEEN '2026-12-01' AND '2026-12-31';
```

```text
 count
-------
   236
(1 row)
```

Same **236 orders**. That's quite a rush!

> [!NOTE]
> `BETWEEN` includes both ends of the range. Orders placed on 1 December and on 31 December are part of our results.

`BETWEEN` isn't just for dates. How many order lines are worth between 1,000 and 2,000 dollars?

```sql
SELECT COUNT(*)
FROM order_items
WHERE sales BETWEEN 1000 AND 2000;
```

```text
 count
-------
   329
(1 row)
```

And if we ever need everything **outside** a range, there's `NOT BETWEEN`.

## Calculating with dates

We know when each order was placed and when it was shipped. But Logistics asked **how long** we took. Do we need to count the days ourselves?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Of course not! If we subtract one date from another, PostgreSQL gives us the number of days between them.

```sql
SELECT order_id, order_date, ship_date,
       ship_date - order_date AS days_to_ship
FROM orders
ORDER BY days_to_ship DESC, order_id
LIMIT 5;
```

```text
    order_id    | order_date | ship_date  | days_to_ship
----------------+------------+------------+--------------
 CA-2023-153623 | 2023-11-24 | 2023-12-05 |           11
 CA-2023-146626 | 2023-12-29 | 2024-01-05 |            7
 CA-2024-158792 | 2024-12-26 | 2025-01-02 |            7
 CA-2025-135480 | 2025-12-15 | 2025-12-22 |            7
 CA-2025-158792 | 2025-12-26 | 2026-01-02 |            7
(5 rows)
```

We've given our calculation a name using `AS`, and we've used that name in `ORDER BY` to put the slowest orders first.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Somebody waited **eleven days** back in 2023! Apart from that one, we've never taken more than a week.

We can use the same calculation in a `WHERE` clause. How many orders left the warehouse on the very same day they were placed?

```sql
SELECT COUNT(*)
FROM orders
WHERE ship_date - order_date = 0;
```

```text
 count
-------
   254
(1 row)
```

## Your turn!

Time to answer that email. Logistics would like a list of the orders placed in **December 2026** that took **seven days or more** to ship. They need the order ID, the order date and the ship date.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write the query and check your results. Then save them as `reports.slow_december` using `CREATE TABLE AS`.

> [!TIP]
> You'll need two conditions. One of them is a range, and the other one is a calculation.

## Check your work

```sql
SELECT COUNT(*) FROM reports.slow_december;
```

```text
 count
-------
    20
(1 row)
```

Let's take a look at the first few.

```sql
SELECT * FROM reports.slow_december
ORDER BY order_date, order_id
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | order_date | ship_date
----------------+------------+------------
 US-2026-138618 | 2026-12-01 | 2026-12-08
 US-2026-166926 | 2026-12-01 | 2026-12-08
 US-2026-104108 | 2026-12-02 | 2026-12-09
 US-2026-155075 | 2026-12-02 | 2026-12-09
 US-2026-149510 | 2026-12-03 | 2026-12-10
(5 rows)
```

**Twenty orders** out of 236 took a whole week. That's not too bad for the busiest month of the year, although those twenty customers might disagree! If your table doesn't look right, remove it with `DROP TABLE reports.slow_december;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Meanwhile, a customer has just phoned Customer Service to complain about a late delivery. He said his name was **Harry**, and he hung up before anyone could ask for his surname.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

How do we find a customer when we only know **part** of his name?
