# Searching Text

Customer Service needs our help, and they need it quickly.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Customer Service\
> **Subject:** Who's Harry?
>
> Hi!
>
> A customer phoned this morning about a late delivery. He said his name was Harry, and the line went dead before we could ask for his surname. 😅
>
> Could you send us a list of all our customers called Harry? We'll try to work out which one it was.
>
> Thanks!

A first name is all we've got. Let's see how far it takes us.

## Looking for Harry

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

We know how to find a customer by name, so let's try that first.

```sql
SELECT customer_id, name, segment
FROM customers
WHERE name = 'Harry';
```

```text
 customer_id | name | segment
-------------+------+---------
(0 rows)
```

Nobody! 🤔 The `=` operator compares the **entire** value. We don't have a customer whose full name is just `Harry`.

What we're really looking for is a name that **starts with** `Harry`, followed by anything else. That's what the [`LIKE`](https://www.postgresql.org/docs/17/functions-matching.html#FUNCTIONS-LIKE) operator is for.

```sql
SELECT customer_id, name, segment
FROM customers
WHERE name LIKE 'Harry%'
ORDER BY customer_id;
```

```text
 customer_id |     name     |  segment
-------------+--------------+-----------
 HG-14845    | Harry Greene | Consumer
 HM-14860    | Harry Marie  | Corporate
 HO-15230    | Harry Olson  | Consumer
 HO-15231    | Harry Olson  | Consumer
 HO-15232    | Harry Olson  | Consumer
 HO-15233    | Harry Olson  | Consumer
 HO-15234    | Harry Olson  | Consumer
(7 rows)
```

Seven Harrys, and five of them are called **Harry Olson**. Of course they are. 😅

<p align="center"><img src="../../assets/five-harry-olsons.png" width="310" alt="The SQL Hero cat stares in disbelief at five rows that all say Harry Olson."></p>

Good luck, Customer Service!

## The percent sign

The text we give to `LIKE` is called a **pattern**. Inside a pattern, the percent sign (`%`) stands for **any number of characters**, including none at all. Where we put it changes the question.

| Pattern | Matches names that… | Example |
|---|---|---|
| `'Harry%'` | start with `Harry` | Harry Greene |
| `'%Olson'` | end with `Olson` | Harry Olson |
| `'%arr%'` | contain `arr` anywhere | Harry Marie, Darren Powers |

## The underscore

There's a second special character. The underscore (`_`) stands for **exactly one character**. Look at the customer IDs of our five Harry Olsons. They're identical except for the last digit!

```sql
SELECT customer_id, name
FROM customers
WHERE customer_id LIKE 'HO-1523_'
ORDER BY customer_id;
```

```text
 customer_id |    name
-------------+-------------
 HO-15230    | Harry Olson
 HO-15231    | Harry Olson
 HO-15232    | Harry Olson
 HO-15233    | Harry Olson
 HO-15234    | Harry Olson
(5 rows)
```

## Mind the capital letters

Let's move on to our catalogue. How many of our products have the word `Chair` in their name?

```sql
SELECT COUNT(*)
FROM products
WHERE name LIKE '%Chair%';
```

```text
 count
-------
   106
(1 row)
```

And what happens if we forget the capital letter?

```sql
SELECT product_code, name
FROM products
WHERE name LIKE '%chair%';
```

```text
  product_code   |                                     name
-----------------+-------------------------------------------------------------------------------
 FUR-CH-10001482 | Office Star - Mesh Screen back chair with Vinyl seat
 FUR-CH-10002044 | Office Star - Contemporary Task Swivel chair with 2-way adjustable arms, Plum
 FUR-CH-10003298 | Office Star - Contemporary Task Swivel chair with Loop Arms, Charcoal
(3 rows)
```

Only three! `LIKE` is **case-sensitive**, so `Chair` and `chair` are two different words as far as PostgreSQL is concerned. Whoever typed these product names wasn't very consistent.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

When we don't care about capital letters, we can use `ILIKE`. The `I` stands for **insensitive**.

```sql
SELECT COUNT(*)
FROM products
WHERE name ILIKE '%chair%';
```

```text
 count
-------
   110
(1 row)
```

That's every product with `chair`, `Chair` or even `CHAIR` in its name.

> [!NOTE]
> `ILIKE` is a PostgreSQL extension. You won't find it in every database engine. There's also `NOT LIKE` and `NOT ILIKE` for the rows that **don't** match a pattern.

> [!WARNING]
> A pattern without `%` or `_` behaves just like `=`. If your search returns nothing, check that you haven't forgotten the percent signs.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

## Your turn!

The Marketing department is preparing a campaign for everything that rings. They'd like a list of all the products with the word **phone** in their name, no matter how it's capitalised. That includes headphones, telephones and speakerphones! They need the product code and the name.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

Write the query and check your results. Then save them as `reports.phone_products` using `CREATE TABLE AS`.

## Check your work

```sql
SELECT COUNT(*) FROM reports.phone_products;
```

```text
 count
-------
   119
(1 row)
```

Did you get **67 rows**? Then you've probably found `Phone` and missed `phone`. Remove your table with `DROP TABLE reports.phone_products;` and try a different operator.

```sql
SELECT * FROM reports.phone_products
ORDER BY name, product_code
LIMIT 5;
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
  product_code   |             name
-----------------+-------------------------------
 TEC-PH-10002398 | AT&T 1070 Corded Phone
 TEC-PH-10000576 | AT&T 1080 Corded phone
 TEC-PH-10004120 | AT&T 1080 Phone
 TEC-PH-10002890 | AT&T 17929 Lendline Telephone
 TEC-PH-10004614 | AT&T 841000 Phone
(5 rows)
```

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

Marketing loved the list, and now they'd like to know the **price** of each phone. There's just one problem. Our `order_items` table tells us the total amount of each sale and the number of units sold. Where's the price of a single unit?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We don't have a column for that. But we do have everything we need to calculate it!
