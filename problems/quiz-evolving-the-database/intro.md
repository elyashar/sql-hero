# Quiz: Evolving the Database

We've closed the Harry Olson case, doubled the size of our `orders` table, given the regional managers a home, taught our reports to keep themselves up to date and said goodbye to `staging`. And we didn't have to start again once! 😅

<p align="center"><img src="../../assets/quiz-cat.png" width="240" alt="The SQL Hero cat fills in a quiz, sweating with its tongue out in concentration."></p>

Imagine our database contained only the following rows. Use them as the starting point for each question.

**orders**

| order_id | customer | state |
|---|---|---|
| O1 | Ana | Texas |
| O2 | Ben | Texas |
| O3 | Cleo | Ohio |

**states**

| state_province | region |
|---|---|
| Ohio | East |
| Texas | Central |
| Utah | West |

**staging.lines**

| order_id | ship_mode |
|---|---|
| O1 | First Class |
| O1 | First Class |
| O2 | Same Day |
