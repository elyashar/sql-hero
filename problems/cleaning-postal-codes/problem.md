# Cleaning Postal Codes

Remember the **32 product codes** we found with more than one product name? We decided to keep the original information until we could investigate further. This time, Superstore has given us a rule we can use to correct a problem ourselves.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Shipping Department\
> **Subject:** We're missing a few zeros!
>
> Hi!
>
> Some of our US ZIP codes lost their leading zero when they were stored as numbers. We use five digits for US addresses in this workbook. If you find a US entry with four digits, please put the zero back.
>
> Leave the Canadian entries as they are. Thanks!

## What's data cleaning?

Identifying problems in our data and deciding how to deal with them is known as **data cleaning**. Sometimes we can correct a value using a rule we've confirmed with the business. Sometimes the safest thing to do is ask for more information.

Let's connect to Superstore and compare two entries from our staging table.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
SELECT row_id, city, postal_code
FROM staging.orders
WHERE row_id IN (62, 99)
ORDER BY row_id;
```

```text
 row_id |  city   | postal_code
--------+---------+-------------
     62 | Toronto | M7A
     99 | Linden  | 7036
(2 rows)
```

If we store `07036` as a number, what's the difference between `07036` and `7036`? Absolutely none! If we store them as **text**, however, one contains five characters and the other only four.

## How many rows are affected?

We can use [`LENGTH`](https://www.postgresql.org/docs/17/functions-string.html) to count the characters in a string. Let's count the rows that meet **both** conditions from the email.

```sql
SELECT COUNT(*)
FROM staging.orders
WHERE country = 'United States'
  AND LENGTH(postal_code) = 4;
```

```text
 count
-------
   438
(1 row)
```

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

That's **438 rows**. Does that mean we've found 438 different postal codes? Remember that several customers can live in the same area and a single order can appear on several rows.

Notice the word `AND` in our query. An entry has to belong to the United States **and** contain a four-character postal code to be included in the results.

## Your turn!

### Step 1 — Preview the correction

How do we put a zero at the beginning of a string? PostgreSQL lets us join two strings together using `||`. This operation is called **concatenation**.

```sql
SELECT postal_code, '0' || postal_code AS corrected
FROM staging.orders
WHERE row_id = 99;
```

```text
 postal_code | corrected
-------------+-----------
 7036        | 07036
(1 row)
```

The two vertical lines join the string `'0'` to the existing postal code. We've used `AS corrected` to give the result a more descriptive column heading. Have we changed anything in our table yet? No! We've only executed a `SELECT`.

### Step 2 — Correct the affected rows

Start a transaction and use the exact same `WHERE` clause we used when counting the rows.

```sql
BEGIN;
```

```sql
UPDATE staging.orders
SET postal_code = '0' || postal_code
WHERE country = 'United States'
  AND LENGTH(postal_code) = 4;
```

```text
UPDATE 438
```

> [!WARNING]
> The **438** in the response should match the number of rows you found before the update. If the numbers don't match, execute `ROLLBACK;` and check your condition before trying again.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Check your work

Let's go back to Toronto and Linden.

```sql
SELECT row_id, city, postal_code
FROM staging.orders
WHERE row_id IN (62, 99)
ORDER BY row_id;
```

```text
 row_id |  city   | postal_code
--------+---------+-------------
     62 | Toronto | M7A
     99 | Linden  | 07036
(2 rows)
```

That's better! Toronto's entry is untouched and Linden has its leading zero back. Let's make sure we haven't missed any other four-digit US entries.

```sql
SELECT COUNT(*)
FROM staging.orders
WHERE country = 'United States'
  AND LENGTH(postal_code) = 4;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
 count
-------
     0
(1 row)
```

If everything looks good, keep the changes.

```sql
COMMIT;
```

Have a look at **Row ID 3572** in your [workbook](../../downloads/superstore.xls). Burlington's code, `05401`, already had its leading zero. Eleven rows had that code before we started. We've added 438 more leading zeros, giving us **449 US entries** starting with zero. Imagine if we'd added a zero to every US entry!

We've corrected the entries in `staging.orders`. The original workbook and the CSV files are unchanged.

✅ Exit `psql` using `\q` and click **Check** in the terminal toolbar, next to **Start shell**.

## What's next?

What if the workbook told us that **four different customers placed the very same order**? Would we be able to fix that with an `UPDATE` statement as well?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>
