# Which Harry Olson?

Do you remember the five Harry Olsons we discovered when discussing primary keys? Well, Harry's back! 😅

<p align="center"><img src="../../assets/five-harry-olsons.png" width="310" alt="The SQL Hero cat stares in disbelief at five rows that all say Harry Olson."></p>

We know that Superstore can have several customers with the same name. But each order in our database must belong to exactly **one customer**. Let's find out whether the workbook agrees with us.

## How many orders do we have?

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We counted **10,194 rows** in `staging.orders`. How many different order IDs do those rows represent? We can ask PostgreSQL to count each ID just once using [`DISTINCT`](https://www.postgresql.org/docs/17/sql-expressions.html#SYNTAX-AGGREGATES).

```sql
SELECT COUNT(DISTINCT order_id) FROM staging.orders;
```

```text
 count
-------
  5111
(1 row)
```

That's **5,111 order IDs**. Now we'd like to ask a slightly different question. For each of those orders, how many different customer IDs can we find?

## Looking for conflicting orders

Imagine putting all the rows for one order on a pile, then repeating the process for every other order. We'd end up with 5,111 piles of paper. Fortunately, PostgreSQL can do the sorting out for us!

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Execute the following query. We'll take it apart in a minute.

```sql
SELECT order_id, COUNT(DISTINCT customer_id) AS customers
FROM staging.orders
GROUP BY order_id
HAVING COUNT(DISTINCT customer_id) > 1
ORDER BY order_id;
```

```text
    order_id    | customers
----------------+-----------
 CA-2025-121465 |         4
 CA-2026-130494 |         4
(2 rows)
```

- [`GROUP BY order_id`](https://www.postgresql.org/docs/17/tutorial-agg.html) puts the rows belonging to the same order together.
- `COUNT(DISTINCT customer_id)` counts how many different customers we find in each group.
- `HAVING COUNT(DISTINCT customer_id) > 1` keeps only the groups with more than one customer ID.

Remember `WHERE`? We use it to filter individual rows. Here we need to count the customers in each group **before** we can decide which groups to keep. That's where `HAVING` comes in. We'll get plenty of practice with both clauses when we start analysing business data.

## Who placed the order?

Let's take a closer look at the first one.

```sql
SELECT row_id, customer_id, customer_name
FROM staging.orders
WHERE order_id = 'CA-2025-121465'
ORDER BY row_id;
```

```text
 row_id | customer_id | customer_name
--------+-------------+---------------
   5010 | HO-15234    | Harry Olson
   5011 | HO-15233    | Harry Olson
   5012 | HO-15232    | Harry Olson
   5013 | HO-15231    | Harry Olson
(4 rows)
```

Same order, same name, **four different customer IDs**. If we'd counted distinct customer names instead of IDs, how many customers would we have found? Just one! We'd have missed the problem altogether.

> [!WARNING]
> Choosing the first customer ID would give us a perfectly valid foreign key. It might also give us the wrong customer. The workbook alone doesn't tell us which Harry placed the order.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

Try retrieving the rows belonging to `CA-2026-130494`. Which customer IDs do you see?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

You should find the same four IDs on **Row IDs 7192 to 7195**. Let's put both orders aside until Superstore can confirm who placed them. We'll save the results of our query in a new table using [`CREATE TABLE AS`](https://www.postgresql.org/docs/17/sql-createtableas.html).

```sql
CREATE TABLE staging.orders_to_review AS
SELECT order_id
FROM staging.orders
GROUP BY order_id
HAVING COUNT(DISTINCT customer_id) > 1;
```

```text
SELECT 2
```

What does `SELECT 2` mean? PostgreSQL created our table and populated it with the **two rows** returned by the query.

## Check your work

```sql
SELECT * FROM staging.orders_to_review ORDER BY order_id;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id
----------------
 CA-2025-121465
 CA-2026-130494
(2 rows)
```

We've saved the IDs of the two orders that need reviewing. All eight original lines are still in `staging.orders`. This list is a snapshot of what we found today. If someone corrects the source data in the future, we'll need to review the list again.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We've already added thirteen customers to Superstore. How do we insert the remaining customers without running into a primary key violation every time we come across someone we already know?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>
