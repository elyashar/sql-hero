# Joining Two Tables

The board meeting is over, and our slides did their job. Well, almost. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Management\
> **Subject:** Who is EP-13915?
>
> Hi!
>
> The board loved the numbers. The trouble started with the loyal customers slide. Fifteen customer IDs, and nobody in the room could tell who any of them were!
>
> From now on, could we have **names** next to our orders?
>
> One more thing. We'd like to send a thank-you card to every **Home Office** customer who placed an order in **December 2026**. Could you prepare the list?
>
> Thanks!

We saw this one coming. Our orders know **who** placed them, but only by their customer ID. The names live in another table.

## One customer at a time

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

Let's start with the customer everybody's been asking about.

```sql
SELECT customer_id, name, segment
FROM customers
WHERE customer_id = 'EP-13915';
```

```text
 customer_id |    name    | segment
-------------+------------+----------
 EP-13915    | Emily Phan | Consumer
(1 row)
```

Nice to meet you, **Emily Phan**! Our most loyal customer finally has a name.

That worked, but we had to copy an ID from one report and paste it into another query. The board's slide had fifteen customers on it, so that's fifteen queries. And if Management wants a name next to each of our 5,109 orders?

<p align="center"><img src="../../assets/endless-inserts-cat.png" width="350" alt="The SQL Hero cat has grown a long white beard while typing one INSERT statement after another."></p>

We're not doing that!

## The JOIN clause

We've met the solution before. While migrating our order items, we used a `JOIN` to match each line in the worksheet with a product in our catalogue, and we promised we'd explore joins in detail. The time has come!

A [`JOIN`](https://www.postgresql.org/docs/17/tutorial-join.html) combines the rows of two tables. Let's ask for our first five orders, each with the name of the customer who placed it.

```sql
SELECT orders.order_id, orders.order_date, customers.name
FROM orders
JOIN customers ON orders.customer_id = customers.customer_id
ORDER BY orders.order_date, orders.order_id
LIMIT 5;
```

```text
    order_id    | order_date |       name
----------------+------------+------------------
 US-2023-103800 | 2023-01-03 | Darren Powers
 US-2023-112326 | 2023-01-04 | Phillina Ober
 US-2023-141817 | 2023-01-05 | Mick Brown
 US-2023-106054 | 2023-01-06 | Jack O'Briant
 US-2023-130813 | 2023-01-06 | Lycoris Saunders
(5 rows)
```

Look who's here! Darren, Phillina, Mick, Jack and Lycoris, the very first customers we added to our database by hand. Let's break down our query.

| Clause | Meaning |
|---|---|
| `FROM orders` | Start with our orders. |
| `JOIN customers` | Bring in a second table. |
| `ON orders.customer_id = customers.customer_id` | Match each order with the customer who has the same customer ID. |

There are two tables in our query now, so we've written the name of the table in front of each column, separated by a dot. `orders.order_date` means "the `order_date` column of the `orders` table".

<p align="center"><img src="../../assets/one-phillina.png" width="300" alt="Three orders point to one customer record for Phillina, PO-19195. The relieved SQL Hero cat hugs the card."></p>

Remember this picture? Every order points to its customer through a **foreign key**. A join simply follows that pointer. For each order, PostgreSQL looks up the customer with the same ID and places both rows **side by side**, as if they were one wide row.

We can see that wide row by asking for every column. Here's Phillina's very first order.

```sql
SELECT *
FROM orders
JOIN customers ON orders.customer_id = customers.customer_id
WHERE orders.order_id = 'US-2023-112326';
```

```text
    order_id    | customer_id | order_date | ship_date  | customer_id |     name      |   segment
----------------+-------------+------------+------------+-------------+---------------+-------------
 US-2023-112326 | PO-19195    | 2023-01-04 | 2023-01-08 | PO-19195    | Phillina Ober | Home Office
(1 row)
```

The first four columns come from `orders` and the last three from `customers`.

## Whose column is it?

Did you notice that `customer_id` appears **twice** in that wide row? One comes from `orders` and the other from `customers`. What happens if we ask for it without saying which one we mean?

```sql
SELECT order_id, customer_id, name
FROM orders
JOIN customers ON orders.customer_id = customers.customer_id
LIMIT 5;
```

```text
ERROR:  column reference "customer_id" is ambiguous
LINE 1: SELECT order_id, customer_id, name
                         ^
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

PostgreSQL didn't complain about `order_id` or `name`. Each of them exists in only one of our two tables, so there's nothing to choose. But `customer_id` exists in **both**, and PostgreSQL refuses to guess.

> [!TIP]
> Write the table in front of **every** column in a query that joins tables, even when PostgreSQL doesn't insist. Anyone reading the query will know where each column comes from, and it will keep working if somebody adds a column with the same name to the other table.

## Short names for our tables

Typing `orders.` and `customers.` again and again gets old quickly. During the migration, we gave our tables a short name using `AS`. Let's do the same here.

```sql
SELECT o.order_id, o.order_date, c.customer_id, c.name
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
ORDER BY o.order_date, o.order_id
LIMIT 5;
```

```text
    order_id    | order_date | customer_id |       name
----------------+------------+-------------+------------------
 US-2023-103800 | 2023-01-03 | DP-13000    | Darren Powers
 US-2023-112326 | 2023-01-04 | PO-19195    | Phillina Ober
 US-2023-141817 | 2023-01-05 | MB-18085    | Mick Brown
 US-2023-106054 | 2023-01-06 | JO-15145    | Jack O'Briant
 US-2023-130813 | 2023-01-06 | LS-17230    | Lycoris Saunders
(5 rows)
```

`o` and `c` are **aliases**. They only exist for the duration of this query, and they make it much easier on the eyes.

## Filtering joined rows

Once our tables are joined, we can use the columns of **either** table in `WHERE` and in `ORDER BY`.

Remember order `US-2023-145317`? Seven lines, more than 23,000 dollars in sales, and it still lost money. Who placed it?

```sql
SELECT o.order_id, o.order_date, c.name, c.segment
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
WHERE o.order_id = 'US-2023-145317';
```

```text
    order_id    | order_date |    name     |   segment
----------------+------------+-------------+-------------
 US-2023-145317 | 2023-03-18 | Sean Miller | Home Office
(1 row)
```

That condition used a column from `orders`. Filtering by a column from `customers` is just as easy. Which orders did Emily Phan place in 2026?

```sql
SELECT o.order_id, o.order_date, c.name
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
WHERE c.name = 'Emily Phan'
  AND o.order_date BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY o.order_date;
```

```text
    order_id    | order_date |    name
----------------+------------+------------
 US-2026-111815 | 2026-03-03 | Emily Phan
 US-2026-122637 | 2026-09-03 | Emily Phan
 US-2026-149888 | 2026-11-07 | Emily Phan
 US-2026-157483 | 2026-11-11 | Emily Phan
 US-2026-125808 | 2026-11-12 | Emily Phan
 US-2026-131303 | 2026-11-28 | Emily Phan
 US-2026-122770 | 2026-12-13 | Emily Phan
 US-2026-102099 | 2026-12-18 | Emily Phan
(8 rows)
```

Eight orders, exactly as the board's slide said. This time, we didn't need to know her customer ID.

## Does every order find its customer?

We've got 5,109 orders. How many rows does our join return when we don't filter anything?

```sql
SELECT COUNT(*) AS orders
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id;
```

```text
 orders
--------
   5109
(1 row)
```

Every single one, and that's no coincidence.

<p align="center"><img src="../../assets/primary-key-cat.png" width="230" alt="The SQL Hero cat raises a giant golden key like a sword."></p>

- `customer_id` is `NOT NULL` in `orders`, and its foreign key guarantees that the customer **exists**. Every order finds a match.
- `customer_id` is the primary key of `customers`, so there can't be two customers with the same ID. Every order finds **only one** match.

The constraints we defined while building our database are paying off. One order, one customer, one row.

## Your turn!

Time to prepare the list for those thank-you cards.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that returns the orders placed in **December 2026** by customers of the **Home Office** segment. Your results should have the following columns.

| Column | Contents |
|---|---|
| `order_id` | The order |
| `order_date` | The date it was placed |
| `customer_id` | The customer who placed it |
| `name` | The customer's name |

Once you're happy with your results, save them as `reports.home_office_december` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

Did PostgreSQL tell you that a column is ambiguous? One of those four columns lives in both tables. Tell PostgreSQL which one you mean.

## Check your work

```sql
SELECT * FROM reports.home_office_december
ORDER BY order_date, order_id
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | order_date | customer_id |       name
----------------+------------+-------------+-------------------
 US-2026-103968 | 2026-12-01 | ML-17755    | Max Ludwig
 US-2026-143245 | 2026-12-01 | AD-10180    | Alan Dominguez
 US-2026-144862 | 2026-12-01 | EH-14005    | Erica Hernandez
 US-2026-145660 | 2026-12-01 | MG-17650    | Matthew Grinstein
 CA-2026-105471 | 2026-12-02 | NC-19470    | Neil Cohen
(5 rows)
```

Your report should contain **35 rows**. You can count them using `SELECT COUNT(*) FROM reports.home_office_december;`.

Erica Hernandez shows up again further down the list, and she's not the only one. Our report has one row per **order**, and some customers ordered more than once in December. They'll still get just one card. 😅

If your table doesn't look right, remove it with `DROP TABLE reports.home_office_december;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Our orders finally have names. But the board asked a second question, remember? "What on earth did we sell?"

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Product names live in `products`, and our orders don't point to products at all. The `order_items` table sits between them. In the next lesson, we'll learn how to join **more than two tables** in a single query.
