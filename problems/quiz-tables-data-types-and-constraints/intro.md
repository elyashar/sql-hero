# Quiz: Tables, Data Types and Constraints

Our `customers` table is ready to receive its first records! 🎉 Before we start migrating Superstore's data from Excel, let's make sure we understand the structure we've created and the rules we've established.

<p align="center"><img src="../../assets/quiz-cat.png" width="240" alt="The SQL Hero cat fills in a quiz, sweating with its tongue out in concentration."></p>

Throughout this quiz, assume we're working with the following table unless a question says otherwise.

```sql
CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    segment TEXT CHECK (
        segment IN ('Consumer', 'Corporate', 'Home Office')
    )
);
```
