# Matching Products to Order Items

We've got a small problem. **Row ID 9** in the workbook tells us that Maria Etezadi bought an **Ibico Hi-Tech Manual Binding System**. Its product code is `OFF-BI-10004632`. Unfortunately, neither Maria nor the person who prepared the spreadsheet had any idea which number PostgreSQL was going to assign to that product!

How do we find the right `product_id` for every single line in the file?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## Our first JOIN

Connect to Superstore and let's try something with Maria's purchase.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

A [`JOIN`](https://www.postgresql.org/docs/17/tutorial-join.html) allows us to combine information from different tables. We'll explore joins in detail later in the course. For now, let's see what happens if we match each line in the worksheet with the products that have the same code.

```sql
SELECT s.row_id, p.product_code, p.name
FROM staging.orders AS s
JOIN products AS p ON s.product_code = p.product_code
WHERE s.row_id = 9
ORDER BY p.name;
```

```text
 row_id |  product_code   |                name
--------+-----------------+-------------------------------------
      9 | OFF-BI-10004632 | GBC Binding covers
      9 | OFF-BI-10004632 | Ibico Hi-Tech Manual Binding System
(2 rows)
```

Wait a minute! We've asked for **one line** and PostgreSQL has returned **two rows**! 😱

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Both products have the same code, so both satisfy the condition we've given PostgreSQL. Let's take a closer look at the query.

| Expression | Meaning |
|---|---|
| `staging.orders AS s` | Use `s` as a short name for the worksheet data in this query. |
| `products AS p` | Use `p` as a short name for our catalogue. |
| `ON s.product_code = p.product_code` | Match rows from the two tables when their product codes agree. |
| `WHERE s.row_id = 9` | Only show matches for Row ID 9. |

We call `s` and `p` [**aliases**](https://www.postgresql.org/docs/17/queries-table-expressions.html#QUERIES-TABLE-ALIASES). We could choose longer names if we wanted to. They're only used for the duration of this query.

## Your turn!

### Step 1 — Match the name as well

Remember the `UNIQUE` constraint on our `products` table? We decided that the product code and name together would identify a catalogue entry. Let's add the second condition to our `JOIN`.

```sql
SELECT s.row_id, p.product_code, p.name
FROM staging.orders AS s
JOIN products AS p ON s.product_code = p.product_code
                  AND s.product_name = p.name
WHERE s.row_id = 9;
```

```text
 row_id |  product_code   |                name
--------+-----------------+-------------------------------------
      9 | OFF-BI-10004632 | Ibico Hi-Tech Manual Binding System
(1 row)
```

That's more like it! Now we can retrieve `p.product_id` from the matching row, whatever number PostgreSQL assigned to it on your machine.

### Step 2 — Count the matches

We've got **10,194 lines** in the worksheet and **eight** of them belong to the two orders waiting for review. How many matches should we get?

```sql
SELECT COUNT(*)
FROM staging.orders AS s
JOIN products AS p ON s.product_code = p.product_code
                  AND s.product_name = p.name
WHERE s.order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
);
```

```text
 count
-------
 10186
(1 row)
```

> [!NOTE]
> A plain `JOIN` only returns rows that have a match. Our catalogue's unique constraint means each line can match **at most one** product when we use both columns. Since we've got exactly 10,186 matches, every eligible line found a product.

### Step 3 — Insert the order items

Start a transaction. The following statement is a little longer than the ones we've written so far, but we've already tried every part of it separately.

```sql
BEGIN;
```

```sql
INSERT INTO order_items
    (row_id, order_id, product_id, quantity, sales, discount, profit)
SELECT s.row_id, s.order_id, p.product_id,
       s.quantity, s.sales, s.discount, s.profit
FROM staging.orders AS s
JOIN products AS p ON s.product_code = p.product_code
                  AND s.product_name = p.name
WHERE s.order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
)
ON CONFLICT (row_id) DO NOTHING;
```

```text
INSERT 0 10179
```

Where did the other seven lines go? We added six of them when we created `order_items` and one more when Anthony returned his eight round tables. Those seven row IDs already existed, so PostgreSQL skipped them.

<p align="center"><img src="../../assets/phillinas-order.png" width="470" alt="Follow the line from customers to orders to order_items. Phillina has one order with three items, and the SQL Hero cat celebrates."></p>

## Check your work

Remember **Row IDs 391 and 392**? They had the same order ID, the same product and the same quantity. Did we manage to keep both lines?

```sql
SELECT row_id, order_id, quantity
FROM order_items
WHERE row_id IN (391, 392)
ORDER BY row_id;
```

```text
 row_id |    order_id    | quantity
--------+----------------+----------
    391 | US-2023-150119 |        2
    392 | US-2023-150119 |        2
(2 rows)
```

Good! We can still investigate them later without having lost any information. Let's check the total.

```sql
SELECT COUNT(*) FROM order_items;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 count
-------
 10186
(1 row)
```

If you've got **10,186 order items** and both lines are present, save your changes. Otherwise, execute `ROLLBACK;` and check the matching conditions.

```sql
COMMIT;
```

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

We've already recorded Anthony's return. The **Returns** worksheet contains another 295 records. What would happen if one of them belonged to an order we'd set aside for review?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Time to find out!
