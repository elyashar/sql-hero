# Joining Several Tables

Finance has been reading our reports again. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Finance Department\
> **Subject:** What on earth did we sell?
>
> Hi!
>
> Order `US-2023-145317` keeps us awake at night. More than 23,000 dollars in sales, and we still lost money on it. What was in that order?
>
> While you're at it, we'd like to see **every order line that lost more than 1,000 dollars**. We need the date, the name of the customer and the name of the product. IDs won't do this time!
>
> Thanks!

We already know **who** placed that order. It was Sean Miller. **What** he bought is another matter, because `order_items` only stores a `product_id`.

## From order items to products

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

The recipe is the same as in the previous lesson. Only the tables and the key are different.

```sql
SELECT i.row_id, p.name, i.quantity, i.sales, i.profit
FROM order_items AS i
JOIN products AS p ON i.product_id = p.product_id
WHERE i.order_id = 'US-2023-145317'
ORDER BY i.row_id;
```

```text
 row_id |                         name                          | quantity |  sales   |   profit
--------+-------------------------------------------------------+----------+----------+------------
    219 | Dana Fluorescent Magnifying Lamp, White, 36"          |        3 |  122.352 |     15.294
    220 | Executive Impressions 13" Clairmont Wall Clock        |        2 |   30.768 |     8.0766
    222 | Avery Fluorescent Highlighter Four-Color Set          |        3 |    8.016 |      1.002
    223 | Staples                                               |        3 |   18.936 |     5.9175
    224 | Xerox 195                                             |        4 |   21.376 |     7.4816
    227 | Cisco TelePresence System EX90 Videoconferencing Unit |        6 | 22638.48 | -1811.0784
    228 | Hewlett-Packard Deskjet 6540 Color Inkjet Printer     |        4 |    821.3 |    -16.426
(7 rows)
```

A lamp, a wall clock, some highlighters, staples, paper, a printer... and a **videoconferencing unit** sold at half price. 😱 That's 22,638 dollars in sales and a loss of 1,811 dollars on a single line.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Mystery solved! And we didn't need to look up a single product ID.

## Following the keys

Four of our tables describe a sale, and each of them points to the next one.

<p align="center"><img src="../../assets/phillinas-order.png" width="470" alt="Follow the line from customers to orders to order_items. Phillina has one order with three items, and the SQL Hero cat celebrates."></p>

We drew this picture when we designed our database. Let's add the catalogue to it.

```mermaid
erDiagram
    accTitle: Customers place orders, orders contain order items and products appear in order items
    customers ||--o{ orders : places
    orders ||--o{ order_items : contains
    products ||--o{ order_items : appears_in
```

Every line in the diagram is a **foreign key**, and every foreign key is a road we can travel with a `JOIN`.

| From | To | Matching column |
|---|---|---|
| `orders` | `customers` | `customer_id` |
| `order_items` | `orders` | `order_id` |
| `order_items` | `products` | `product_id` |

There's no direct road from `customers` to `products`. To find out what a customer bought, we have to travel through `orders` and `order_items`.

## Adding a third table

A query isn't limited to one `JOIN`. Each `JOIN` adds **one more table** to everything we've joined so far.

Let's find the five largest lines we've ever sold. We'd like to know when they were sold and which product it was. The amount lives in `order_items`, the date in `orders` and the name in `products`.

```sql
SELECT o.order_date, p.name, i.sales
FROM order_items AS i
JOIN orders AS o ON i.order_id = o.order_id
JOIN products AS p ON i.product_id = p.product_id
ORDER BY i.sales DESC
LIMIT 5;
```

```text
 order_date |                         name                          |   sales
------------+-------------------------------------------------------+-----------
 2023-03-18 | Cisco TelePresence System EX90 Videoconferencing Unit |  22638.48
 2025-10-02 | Canon imageCLASS 2200 Advanced Copier                 |  17499.95
 2026-03-23 | Canon imageCLASS 2200 Advanced Copier                 |  13999.96
 2026-10-22 | Canon imageCLASS 2200 Advanced Copier                 | 11199.968
 2026-11-17 | Canon imageCLASS 2200 Advanced Copier                 |  10499.97
(5 rows)
```

The videoconferencing unit again, followed by four sales of the very same copier. Let's see how PostgreSQL got there.

| Clause | Meaning |
|---|---|
| `FROM order_items AS i` | Start with our order lines. |
| `JOIN orders AS o ON i.order_id = o.order_id` | Place each line next to the order it belongs to. |
| `JOIN products AS p ON i.product_id = p.product_id` | Then place the product that was sold next to them. |

Each line belongs to exactly **one** order and contains exactly **one** product. That's why our results still have one row per order line.

## All four tables

Now for the long journey. What did Emily Phan buy in December 2026? Her name is in `customers` and the product names are in `products`, at opposite ends of our diagram.

```sql
SELECT o.order_date, c.name, p.name, i.quantity
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS i ON o.order_id = i.order_id
JOIN products AS p ON i.product_id = p.product_id
WHERE c.name = 'Emily Phan'
  AND o.order_date BETWEEN '2026-12-01' AND '2026-12-31'
ORDER BY o.order_date, p.name;
```

```text
 order_date |    name    |                          name                          | quantity
------------+------------+--------------------------------------------------------+----------
 2026-12-13 | Emily Phan | Avery 49                                               |        3
 2026-12-13 | Emily Phan | Eldon Executive Woodline II Desk Accessories, Mahogany |        8
 2026-12-13 | Emily Phan | Xerox 1975                                             |        2
 2026-12-13 | Emily Phan | Xerox 1996                                             |        6
 2026-12-18 | Emily Phan | Newell 327                                             |        3
 2026-12-18 | Emily Phan | Xerox 1996                                             |        2
 2026-12-18 | Emily Phan | Xerox 213                                              |        5
(7 rows)
```

Four tables, three joins, one answer. Read the query from top to bottom and you'll see that every `ON` connects the **new** table to one we already have.

> [!NOTE]
> This time we started from `customers`, and earlier we started from `order_items`. With a plain `JOIN`, the order in which we add our tables doesn't change the results. Start wherever the question starts.

## Two columns called name

Take another look at the header of our last results. There are **two** columns called `name`! 🤔

PostgreSQL doesn't mind showing them, but we'd have a hard time telling them apart in a longer report. We've already got the tool for this. Let's give each of them its own name using `AS`.

```sql
SELECT o.order_date,
       c.name AS customer,
       p.name AS product,
       i.quantity
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS i ON o.order_id = i.order_id
JOIN products AS p ON i.product_id = p.product_id
WHERE c.name = 'Emily Phan'
  AND o.order_date BETWEEN '2026-12-01' AND '2026-12-31'
ORDER BY o.order_date, p.name;
```

```text
 order_date |  customer  |                        product                         | quantity
------------+------------+--------------------------------------------------------+----------
 2026-12-13 | Emily Phan | Avery 49                                               |        3
 2026-12-13 | Emily Phan | Eldon Executive Woodline II Desk Accessories, Mahogany |        8
 2026-12-13 | Emily Phan | Xerox 1975                                             |        2
 2026-12-13 | Emily Phan | Xerox 1996                                             |        6
 2026-12-18 | Emily Phan | Newell 327                                             |        3
 2026-12-18 | Emily Phan | Xerox 1996                                             |        2
 2026-12-18 | Emily Phan | Xerox 213                                              |        5
(7 rows)
```

Much better!

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

> [!WARNING]
> A table can't have two columns with the same name. If we tried to save the first version of our query using `CREATE TABLE AS`, PostgreSQL would refuse and tell us that column "name" was specified more than once.

## Your turn!

Finance is waiting for the lines that cost us the most.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write a query that returns every order line with a profit **below -1000**. You'll need all four tables. Name your columns as follows.

| Column | Contents |
|---|---|
| `order_date` | The date of the order |
| `customer` | The name of the customer |
| `product` | The name of the product |
| `quantity` | The number of units on the line |
| `profit` | The profit of the line, rounded to two decimal places |

Once you're happy with your results, save them as `reports.worst_lines` using `CREATE TABLE AS`.

> [!TIP]
> If you don't have a `reports` schema yet, create it first using `CREATE SCHEMA reports;`.

## Check your work

```sql
SELECT * FROM reports.worst_lines
ORDER BY profit
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 order_date |    customer    |                  product                  | quantity |  profit
------------+----------------+-------------------------------------------+----------+----------
 2025-11-25 | Cindy Stewart  | Cubify CubeX 3D Printer Double Head Print |        5 | -6599.98
 2026-11-04 | Grant Thornton | Cubify CubeX 3D Printer Triple Head Print |        4 | -3839.99
 2023-07-26 | Luke Foster    | GBC DocuBind P400 Electric Binding System |        8 | -3701.89
 2026-04-17 | Sharelle Roach | Lexmark MX611dhe Monochrome Laser Printer |        5 | -3399.98
 2026-12-07 | Henry Goldwyn  | Ibico EPK-21 Electric Binding System      |        5 | -2929.48
(5 rows)
```

Your report should contain **22 rows**. The first one says it all. Cindy Stewart bought five 3D printers, and that single line lost Superstore 6,600 dollars! 😱

If your table doesn't look right, remove it with `DROP TABLE reports.worst_lines;` and save it again.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Scroll through your 22 lines. 3D printers, binding systems, conference tables... Is there a pattern?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Reading lines one by one won't tell us. We need **totals** per category, and here's the catch. The profit lives in `order_items`, and the category lives in `products`. In the next lesson, we'll combine our joins with `GROUP BY`.
