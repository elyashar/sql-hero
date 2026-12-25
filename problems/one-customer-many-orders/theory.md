# One Customer, Many Orders

Remember **Phillina Ober**? She was one of the first customers we added to our database. We've got her name, her customer ID and her segment. Now imagine she calls Superstore and asks a fairly simple question.

> Hi! Could you tell me when you shipped the office supplies I ordered on 4 January 2023?

Could we answer Phillina's question using our `customers` table? 🤔

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We'd have to go back to Excel! Open the **Orders** worksheet in your [Superstore Excel workbook](../../downloads/superstore.xls) and search for `PO-19195`. You'll find ten rows corresponding to five different orders. Let's take a closer look at four of those rows.

| Row ID | Order ID | Order Date | Ship Date |
|---|---|---|---|
| 2 | US-2023-112326 | 4 Jan 2023 | 8 Jan 2023 |
| 3 | US-2023-112326 | 4 Jan 2023 | 8 Jan 2023 |
| 4 | US-2023-112326 | 4 Jan 2023 | 8 Jan 2023 |
| 3719 | US-2024-110891 | 20 Nov 2024 | 24 Nov 2024 |

There you go, Phillina! Your order was shipped on **8 January 2023**. Now, how do we store that information in our database?

## Why don't we add a couple of columns?

We could add `order_id`, `order_date` and `ship_date` to our `customers` table. That would work beautifully for Phillina's first order. But what would we do with the one she placed in November 2024?

If we updated her record, we'd lose the details of the January order. If we inserted another record with the same customer ID, we'd violate our primary key constraint. And if we added `order_id_2`, `order_id_3` and so on, how many columns would we need for a customer who places an order every week? 😅

<p align="center"><img src="../../assets/data-duplication.png" width="270" alt="The SQL Hero cat looks dizzy. Two rows say Phillina, but the third says Philina with one l."></p>

## What does one row represent?

This is one of the most useful questions we can ask ourselves when designing a table. Let's try answering it for each piece of information we've just retrieved from Excel.

| Table | What does one row represent? | Rows we'd need for our example |
|---|---|---:|
| `customers` | One customer | 1 |
| `orders` | One order placed by a customer | 2 |
| `order_items` | One line on an order | 4 |

The customer's name belongs to the **customer**. The shipping date belongs to the **order**. The quantity of a particular product belongs to a **line on that order**.

Remember the data duplication problem we discussed in our very first lesson? Organising our data so that we can update a fact in one place is one of the goals of [**normalisation**](https://learn.microsoft.com/en-us/office/troubleshoot/access/database-normalization-description).

## How do we connect the tables?

Let's keep Phillina's record exactly as it is.

| customer_id | name | segment |
|---|---|---|
| PO-19195 | Phillina Ober | Home Office |

Now let's give each order its own row in a new table called `orders`.

| order_id | customer_id | order_date | ship_date |
|---|---|---|---|
| US-2023-112326 | PO-19195 | 2023-01-04 | 2023-01-08 |
| US-2024-110891 | PO-19195 | 2024-11-20 | 2024-11-24 |

Wait a minute! We've just spent all this time talking about avoiding data duplication and we've repeated `PO-19195` twice!

<p align="center"><img src="../../assets/one-phillina.png" width="300" alt="Three orders point to one customer record for Phillina, PO-19195. The relieved SQL Hero cat hugs the card."></p>

That's intentional. Each order needs to tell us **who placed it**. If Phillina changes her name tomorrow, we only need to update one row in `customers`. Both orders will still point to her through her customer ID.

## One-to-many relationships

A customer can place **many orders**, but each order in our design belongs to **one customer**. We call this a **one-to-many relationship**.

```mermaid
erDiagram
    accTitle: One customer can place many orders
    customers ||--o{ orders : places
    customers {
        string customer_id PK
        string name
        string segment
    }
    orders {
        string order_id PK
        string customer_id FK
        date order_date
        date ship_date
    }
```

Read the line from left to right. The little circle next to `orders` means **zero** and the three branches mean **many**. We can register a customer before they've placed their first order. In the opposite direction, the two vertical lines next to `customers` mean **exactly one**.

## Your turn!

Take a look at the order with ID `US-2023-167199` in the workbook. How many records would we need in each of our three tables for this purchase? Be careful! The rows belonging to an order aren't necessarily next to each other.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Did you find **Row IDs 6, 7, 9, 10, 11, 13 and 14**? That's one customer, Maria Etezadi, one order and seven order items. We've already added Maria to `customers`, so we wouldn't need to insert her again.

## What's next?

We've decided to store the customer's ID in each order. But what would happen if we accidentally typed `PO-19159` instead of `PO-19195`? Could PostgreSQL check that the customer actually exists?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next lesson, we'll discover what those two little letters, **FK**, stand for.
