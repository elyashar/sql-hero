# Making Decisions with CASE

Have you ever sold something for less than you paid for it? Your sales went up, but you lost money. Superstore does this more often than you might think! 😅

Finance would like to know which orders made a profit, which lost money and which broke even. They'd like a word next to each order so they can spot the losses straight away.

## Did we lose money on this order?

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
SELECT order_id, sales, profit
FROM reports.workbook
WHERE order_id = 'CA-2025-126627'
ORDER BY row_id;
```

```text
    order_id    |  sales  | profit
----------------+---------+---------
 CA-2025-126627 |  15.992 | -2.9985
 CA-2025-126627 | 120.784 | 13.5882
(2 rows)
```

One of the items lost us money. What about the order as a whole?

```sql
SELECT order_id, SUM(profit) AS total_profit
FROM reports.workbook
WHERE order_id = 'CA-2025-126627'
GROUP BY order_id;
```

```text
    order_id    | total_profit
----------------+--------------
 CA-2025-126627 |      10.5897
(1 row)
```

We made a little over $10. We need to decide what to call the order **after** adding up its items. How do we get PostgreSQL to make that decision for us?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

## When this happens, do that

Let's start with a decision about individual items. The [`CASE` expression](https://www.postgresql.org/docs/17/functions-conditional.html#FUNCTIONS-CASE) lets us return different values depending on a condition.

```sql
SELECT row_id, profit,
       CASE
           WHEN profit < 0 THEN 'Loss'
           WHEN profit = 0 THEN 'Break-even'
           ELSE 'Profit'
       END AS result
FROM reports.workbook
WHERE order_id = 'CA-2025-126627'
ORDER BY row_id;
```

```text
 row_id | profit  | result
--------+---------+--------
   5936 | -2.9985 | Loss
   5937 | 13.5882 | Profit
(2 rows)
```

PostgreSQL reads the conditions from top to bottom. As soon as one is true, it returns the value after `THEN`. If none is true, it returns the value after `ELSE`. `END` closes the expression, and `AS result` names the new column.

Let's try an experiment. What would happen if we checked for `profit <= 0` first?

```sql
WITH example(profit) AS (
    VALUES (-5), (0), (10)
)
SELECT profit,
       CASE
           WHEN profit <= 0 THEN 'Loss'
           WHEN profit = 0 THEN 'Break-even'
           ELSE 'Profit'
       END AS result
FROM example
ORDER BY profit;
```

```text
 profit | result
--------+--------
     -5 | Loss
      0 | Loss
     10 | Profit
(3 rows)
```

Zero is a loss? The first condition already includes zero, so PostgreSQL never gets to the second one for that row. The order of the conditions matters!

> [!NOTE]
> All the items in our workbook have a known profit. If a profit could be missing, we'd want to check `WHEN profit IS NULL THEN 'Unknown'` first. Otherwise, a missing amount would fall through to `ELSE 'Profit'`. Finance wouldn't be too happy about that.

## Your turn!

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat points at the screen, inviting you to have a go."></p>

Create a view called `reports.order_results` with one row per order. Use the `profit` column from `reports.workbook`.

1. Write a CTE that groups the items by `order_id` and calls the sum of their profits `total_profit`. Keep the original precision.
2. In your outer query, return `order_id`, `total_profit` and `result`, in that order. Use `CASE` to decide which label each **order** gets.

| Total profit | Result |
|---|---|
| Less than zero | `Loss` |
| Exactly zero | `Break-even` |
| Greater than zero | `Profit` |

## Check your work

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks the boxes on a checklist."></p>

```sql
SELECT *
FROM reports.order_results
WHERE order_id = 'CA-2025-126627';
```

```text
    order_id    | total_profit | result
----------------+--------------+--------
 CA-2025-126627 |      10.5897 | Profit
(1 row)
```

```sql
SELECT result, COUNT(*) AS orders
FROM reports.order_results
GROUP BY result
ORDER BY orders DESC;
```

```text
   result   | orders
------------+--------
 Profit     |   4054
 Loss       |   1040
 Break-even |     17
(3 rows)
```

1,040 orders lost money! Before anyone gets too worried, could you use the same view to find out whether Superstore made a profit overall? Try adding up `total_profit` across all the orders.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

## What's next?

The directors are about to congratulate the regional managers on their biggest jumps in sales. There's just one thing they'd like us to check first. Did those months actually make money?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>
