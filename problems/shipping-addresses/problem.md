# Shipping Addresses

We've got managers, regions and states. Logistics is still waiting, though, because our orders don't know **where they were sent**.

```mermaid
erDiagram
    accTitle: Regions contain states, but nothing connects states to orders yet
    regions ||--o{ states : contains
    customers ||--o{ orders : places
```

Two roads that never meet. Today we're going to build the missing one.

## What does the worksheet know?

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

The worksheet describes the destination of every line using five columns.

```sql
SELECT DISTINCT order_id, city, state_province, postal_code, country, region
FROM staging.orders
WHERE order_id = 'US-2023-112326';
```

```text
    order_id    |    city    | state_province | postal_code |    country    | region
----------------+------------+----------------+-------------+---------------+---------
 US-2023-112326 | Naperville | Illinois       | 60540       | United States | Central
(1 row)
```

Do we need all five in `orders`? Let's ask the question we learned in the previous lesson. What does each value **depend on**?

| Column | Depends on | Where does it belong? |
|---|---|---|
| `city` | The order | `orders` |
| `state_province` | The order | `orders` |
| `postal_code` | The order | `orders` |
| `country` | The state | It's already in `states`. |
| `region` | The state | It's already in `states`. |

Three new columns, then. Once an order knows its state, the country and the region are only a `JOIN` away.

## Check before you copy

When we added the shipping mode, we made sure that all the lines of an order agreed before we copied anything. Let's be just as careful with the address.

```sql
SELECT order_id,
       COUNT(DISTINCT city) AS cities,
       COUNT(DISTINCT state_province) AS states,
       COUNT(DISTINCT postal_code) AS postal_codes
FROM staging.orders
GROUP BY order_id
HAVING COUNT(DISTINCT city) > 1
    OR COUNT(DISTINCT state_province) > 1
    OR COUNT(DISTINCT postal_code) > 1;
```

```text
    order_id    | cities | states | postal_codes
----------------+--------+--------+--------------
 CA-2023-131807 |      2 |      1 |            2
 CA-2026-131807 |      2 |      1 |            2
(2 rows)
```

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Well, well. Two orders were sent to **two different cities**. Let's have a look at one of them.

```sql
SELECT row_id, order_id, customer_name, city, state_province, postal_code
FROM staging.orders
WHERE order_id = 'CA-2023-131807'
ORDER BY row_id;
```

```text
 row_id |    order_id    | customer_name |   city   | state_province | postal_code
--------+----------------+---------------+----------+----------------+-------------
   1294 | CA-2023-131807 | Greg Guthrie  | Calgary  | Alberta        | T1Y
   1295 | CA-2023-131807 | Greg Guthrie  | Edmonton | Alberta        | T5A
   1296 | CA-2023-131807 | Greg Guthrie  | Edmonton | Alberta        | T5A
   1297 | CA-2023-131807 | Greg Guthrie  | Edmonton | Alberta        | T5A
   1298 | CA-2023-131807 | Greg Guthrie  | Calgary  | Alberta        | T1Y
   1299 | CA-2023-131807 | Greg Guthrie  | Edmonton | Alberta        | T5A
(6 rows)
```

Four lines went to Edmonton and two went to Calgary. The second order tells exactly the same story.

This is why we check! `UPDATE ... FROM` would've picked one of the two cities for us without saying a word.

We've learned our lesson from Harry, so we phone Logistics straight away. Ten minutes later, they call back.

> Both orders were delivered to Greg's office in **Edmonton**. Calgary is his old address. Somebody must have copied it from a previous order.

No mystery this time. We cleaned the postal codes in `staging` before we migrated them, and we'll do the same with Greg's lines.

```sql
UPDATE staging.orders
SET city = 'Edmonton',
    postal_code = 'T5A'
WHERE order_id IN ('CA-2023-131807', 'CA-2026-131807')
  AND city = 'Calgary';
```

```text
UPDATE 4
```

Four lines corrected, two in each order. Did you notice the comma? `SET` can change **several columns** in the same statement.

Now press the up arrow until you find our check, and run it again.

```sql
SELECT order_id,
       COUNT(DISTINCT city) AS cities,
       COUNT(DISTINCT state_province) AS states,
       COUNT(DISTINCT postal_code) AS postal_codes
FROM staging.orders
GROUP BY order_id
HAVING COUNT(DISTINCT city) > 1
    OR COUNT(DISTINCT state_province) > 1
    OR COUNT(DISTINCT postal_code) > 1;
```

```text
 order_id | cities | states | postal_codes
----------+--------+--------+--------------
(0 rows)
```

Every order has exactly one address. Now we can copy.

## Three columns in one statement

Commas work in `ALTER TABLE` as well. We can add all three columns at once.

```sql
ALTER TABLE orders
ADD COLUMN city TEXT,
ADD COLUMN state_province TEXT REFERENCES states (state_province),
ADD COLUMN postal_code TEXT;
```

```text
ALTER TABLE
```

Have another look at the second line. The `state_province` column is born with a **foreign key**. From now on, an order can only be sent to a state that exists in our `states` table.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Wait a minute. The new columns are full of `NULL`s, and `NULL` isn't one of our 59 states. Why didn't PostgreSQL complain?

Because a foreign key only checks the values that **exist**. A `NULL` means "we don't know yet", and there's nothing to look up. That's the difference with `NOT NULL`, which we still can't add until every order has its address.

```mermaid
erDiagram
    accTitle: Regions contain states, states receive orders and customers place orders
    regions ||--o{ states : contains
    states ||--o{ orders : receives
    customers ||--o{ orders : places
```

The roads have met. All that's missing is the data.

## Your turn!

We've made the first of our three moves. Do you remember the other two?

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 1 — Fill the three columns

Copy the city, the state and the postal code of every order from `staging.orders` using a single `UPDATE ... FROM` statement.

PostgreSQL should answer with `UPDATE 5111`.

> [!TIP]
> It's the statement we used for the shipping mode, with three columns in `SET` instead of one. Separate them using commas.

### Step 2 — Make the three columns mandatory

Every order has an address now. Add a `NOT NULL` constraint to `city`, `state_province` and `postal_code`.

You can write three statements, or a single `ALTER TABLE` with three actions separated by commas.

### Step 3 — Try to break it

Let's send Phillina's order somewhere that isn't on the map.

```sql
UPDATE orders
SET state_province = 'Atlantis'
WHERE order_id = 'US-2023-112326';
```

```text
ERROR:  insert or update on table "orders" violates foreign key constraint "orders_state_province_fkey"
DETAIL:  Key (state_province)=(Atlantis) is not present in table "states".
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

Our foreign key says no. What about an order without a city?

```sql
UPDATE orders
SET city = NULL
WHERE order_id = 'US-2023-112326';
```

```text
ERROR:  null value in column "city" of relation "orders" violates not-null constraint
DETAIL:  Failing row contains (US-2023-112326, PO-19195, 2023-01-04, 2023-01-08, Standard Class, null, Illinois, 60540).
```

If PostgreSQL accepted this change, set the city back to `Naperville` and return to Step 2.

### Step 4 — Travel from an order to its manager

Here comes the answer Logistics has been waiting for. Every order points at a state, every state points at a region, and every region knows its manager.

```sql
SELECT o.order_id, o.city, o.state_province, s.region, r.manager
FROM orders AS o
JOIN states AS s ON o.state_province = s.state_province
JOIN regions AS r ON s.region = r.region
ORDER BY o.order_date, o.order_id
LIMIT 5;
```

```text
    order_id    |     city     | state_province | region  |      manager
----------------+--------------+----------------+---------+-------------------
 US-2023-103800 | Houston      | Texas          | Central | Roxanne Rodriguez
 US-2023-112326 | Naperville   | Illinois       | Central | Roxanne Rodriguez
 US-2023-141817 | Philadelphia | Pennsylvania   | East    | Chuck Magee
 US-2023-106054 | Athens       | Georgia        | South   | Fred Suzuki
 US-2023-130813 | Los Angeles  | California     | West    | Sadie Pawthorne
(5 rows)
```

Three tables and two joins. The region and the manager aren't stored in `orders`, and they don't need to be.

Now write a query that returns **one row for each region**, with its manager and the number of orders that were sent there. Here's what you should get.

```text
 region  |      manager      | orders
---------+-------------------+--------
 West    | Sadie Pawthorne   |   1635
 East    | Chuck Magee       |   1475
 Central | Roxanne Rodriguez |   1179
 South   | Fred Suzuki       |    822
(4 rows)
```

## Check your work

```sql
SELECT * FROM orders
WHERE order_id IN ('US-2023-112326', 'CA-2023-131807')
ORDER BY order_id;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
    order_id    | customer_id | order_date | ship_date  |   ship_mode    |    city    | state_province | postal_code
----------------+-------------+------------+------------+----------------+------------+----------------+-------------
 CA-2023-131807 | GG-14650    | 2023-10-05 | 2023-10-10 | Standard Class | Edmonton   | Alberta        | T5A
 US-2023-112326 | PO-19195    | 2023-01-04 | 2023-01-08 | Standard Class | Naperville | Illinois       | 60540
(2 rows)
```

Greg's order is on its way to Edmonton and Phillina's is on its way to Naperville. Finally, ask PostgreSQL to describe the table and look at its last three columns.

```text
\d orders
```

```text
                 Table "public.orders"
     Column     | Type | Collation | Nullable | Default
----------------+------+-----------+----------+---------
 order_id       | text |           | not null |
 customer_id    | text |           | not null |
 order_date     | date |           | not null |
 ship_date      | date |           |          |
 ship_mode      | text |           | not null |
 city           | text |           | not null |
 state_province | text |           | not null |
 postal_code    | text |           | not null |
Indexes:
    "orders_pkey" PRIMARY KEY, btree (order_id)
Check constraints:
    "orders_check" CHECK (ship_date >= order_date)
    "orders_ship_mode_check" CHECK (ship_mode = ANY (ARRAY['Standard Class'::text, 'Second Class'::text, 'First Class'::text, 'Same Day'::text]))
Foreign-key constraints:
    "orders_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    "orders_state_province_fkey" FOREIGN KEY (state_province) REFERENCES states(state_province)
Referenced by:
    TABLE "order_items" CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(order_id)
    TABLE "returns" CONSTRAINT "returns_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(order_id)
```

Our `orders` table has **doubled in size** since the beginning of this section. It started with four columns, and now it has eight.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 Shipping modes, addresses, regions and managers. Everything the worksheet knew about shipping has found its place!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

Logistics has asked us to send the orders per region **every Monday**. We could save our query as a table in `reports`, as we've done so many times.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

But a table in `reports` is a photograph. It shows the data as it was on the day we took it, and Superstore receives new orders every day. Wouldn't it be nice if a report could keep itself up to date? In the next lesson, we'll meet **views**.
