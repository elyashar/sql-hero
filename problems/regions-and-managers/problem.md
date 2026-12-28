# Regions and Managers

Logistics has read our figures, and they've got a follow-up. 📩

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** Logistics Department\
> **Subject:** Re: How do we ship?
>
> Hi!
>
> Thanks for the shipping modes! One more thing. For every order, we'd like to know the **region** it was sent to and the **regional manager** responsible for it.
>
> Thanks!

Our orders don't know where they were sent. And our regional managers have been waiting in `staging` since the day we imported them.

## Meet the managers (again)

Open your Linux terminal and connect to Superstore.

```bash
psql -U analyst -d superstore
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

```sql
SELECT * FROM staging.people
ORDER BY region;
```

```text
 regional_manager  | region
-------------------+---------
 Roxanne Rodriguez | Central
 Chuck Magee       | East
 Fred Suzuki       | South
 Sadie Pawthorne   | West
(4 rows)
```

Four regions, four managers. Now let's find out where Phillina's first order was sent.

```sql
SELECT DISTINCT order_id, city, state_province, country, region
FROM staging.orders
WHERE order_id = 'US-2023-112326';
```

```text
    order_id    |    city    | state_province |    country    | region
----------------+------------+----------------+---------------+---------
 US-2023-112326 | Naperville | Illinois       | United States | Central
(1 row)
```

Naperville, Illinois. That's in the Central region, which makes Roxanne Rodriguez the manager responsible.

## Where does the region belong?

We added a column to `orders` in the previous lesson. It's tempting to add another one called `region` and call it a day.

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

Let's ask ourselves a question first. **Why** is Phillina's order in the Central region?

It has nothing to do with Phillina, or with what she bought, or with the day she bought it. Her order is in the Central region because **Illinois** is. Any other order sent to Illinois would be in the Central region too.

Does the worksheet agree? Let's look for a state that appears in more than one region.

```sql
SELECT state_province
FROM staging.orders
GROUP BY state_province
HAVING COUNT(DISTINCT region) > 1;
```

```text
 state_province
----------------
(0 rows)
```

There isn't one. The region is a fact about the **state**, not about the order.

How many times would we be storing that fact if we copied it into `orders`?

```sql
SELECT COUNT(DISTINCT state_province) AS states,
       COUNT(DISTINCT order_id) AS orders
FROM staging.orders;
```

```text
 states | orders
--------+--------
     59 |   5111
(1 row)
```

There are only **59** states and provinces, and we'd be writing their regions on **5,111** orders. Texas alone would have its region repeated 487 times. If Superstore moved Texas to the South region one day, we'd have to correct all 487 orders and hope we hadn't missed any.

<p align="center"><img src="../../assets/data-duplication.png" width="270" alt="The SQL Hero cat looks dizzy. Two rows say Phillina, but the third says Philina with one l."></p>

We've been here before! The category of a product used to be repeated on every line of the worksheet, until we gave products a table of their own. The rule we followed then still holds.

> [!TIP]
> Before you add a column, ask what its value **depends on**. A fact belongs in the table of the thing it describes, and it should be stored only once.

The same goes for the manager. Roxanne isn't the manager of Illinois, or of Phillina's order. She's the manager of the **Central region**.

So we need two new tables.

```mermaid
erDiagram
    accTitle: Each region contains many states and provinces
    regions ||--o{ states : contains
```

| Table | One row for each | What it knows |
|---|---|---|
| `regions` | Region | The name of its manager |
| `states` | State or province | Its country and the region it belongs to |

## Creating the regions table

Let's begin with the regions, because the states will have to point at them.

```sql
CREATE TABLE regions (
    region TEXT PRIMARY KEY,
    manager TEXT NOT NULL
);
```

```text
CREATE TABLE
```

Our four managers can move straight in from `staging`.

```sql
INSERT INTO regions (region, manager)
SELECT region, regional_manager
FROM staging.people;
```

```text
INSERT 0 4
```

Have you noticed that the names don't match? The worksheet called the column `regional_manager`, and we've called ours `manager`. PostgreSQL doesn't mind. `INSERT ... SELECT` pairs the columns up by their **position**, not by their name. Inside a table called `regions`, the word "regional" doesn't tell us anything new.

```sql
SELECT * FROM regions
ORDER BY region;
```

```text
 region  |      manager
---------+-------------------
 Central | Roxanne Rodriguez
 East    | Chuck Magee
 South   | Fred Suzuki
 West    | Sadie Pawthorne
(4 rows)
```

## Your turn!

The regions are ready. The states are yours.

<p align="center"><img src="../../assets/your-turn-cat.png" width="280" alt="The SQL Hero cat winks and points at the terminal. Your turn!"></p>

### Step 1 — Create the states table

Create a table called `states` with the following columns.

| Column | Type | Rules |
|---|---|---|
| `state_province` | `TEXT` | The primary key |
| `country` | `TEXT` | Mandatory |
| `region` | `TEXT` | Mandatory. It must be one of the regions in our `regions` table. |

We'll call the table `states` to keep things short. Sorry, Canada! 🇨🇦 Your provinces live here too.

> [!TIP]
> Which kind of constraint makes sure a value exists in another table? We used one to connect `orders` to `customers`.

### Step 2 — Fill it using the worksheet

Insert **one row for each state or province** using `staging.orders`. You'll need its `state_province`, `country` and `region` columns.

The worksheet has 10,194 lines and we only want each state once. Which keyword takes care of that?

PostgreSQL should answer with `INSERT 0 59`.

### Step 3 — Try to break it

Let's invent a state in a region that doesn't exist.

```sql
INSERT INTO states (state_province, country, region)
VALUES ('Atlantis', 'Greece', 'Underwater');
```

```text
ERROR:  insert or update on table "states" violates foreign key constraint "states_region_fkey"
DETAIL:  Key (region)=(Underwater) is not present in table "regions".
```

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

No such region! Did you get a similar error? If PostgreSQL answered with `INSERT 0 1` instead, your `region` column is missing its foreign key. Remove the table using `DROP TABLE states;` and go back to Step 1.

### Step 4 — Travel from states to managers

`states` points at `regions`, so we can join them. How many states and provinces does each manager look after?

```sql
SELECT r.region, r.manager, COUNT(*) AS states
FROM regions AS r
JOIN states AS s ON r.region = s.region
GROUP BY r.region, r.manager
ORDER BY states DESC, r.region;
```

```text
 region  |      manager      | states
---------+-------------------+--------
 East    | Chuck Magee       |     20
 Central | Roxanne Rodriguez |     14
 West    | Sadie Pawthorne   |     14
 South   | Fred Suzuki       |     11
(4 rows)
```

Chuck Magee has his hands full. What about our Canadian provinces?

```sql
SELECT s.state_province, s.region, r.manager
FROM states AS s
JOIN regions AS r ON s.region = r.region
WHERE s.country = 'Canada'
ORDER BY s.region, s.state_province;
```

```text
      state_province       | region  |      manager
---------------------------+---------+-------------------
 Manitoba                  | Central | Roxanne Rodriguez
 New Brunswick             | East    | Chuck Magee
 Newfoundland and Labrador | East    | Chuck Magee
 Nova Scotia               | East    | Chuck Magee
 Ontario                   | East    | Chuck Magee
 Prince Edward Island      | East    | Chuck Magee
 Quebec                    | East    | Chuck Magee
 Alberta                   | West    | Sadie Pawthorne
 British Columbia          | West    | Sadie Pawthorne
 Saskatchewan              | West    | Sadie Pawthorne
(10 rows)
```

Six of our ten provinces are Chuck's as well. No wonder he never answers his emails.

## Check your work

```text
\d states
```

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

```text
                 Table "public.states"
     Column     | Type | Collation | Nullable | Default
----------------+------+-----------+----------+---------
 state_province | text |           | not null |
 country        | text |           | not null |
 region         | text |           | not null |
Indexes:
    "states_pkey" PRIMARY KEY, btree (state_province)
Foreign-key constraints:
    "states_region_fkey" FOREIGN KEY (region) REFERENCES regions(region)
```

You should see a primary key, two more `not null` columns and a foreign key that references `regions`.

Remember our worry about Texas? Have a look at what moving it to another region would take now.

```sql
SELECT * FROM states
WHERE state_province = 'Texas';
```

```text
 state_province |    country    | region
----------------+---------------+---------
 Texas          | United States | Central
(1 row)
```

**One row.** A single `UPDATE` would move the whole state, and every order sent to Texas would follow it.

✅ Exit `psql` using `\q` and click **Check** below the lesson.

🎉 Two new tables, and every fact in them is stored exactly once!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

## What's next?

We can travel from a state to its region, and from a region to its manager. There's still a gap in the road, though. Our **orders** don't know which state they were sent to.

<p align="center"><img src="../../assets/detective-cat.png" width="270" alt="The SQL Hero cat peers through a magnifying glass and points to the highlighted Segment column."></p>

The worksheet knows the city, the state and the postal code of every order. In the next lesson, we'll bring that address into `orders`, and Logistics will finally get its answer.
