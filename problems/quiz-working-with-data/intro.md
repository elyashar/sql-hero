# Quiz: Working with Data

We've inserted our first customers, tracked down missing information, removed test records and even managed to bring Melanie's record back after deleting it! 😅

<p align="center"><img src="../../assets/quiz-cat.png" width="240" alt="The SQL Hero cat fills in a quiz, sweating with its tongue out in concentration."></p>

Imagine we've just received a fresh batch of customer records. Use the following three rows as the starting point for each question. Anything you do in one question won't affect the next one.

| customer_id | name | segment |
|---|---|---|
| JO-15145 | Jack O'Briant | Corporate |
| LS-17230 | Lycoris Saunders | `NULL` |
| VS-21820 | Vivek Sundaresam | `NULL` |

Our `customers` table has the same constraints we've been using throughout this section. The `segment` column allows `NULL` and we haven't defined a default value for it.
