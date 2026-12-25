# Quiz: Building a Relational Database

Remember when we stored everything in a single worksheet? We now have five tables, each with a very specific job. Let's see how well you know your way around Superstore's database.

<p align="center"><img src="../../assets/quiz-cat.png" width="240" alt="The SQL Hero cat fills in a quiz, sweating with its tongue out in concentration."></p>

Assume we're starting each question with the records we had at the end of the practical exercise. Anything that happens in one question won't affect the next one.

```mermaid
erDiagram
    accTitle: The five tables in our Superstore database
    customers ||--o{ orders : places
    orders ||--o{ order_items : contains
    products ||--o{ order_items : appears_in
    orders ||--o| returns : has
```
