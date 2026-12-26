# Creating Users and Databases

You've just received another email from Superstore's IT department.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department  
> **Subject:** Let's get started!
>
> Hi!
>
> We've prepared a PostgreSQL server for your migration project. Before you start importing our data, please create a dedicated database and a user account to work with it.
>
> - **Database:** `superstore`
> - **Username:** `analyst`
>
> Please make `analyst` the owner of the database. Let us know when everything is ready!

It's time to write our first SQL statements.

## Understanding database users

In the previous lesson, we connected to PostgreSQL using an account named `postgres`. In our installation, this account is a [**superuser**](https://www.postgresql.org/docs/17/role-attributes.html).

> [!NOTE]
> A **superuser** has unrestricted administrative privileges within PostgreSQL. It can create databases, manage users, change permissions and delete data.

Imagine giving every employee at Superstore the keys to every office, warehouse and company vehicle. Probably not a great idea. The same applies to databases. Each user should have only the permissions required to perform their job. This is known as the **principle of least privilege**.

## Understanding database ownership

Every PostgreSQL database has an **owner**. The owner can make major changes to that database, including renaming or deleting it. For our learning project, we'll make `analyst` the owner of `superstore` so we can build and change its structure throughout the course. In a company, the person who analyses sales data might only need permission to read it. Database ownership would usually be a separate responsibility.

```mermaid
flowchart TD
    A[PostgreSQL server] --> B[postgres · administrator]
    A --> C[analyst · project user]
    B -->|owns| D[(postgres)]
    C -->|owns| E[(superstore)]
```

The diagram shows who owns each database. As a superuser, `postgres` can also administer `superstore`.

## Your turn!

### Step 1 — Connect as an administrator

In the Linux terminal, connect using the command we learned in the previous lesson.

```bash
psql -U postgres -d postgres
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

You should now see the `postgres=#` prompt. Enter the next commands here.

### Step 2 — Create a user

Type the following SQL statement and press **Enter**.

```sql
CREATE USER analyst;
```

PostgreSQL should respond with:

```text
CREATE ROLE
```

> [!NOTE]
> **Why does PostgreSQL say `CREATE ROLE`?** In PostgreSQL, a **user** is a [**role**](https://www.postgresql.org/docs/17/user-manag.html) that can log in. When we ran [`CREATE USER analyst;`](https://www.postgresql.org/docs/17/sql-createuser.html), PostgreSQL created a role called `analyst` and gave it permission to log in. We'll explore roles and permissions in more detail later in the course.

### A quick note about SQL syntax

Let's take apart the statement you just ran.

| Part | Meaning |
|---|---|
| `CREATE` | Create something new. |
| `USER` | The type of object we want to create. |
| `analyst` | The name we've chosen. |
| `;` | Marks the end of the SQL statement. |

SQL keywords are case-insensitive. Writing `create user analyst;` would have the same effect. You've already created the user, so you can leave that example on the page.

> [!TIP]
> Throughout this course, we'll write SQL keywords in uppercase and our own object names in lowercase. This convention makes longer statements easier to read.

<p align="center"><img src="../../assets/handshake-cats.png" width="270" alt="The SQL Hero cat and a colleague shake paws to agree on naming conventions."></p>

> [!WARNING]
> **End each SQL statement with a semicolon (`;`).** If you press **Enter** without it, the prompt changes to `postgres-#` because `psql` is waiting for you to finish the statement. Type `;` and press **Enter** to run it, or press **Ctrl+C** to cancel.

<p align="center"><img src="../../assets/warning-cat.png" width="210" alt="The SQL Hero cat holds up a yellow warning sign."></p>

### Step 3 — Verify the user

Ask PostgreSQL to list its existing roles.

```text
\du
```

Look for these two rows in the output.

```text
 Role name |                         Attributes
-----------+------------------------------------------------------------
 analyst   |
 postgres  | Superuser, Create role, Create DB, Replication, Bypass RLS
```

Our new user exists! Notice that `analyst` doesn't have the administrative privileges assigned to `postgres`.

If the output fills your terminal, press `q` to return to the prompt.

### What about passwords?

On a server that uses password authentication, you can set a password for the new user with the psql command `\password analyst`. It prompts you to enter a password without displaying it on the screen.

> [!NOTE]
> You can skip this step. Our isolated learning environment is configured to trust local connections.

### Step 4 — Create the database

While you're still connected as `postgres`, run:

```sql
CREATE DATABASE superstore OWNER analyst;
```

PostgreSQL should respond with:

```text
CREATE DATABASE
```

| Part | Meaning |
|---|---|
| [`CREATE DATABASE`](https://www.postgresql.org/docs/17/sql-createdatabase.html) | Create a new database. |
| `superstore` | The name of our database. |
| `OWNER` | Specify who will own it. |
| `analyst` | The user we created earlier. |

### Step 5 — Verify the database

Let's ask PostgreSQL for the name and owner of each database.

```sql
SELECT datname AS "Name", pg_get_userbyid(datdba) AS "Owner" FROM pg_database ORDER BY 1;
```

Copy it as it is for now. We'll start writing our own queries in the next lesson. You should see the following entries.

```text
    Name    |  Owner
------------+----------
 postgres   | postgres
 superstore | analyst
 template0  | postgres
 template1  | postgres
(4 rows)
```

> [!TIP]
> **Remember `\l`?** It's the short way to list the databases, but it shows many more columns, so the rows can wrap and become hard to read. Run `\x` first to show each column on its own line, then `\l superstore` to list only our database. Run `\x` again to go back to normal tables. If the output fills your terminal, press `q` to return to the prompt.

### What happens if I run the same command twice?

Your VM keeps your work between lessons. If you come back tomorrow and repeat the two creation statements as `postgres`, you'll see these messages.

```text
ERROR:  role "analyst" already exists
ERROR:  database "superstore" already exists
```

PostgreSQL is telling you those names are already in use. Your existing user and database are still there.

<p align="center"><img src="../../assets/error-cat.png" width="240" alt="The SQL Hero cat covers one eye with a paw as an error appears on the screen."></p>

Check `\du` and `\l` before trying again. If the user exists and owns the database, you're ready to continue. If only the user exists, pick up at Step 4. There's no need to delete anything or reset your VM.

### Step 6 — Connect as the new user

Disconnect from the administrator session.

```text
\q
```

Now, from the Linux terminal, connect using the new account.

```bash
psql -U analyst -d superstore
```

Your prompt should now look like this.

```text
superstore=>
```

Compare it with the prompt you saw earlier.

| | Before | Now |
|---|---|---|
| Database | `postgres` | `superstore` |
| Prompt ending | `#` | `>` |
| User privileges | Superuser | Regular user |

By default, psql uses `#` to indicate a superuser connection and `>` for a regular user.

Let's confirm our connection details.

```text
\conninfo
```

You should see that you're connected to the `superstore` database as `analyst`.

## Check your work

✅ Exit `psql` using `\q` and click **Check** below the lesson. Keep the terminal open while the app verifies that:

- The `analyst` user exists and can log in.
- The `superstore` database exists and belongs to `analyst`.
- The user can connect to `superstore` without superuser privileges.

<p align="center"><img src="../../assets/checklist-cat.png" width="210" alt="The SQL Hero cat ticks three boxes on a paper checklist."></p>

You can press **Check** again after making a correction. The check leaves your data untouched.

## What's next?

Superstore now has a database and a dedicated account for the migration. Both will be available throughout the course. Our database is still **empty**. Can we ask PostgreSQL a question before we've created any tables?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

In the next lesson, we'll try it with **`SELECT`**.
