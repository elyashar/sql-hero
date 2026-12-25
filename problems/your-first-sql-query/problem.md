# Your First SQL Query

In the previous lesson, you created the `superstore` database and an account called `analyst`. We haven't created any tables yet. Can we still ask PostgreSQL a question? Let's find out. 😎 

## Connect to Superstore

From your Linux terminal, start the **PostgreSQL client**:

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

If you're already at the `superstore=>` prompt, you can stay there.

> [!TIP]
> You can use `\conninfo` to check that you're connected to the `superstore` database, as the user `analyst`.

Enter the rest of this lesson's queries directly in **psql**. Finish each statement with a **semicolon** (`;`) and press **Enter**.

## Hello, Superstore!

We use [`SELECT`](https://www.postgresql.org/docs/17/sql-select.html) to ask PostgreSQL to return a result. Let's start with a greeting.

```sql
SELECT 'Hello, Superstore!';
```

You should see something like this.

```text
      ?column?
--------------------
 Hello, Superstore!
(1 row)
```

🎉 You've just executed your first SQL query!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

| Part | Meaning |
|---|---|
| `SELECT` | Ask PostgreSQL to return a result. |
| `'Hello, Superstore!'` | The text we want it to return. |
| `;` | Mark the end of the statement. |

In SQL, a piece of text enclosed in **single quotes** is called a [**string literal**](https://www.postgresql.org/docs/17/sql-syntax-lexical.html#SQL-SYNTAX-STRINGS). Notice the heading `?column?`. We'll learn how to give our results more useful names in a moment.

## SQL as a calculator

A customer wants to buy three office chairs at $149.99 each. How much will they pay before tax?

```sql
SELECT 149.99 * 3;
```

The **output** should look something like:

```text
 ?column?
----------
   449.97
(1 row)
```

PostgreSQL calculated the total using the numbers you supplied. It didn't need to look anything up in a table. Try a few other calculations in `psql`:

| Operator | Operation | Query | Result |
|---|---|---|---:|
| `+` | Addition | `SELECT 10 + 5;` | 15 |
| `-` | Subtraction | `SELECT 10 - 5;` | 5 |
| `*` | Multiplication | `SELECT 10 * 5;` | 50 |
| `/` | Division | `SELECT 10 / 5;` | 2 |
| `%` | Remainder | `SELECT 10 % 3;` | 1 |

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

> [!TIP]
> **Something to try**
>
> What do you expect `SELECT 5 / 2;` to return? Try it, then run `SELECT 5.0 / 2;`.
>
> Keep those two results in mind. We'll discover why they're different when we explore data types in the next section.

## Giving our results meaningful names

Imagine sending the sales team a report with a column labelled `?column?`. Would they know what the number represents? Use the `AS` keyword to give the calculation a name.

```sql
SELECT 149.99 * 3 AS total_price;
```

```text
 total_price
-------------
      449.97
(1 row)
```

This temporary name is called an [**alias**](https://www.postgresql.org/docs/17/queries-select-lists.html#QUERIES-COLUMN-LABELS). It changes how the result is presented without modifying any stored data.

## Returning multiple values

We can return several values in a single query by separating them with commas.

```sql
SELECT
    'Office Chair' AS product_name,
    149.99 AS unit_price,
    3 AS quantity,
    149.99 * 3 AS total_price;
```

If you type the query one line at a time, the prompt changes to `superstore->` while psql waits for the rest. The semicolon on the last line tells psql the statement is complete.

```text
 product_name | unit_price | quantity | total_price
--------------+------------+----------+-------------
 Office Chair |     149.99 |        3 |      449.97
(1 row)
```

Does this look familiar? Our result already looks like a small Excel spreadsheet, complete with column names and a row of data. We could write the same query on one line.

```sql
SELECT 'Office Chair' AS product_name, 149.99 AS unit_price, 3 AS quantity, 149.99 * 3 AS total_price;
```

Both versions produce the same result. As our queries grow, putting each value on its own line will make them easier to read and change.

## Asking PostgreSQL about itself

In the last lesson, we used `\conninfo` to check our connection. We can also ask for individual details using SQL.

```sql
SELECT current_database();
```

The **output** should look like:

```text
 current_database
------------------
 superstore
(1 row)
```

The built-in function [`current_database()`](https://www.postgresql.org/docs/17/functions-info.html#FUNCTIONS-INFO-SESSION) returns the name of the database we're connected to.

> [!NOTE]
> Remember when we talked about **SQL dialects**? Well, `current_database()` is a PostgreSQL-specific function. Other database engines may provide different functions to retrieve the same information.
>
> For example, in MySQL, we would write `SELECT DATABASE();`.
>
> Throughout this course, we'll occasionally encounter features specific to PostgreSQL.

Now let's find out which user we're working as.

```sql
SELECT current_user;
```

The **output** should look like:

```text
 current_user
--------------
 analyst
(1 row)
```

Notice the parentheses after `current_database()`. Leave them off `current_user`, which is a [special SQL expression](https://www.postgresql.org/docs/17/functions-info.html#FUNCTIONS-INFO-SESSION).

## Your turn!

You've received another email from Superstore's IT department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department  
> **Subject:** Connection verification
>
> Hi!
>
> Before we proceed with the migration, could you confirm that you're connected to the correct database using your new account?
>
> Please send us a single query that returns your database name and username.
>
> Thanks!

Write one `SELECT` statement in psql that produces this result.

```text
 database_name | username
---------------+----------
 superstore    | analyst
(1 row)
```

Use aliases to match both column headings. Ask PostgreSQL for the current database and user so your query will still work if someone runs it from a different account. Don't type `'superstore'` or `'analyst'` into the query.

> [!TIP]
> Compare your result with the output above. You can also use `\conninfo` to double-check both values. When they match, type `\q` to return to the Linux terminal and choose **Mark as done**.

## What's next?

You've completed the first section of SQL Hero! In this lesson you've learned:

- How to connect to a PostgreSQL server.
- How to create a database and a user.
- How to write queries that calculate totals and report connection details.

Our query returned a row about office chairs, but where would we store that row so it's still there tomorrow?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next section, we'll return to the Superstore workbook and design our first database table.
