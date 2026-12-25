# Practical Exercise: Customer Maintenance

It's Friday afternoon. You're about to close your laptop when you hear that familiar sound. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** One last thing before the weekend…
>
> Hi!
>
> We've been testing the programme that imports customers from Excel. We managed to import Brian Dahlen, but his segment is missing. To make matters worse, we've left a test record under his name in the database. Sorry! 😅
>
> Could you fix Brian's record, remove the test customer and add the next two customers from the workbook? We'd like to keep these changes together in a single transaction.
>
> Thanks, and have a great weekend!

## Before you start

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

You should have **ten customers** in your table, including Melanie Seite, Anthony Jacobs and Seth Vernon. If you're missing any of them, this lesson's **Starting point** contains all ten. Restoring it replaces your current work in the course VM.

### Recreate the import

The IT department hasn't really been messing around with your database. Let's recreate the result of their import by executing the following statement **once**, before starting your transaction.

```sql
INSERT INTO customers (customer_id, name)
VALUES
    ('BD-11605', 'Brian Dahlen'),
    ('TEST-022', 'Brian Dahlen');
```

```text
INSERT 0 2
```

You should now have **twelve records**. One of them shouldn't be there!

> [!NOTE]
> If you've already run this statement, skip it. Rolling back the transaction you're about to start won't undo these two inserts because they've already been committed.

## Your assignment

Open the **Orders** worksheet in your [Superstore Excel workbook](../../downloads/superstore.xls) and take a look at **Row IDs 22, 23 and 25**. Pay particular attention to the customer IDs, the spelling of the names and the segments.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

### Step 1 — Find the two Brians

Write a query that retrieves both records belonging to `Brian Dahlen`. Compare their customer IDs with the workbook. Which record should you keep? Which one should you delete?

### Step 2 — Start a transaction

Start a transaction and check your `psql` prompt. Remember the asterisk?

### Step 3 — Fix the import

- Update the real Brian Dahlen's segment to match the workbook.
- Delete the test record with customer ID `TEST-022`.
- Add **Natalie DeCherney** and **Michael Moore** using a single `INSERT` statement.

Before each `UPDATE` or `DELETE`, use a `SELECT` with the same condition to check which record you're about to modify.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 4 — Review your changes

Write a query that retrieves all three customers by name using `IN`. If the test record is still there, you should be able to spot it. Compare your results with the workbook before continuing.

If something went wrong, execute `ROLLBACK;` and start again from **Step 2**. The two Brians will be waiting for you. 😉

### Step 5 — Save your changes

Once you're happy with the results, commit your transaction. Make sure the asterisk has disappeared from your prompt.

## Check your work

Let's see how you did! Execute the following query.

```sql
SELECT *
FROM customers
WHERE name IN ('Brian Dahlen', 'Natalie DeCherney', 'Michael Moore');
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 customer_id |       name        | segment
-------------+-------------------+----------
 BD-11605    | Brian Dahlen      | Consumer
 ND-18370    | Natalie DeCherney | Consumer
 MM-17920    | Michael Moore     | Consumer
(3 rows)
```

The order of the rows may vary. You should have exactly one Brian Dahlen, and his ID should match the one in the workbook. The ten customers we started with should still be there, giving us **thirteen customers** in total.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**. The automatic check looks at the records you've saved. Only you can tell whether you remembered to make all three changes in the same transaction!

## What's next?

We've just migrated the customers from the first **25 rows** of the **Orders** worksheet. But where should we store the details of their orders? What if a customer places another order tomorrow?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Before we start designing our next table, let's put everything we've learned about working with data to the test!
