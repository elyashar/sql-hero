# Finding Specific Records

You've just received another email from Superstore's Sales department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** Missing customer segments
>
> Hi!
>
> Could you send us a list of all the customers whose segment hasn't been assigned yet? We only need their customer IDs and names.
>
> Thanks!

Easy enough! We know that **Lycoris Saunders** and **Vivek Sundaresam** are the two customers we're looking for. But imagine having to go through thousands of records every time someone asks us a question like this. There must be a better way!

## Selecting specific columns

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

So far, whenever we've wanted to retrieve information from our `customers` table, we've executed the following query.

```sql
SELECT * FROM customers;
```

Remember what the asterisk (`*`) means? We're asking PostgreSQL to retrieve **all the columns** from our table. However, the Sales department only needs two of them.

Let's replace the asterisk with the names of the columns we're interested in.

```sql
SELECT customer_id, name
FROM customers;
```

```text
 customer_id |       name
-------------+------------------
 DP-13000    | Darren Powers
 PO-19195    | Phillina Ober
 MB-18085    | Mick Brown
 ME-17320    | Maria Etezadi
 JO-15145    | Jack O'Briant
 LS-17230    | Lycoris Saunders
 VS-21820    | Vivek Sundaresam
(7 rows)
```

Much better! We've managed to retrieve only the **columns** we're interested in. But how do we retrieve only the **rows** we're interested in?

## The WHERE clause

Suppose we wanted to retrieve all the customers belonging to the **Corporate** segment. We could do so using the [`WHERE` clause](https://www.postgresql.org/docs/17/tutorial-select.html).

```sql
SELECT customer_id, name
FROM customers
WHERE segment = 'Corporate';
```

```text
 customer_id |     name
-------------+---------------
 JO-15145    | Jack O'Briant
(1 row)
```

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

Let's break down our query.

| Clause | Meaning |
|---|---|
| `SELECT customer_id, name` | Which columns do we want to retrieve? |
| `FROM customers` | Which table do we want to retrieve them from? |
| `WHERE segment = 'Corporate'` | Which condition must a row satisfy to be included in the results? |

PostgreSQL evaluates the condition for each row and returns only those for which the condition is **true**.

> [!NOTE]
> Did you notice that we're using the `segment` column to filter our results even though we haven't included it in our `SELECT` clause? We can filter records using columns we're not interested in displaying.

## Your turn!

Try writing a query that retrieves the customer IDs and names of all the customers belonging to the **Home Office** segment.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Your query should look something like this.

```sql
SELECT customer_id, name
FROM customers
WHERE segment = 'Home Office';
```

```text
 customer_id |     name
-------------+---------------
 PO-19195    | Phillina Ober
 ME-17320    | Maria Etezadi
(2 rows)
```

## Filtering missing values

Let's get back to the email from the Sales department. We need to retrieve the customers whose segment is `NULL`. Following what we've just learned, we might be tempted to write the following query.

```sql
SELECT customer_id, name
FROM customers
WHERE segment = NULL;
```

Go ahead and execute it.

```text
 customer_id | name
-------------+------
(0 rows)
```

Wait a minute! Where are Lycoris and Vivek? 😱

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Remember that `NULL` represents missing or unknown information. Can we say that an unknown value is equal to another unknown value? We simply don't know!

In SQL, comparing a value to `NULL` using `=` produces an **unknown** result. And remember that `WHERE` only returns rows for which the condition is **true**.

> [!WARNING]
> Use [`IS NULL`](https://www.postgresql.org/docs/17/functions-comparison.html) to check whether a value is missing. PostgreSQL won't report a syntax error if you use `= NULL`, which makes this particular mistake quite easy to overlook.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Check your work

Let's give it another try.

```sql
SELECT customer_id, name
FROM customers
WHERE segment IS NULL;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |       name
-------------+------------------
 LS-17230    | Lycoris Saunders
 VS-21820    | Vivek Sundaresam
(2 rows)
```

There they are! 🎉 We can finally reply to the Sales department.

What if we wanted to retrieve the customers who **already have a segment assigned**? We could use `IS NOT NULL`.

```sql
SELECT customer_id, name
FROM customers
WHERE segment IS NOT NULL;
```

How many records would you expect PostgreSQL to return? Execute the query and find out!

You should get **five rows**. Together with the two customers whose segment is missing, that accounts for all seven customers in our table. Exit `psql` using `\q` and click **Mark as done** below the lesson.

## What's next?

A few minutes later, you've received a reply from the Sales department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Sales Department\
> **Subject:** Re: Missing customer segments
>
> Hi!
>
> We've confirmed that both Lycoris Saunders and Vivek Sundaresam belong to the Consumer segment. Could you update their records accordingly?
>
> Thanks!

We've already learned how to insert new records and retrieve existing ones. But how do we **modify** information we've already stored? And more importantly, how do we make sure we only modify the records we're interested in?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next lesson, we'll discover the `UPDATE` statement.
