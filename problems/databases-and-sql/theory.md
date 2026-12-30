# Databases and SQL

A **database** is an organised collection of data that makes it possible to store, retrieve and modify information.

<p align="center"><img src="../../assets/database-logos.png" width="420" alt="The puzzled SQL Hero cat is surrounded by the logos of MySQL, PostgreSQL, SQLite, MongoDB, CouchDB, Redis, Amazon DynamoDB, Neo4j and Amazon Neptune."></p>

## Types of databases

There are multiple types of databases:

- Relational databases (like MySQL, PostgreSQL and SQLite).
- Document databases (like MongoDB and CouchDB).
- Key-value databases (like Redis and Amazon DynamoDB).
- Graph databases (like Neo4j and Amazon Neptune).

Each type of database organises and stores information differently, making it better suited to certain kinds of problems. For **Superstore**, we'll build a [**relational database**](https://www.postgresql.org/docs/17/tutorial-concepts.html), which organises data into **tables** that can be connected to one another.

## What's a table?

Relational databases organize data into tables. Let's revisit the simplified `products` table from the previous lesson.

| product_id | name | category | price |
|---:|---|---|---:|
| 1 | Office Chair | Furniture | 149.99 |
| 2 | Wireless Mouse | Technology | 24.99 |
| 3 | Notebook | Office Supplies | 4.50 |
| 4 | Standing Desk | Furniture | 349.00 |

If you've used a spreadsheet, this layout will look familiar.

- **Columns** describe the information we want to store about each product, such as its name, category or price.
- **Rows** represent individual records. The first row contains the details of the Office Chair.
- **Values** are the individual pieces of information in a row. For example, `149.99` is the value in the Office Chair's `price` column.

Our table has four columns and four rows of data. The **headings** tell us what each column means. The `product_id` column gives each product a unique identifier. When a customer buys an Office Chair, we can use its ID, `1`, to link the order item to the right product.

## What's SQL?

SQL stands for [**Structured Query Language**](https://www.postgresql.org/docs/17/tutorial-sql-intro.html). It's a language we use to communicate with relational databases. Imagine your manager asks you a question:

> Which products cost more than $100?

In SQL, you could express that question like this.

```sql
SELECT name, price
FROM products
WHERE price > 100;
```

A request for information like this is called a [**query**](https://www.postgresql.org/docs/17/sql-select.html). Here's what the database would return for our example.

```text
     name      | price
---------------+--------
 Office Chair  | 149.99
 Standing Desk | 349.00
(2 rows)
```

Compare the result with the original table. Only two products cost more than $100, and we asked to see just their names and prices. Don't worry about understanding every word yet. We'll write queries together soon. For now, you can read the example without running it. We haven't created the table yet.

## What's PostgreSQL?

[**PostgreSQL**](https://www.postgresql.org/), often called just **Postgres**, is the software that will manage our database and carry out our SQL instructions. When we execute a **SQL query**, the **Postgres server** processes it, retrieves the requested information and returns the results.

> [!NOTE]
> Throughout this course, you'll have your very own **Postgres server** running inside a **virtual machine**, all within **Mankee brain**. You can experiment, make mistakes and learn without affecting anyone else's data. In the next lesson, we'll explore where PostgreSQL runs and why we've chosen it for Superstore.

You gotta get familiar with three things:

- Superstore's database holds the product information.
- SQL is the language you use to ask the question.
- The **Postgres server** executes your query, finds the matching products and sends you the results.
