# Many-to-Many Relationships

Let's take a look at the three orders we've added to our database. We've shortened the product names a little to make the table easier to read.

| Order ID | Customer | Products |
|---|---|---|
| US-2023-112326 | Phillina Ober | Binding combs, labels and shelving |
| US-2024-110891 | Phillina Ober | Chairs |
| US-2024-165512 | Vivek Sundaresam | Chairs and a binder |

A single order can contain **many products**. What about the other way around? Could the same product appear in **many orders**? Ask Phillina and Vivek! 🪑

<p align="center"><img src="../../assets/phillinas-order.png" width="470" alt="Follow the line from customers to orders to order_items. Phillina has one order with three items, and the SQL Hero cat celebrates."></p>

## Where should we put the foreign key?

If we added a single `product_id` column to `orders`, which of Phillina's first three products would we put there? And if we added a single `order_id` column to `products`, which order would we assign to the chair?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We've come across a **many-to-many relationship**. To represent it, we'll create a third table called `order_items`. Each row will connect **one order** to **one product** and tell us what happened on that particular line of the order.

```mermaid
erDiagram
    accTitle: Order items connect orders and products
    orders ||--o{ order_items : contains
    products ||--o{ order_items : appears_in
```

We've turned one many-to-many relationship into two [one-to-many relationships](https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-FK). We can create an order before adding its items, just as we've done here.

## Choosing our primary key

Could we use the combination of `order_id` and `product_id` as our primary key? That would mean the same product could only appear once per order. Let's check whether that's true in our [Superstore Excel workbook](../../downloads/superstore.xls).

| Row ID | Order ID | Product ID | Quantity |
|---|---|---|---:|
| 391 | US-2023-150119 | FUR-CH-10002965 | 2 |
| 392 | US-2023-150119 | FUR-CH-10002965 | 2 |

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Are these two identical purchases or did someone accidentally enter the same line twice? We can't tell from the workbook alone. For now, we'll keep both lines and use the worksheet's **Row ID** as our primary key. Each of the 10,194 rows has a different one.

## Your turn!

### Step 1 — Create the order_items table

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
CREATE TABLE order_items (
    row_id INTEGER PRIMARY KEY,
    order_id TEXT NOT NULL REFERENCES orders (order_id),
    product_id INTEGER NOT NULL REFERENCES products (product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    sales NUMERIC NOT NULL CHECK (sales >= 0),
    discount NUMERIC NOT NULL CHECK (discount BETWEEN 0 AND 1),
    profit NUMERIC NOT NULL
);
```

```text
CREATE TABLE
```

Notice the two `REFERENCES` clauses. We can't add an item unless **both** the order and the product exist. We've also added a few rules for the figures we'll be importing.

- `quantity` must be greater than zero.
- `sales` can't be negative.
- `discount` must be [between](https://www.postgresql.org/docs/17/functions-comparison.html) `0` and `1`, including both ends. A discount of `0.2` represents **20%**.

What about `profit`? Have a look at the **Profit** column on **Row ID 2**. Superstore actually lost money on that sale! A rule preventing negative profits would make our migration rather difficult. 😅

> [!NOTE]
> We're using [`NUMERIC`](https://www.postgresql.org/docs/17/datatype-numeric.html) without specifying a fixed number of decimal places. Excel might display `11.78` for a sale whose underlying value is `11.784`. We'll keep the extra precision for our calculations.

### Step 2 — Look up the product IDs

```sql
SELECT product_id, product_code, sub_category
FROM products
ORDER BY product_id;
```

```text
 product_id |  product_code   | sub_category
------------+-----------------+--------------
          1 | OFF-BI-10004094 | Binders
          2 | OFF-LA-10003223 | Labels
          3 | OFF-ST-10002743 | Storage
          4 | FUR-CH-10002880 | Chairs
          5 | OFF-BI-10001249 | Binders
(5 rows)
```

> [!WARNING]
> The numbers in the following examples come from the table above. If yours are different, match the **product codes** with the workbook and use the corresponding IDs from your database. A foreign key won't know if you've accidentally sold Phillina a chair instead of a packet of labels!

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

### Step 3 — Add Phillina's first three items

Let's start with **Row IDs 2, 3 and 4**. Compare the order IDs and product IDs as you read through the statement.

```sql
INSERT INTO order_items (row_id, order_id, product_id, quantity, sales, discount, profit)
VALUES
    (2, 'US-2023-112326', 1, 2, 3.54, 0.8, -5.487),
    (3, 'US-2023-112326', 2, 3, 11.784, 0.2, 4.2717),
    (4, 'US-2023-112326', 3, 3, 272.736, 0.2, -64.7748);
```

```text
INSERT 0 3
```

Let's find out what we recorded for this order.

```sql
SELECT row_id, product_id, quantity
FROM order_items
WHERE order_id = 'US-2023-112326'
ORDER BY row_id;
```

```text
 row_id | product_id | quantity
--------+------------+----------
      2 |          1 |        2
      3 |          2 |        3
      4 |          3 |        3
(3 rows)
```

Three rows, but how many individual units did Phillina buy? Two sets of binding combs, three packets of labels and three shelving units. That's **eight units** spread across **three order items**.

### Step 4 — Add the remaining items

Use **Row ID 3719** for Phillina's second order and **Row IDs 2575 and 2576** for Vivek's order. Try writing the statement yourself. Pay particular attention to the ID you use for the chairs.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

If you've already inserted the three rows, skip this statement.

```sql
INSERT INTO order_items (row_id, order_id, product_id, quantity, sales, discount, profit)
VALUES
    (3719, 'US-2024-110891', 4, 4, 344.372, 0.3, -93.4724),
    (2575, 'US-2024-165512', 4, 7, 602.651, 0.3, -163.5767),
    (2576, 'US-2024-165512', 5, 6, 7.656, 0.8, -13.0152);
```

```text
INSERT 0 3
```

## Check your work

Let's see which orders contain our burgundy chair. In our example the chair's ID is `4`. Use the ID from your catalogue.

```sql
SELECT order_id, quantity
FROM order_items
WHERE product_id = 4
ORDER BY order_id;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | quantity
----------------+----------
 US-2024-110891 |        4
 US-2024-165512 |        7
(2 rows)
```

One product, two orders and eleven chairs. We've stored the product details just once!

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

Remember the **Returns** worksheet? It only contains an order ID and a column called **Returned**. Do we need to copy both columns into our database?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Open the worksheet and see if you can find a single row where **Returned** says `No`.
