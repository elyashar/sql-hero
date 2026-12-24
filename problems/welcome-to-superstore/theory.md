# Welcome to Superstore!

You've just joined **Superstore**, a retail company that sells furniture, office supplies and technology products across the United States and Canada. Every day, customers place orders, products are shipped, payments are processed and sometimes things get returned. All of these activities generate **data**.

<p align="center"><img src="../../assets/superstore-cat.png" width="300" alt="The SQL Hero cat raises an eyebrow at the pile of Excel spreadsheets surrounding the Superstore logo."></p>

Here's a simplified example of what the company knows about its **products**.

| product_id | name | category | price |
|---:|---|---|---:|
| 1 | Office Chair | Furniture | 149.99 |
| 2 | Wireless Mouse | Technology | 24.99 |
| 3 | Notebook | Office Supplies | 4.50 |
| 4 | Standing Desk | Furniture | 349.00 |

Right now, Superstore keeps its sales records in **Excel sheets** 😱, and you've been hired as an SQL expert to help the company move them into a relational database. Along the way, you'll learn how to use SQL to answer questions about the business.

## The company's data

[Download the Superstore workbook (.xls)](../../downloads/superstore.xls) and open it in Excel. Keep it handy throughout the course so you can compare your SQL results with the original spreadsheet.

> [!NOTE]
> The Superstore workbook used throughout this course comes from [Tableau Public’s sample data collection](https://public.tableau.com/app/learn/sample-data).

You'll find three worksheets in the file:

| Sheet | What you'll find |
|---|---|
| Orders | The products customers ordered, along with shipping details, quantities, sales and profit |
| People | The manager responsible for each sales region |
| Returns | The order IDs of returned orders |

Open **Orders** and look at the first four rows of data. Here are a few of the columns you'll see, with sales rounded to two decimal places.

| Order ID | Order Date | Customer Name | Sub-Category | Quantity | Sales |
|---|---|---|---|---:|---:|
| US-2023-103800 | 3 Jan 2023 | Darren Powers | Paper | 2 | 16.45 |
| US-2023-112326 | 4 Jan 2023 | Phillina Ober | Binders | 2 | 3.54 |
| US-2023-112326 | 4 Jan 2023 | Phillina Ober | Labels | 3 | 11.78 |
| US-2023-112326 | 4 Jan 2023 | Phillina Ober | Storage | 3 | 272.74 |

If your manager asked how many orders came in on **4 January**, counting just rows would give you the wrong answer. If we pay attention to the table, we'll see there are **four rows**, but only **two orders**:

1. Darren Powers bought paper on **3 Jan 2023** (one row).
1. Phillina Ober bought three different products on **4 Jan 2023** (three rows)

Even though Phillina shows up in three different rows, that's a **single order**. Each product gets its own row, so her name, order ID and order date appear three times. That's a lot of **data duplication**.

## Organising the data

Data duplication is not a good thing. Imagine we discover that Phillina's name has been misspelled. How many rows would we need to update? In our small example, just three. But:

- What if Phillina had placed hundreds of orders over the past few years?
- What happens if we forget to update some of them?

We could end up with **inconsistent information** about the very same customer, not to mention the huge amount of work tracking the customer and changing their data.

<p align="center"><img src="../../assets/data-duplication.png" width="270" alt="The SQL Hero cat looks dizzy. Two rows say Phillina, but the third says Philina with one l."></p>

To reduce data duplication and avoid these kinds of problems, we could [reorganise our data into separate tables](https://learn.microsoft.com/en-us/office/troubleshoot/access/database-normalization-description). We could even do this in Excel, using a different worksheet for each table.

- **Customers** — information about our customers.
- **Products** — information about the products we sell.
- **Orders** — information about each order.
- **Order Items** — the individual products included in each order.
- **Returns** — information about returned orders.

Instead of repeating Phillina's personal information every time she places an order, we could store it once and use her unique customer ID (`PO-19195`) to reference it whenever we need it.

<p align="center"><img src="../../assets/one-phillina.png" width="300" alt="Three orders point to one customer record for Phillina, PO-19195. The relieved SQL Hero cat hugs the card."></p>

Here's what that might look like if we did that in SQL:

```mermaid
erDiagram
    accTitle: Superstore tables and their relationships
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    products ||--o{ order_items : appears_in
    orders ||--o| returns : has
    customers {
        string customer_id
        string name
        string segment
    }
    orders {
        string order_id
        string customer_id
        date order_date
        date ship_date
    }
    order_items {
        string order_id
        string product_id
        int quantity
        decimal sales
        decimal discount
        decimal profit
    }
    products {
        string product_id
        string name
        string category
        string sub_category
    }
    returns {
        string order_id
        boolean returned
    }
```

Each box represents a table. The lines show how the tables are connected. You don't need to understand every symbol yet.

<p align="center"><img src="../../assets/phillinas-order.png" width="470" alt="Follow the line from customers to orders to order_items. Phillina has one order with three items, and the SQL Hero cat celebrates."></p>

We can get all the info we need about an order, if we follow the line from **customers** to **orders**, then on to **order_items**. For Phillina's purchase, that's one customer, one order and three order items. Each item points to a product in **products**. If the order comes back, we can record it in **returns**.

## What you'll learn

By the end of this course, you'll be able to do the following.

- Retrieve and analyse business data.
- Add, modify and delete records.
- Design and create relational databases.
- Connect information from multiple tables.
- Evolve a database as business requirements change.
- Answer increasingly complex business questions using SQL.

You don't need any previous programming experience.
