# Connecting to PostgreSQL

Our **PostgreSQL server** is up and running inside our **virtual machine**, but:

- How do we communicate with it?
- How do we tell it to create a database, store a new product or retrieve yesterday's orders?

We need a **database client**!

<p align="center"><img src="../../assets/client-to-server.png" width="420" alt="The SQL Hero cat plugs a cable from a laptop running psql into the PostgreSQL server."></p>

## Clients and servers

You've probably used a [**client-server architecture**](https://www.postgresql.org/docs/17/tutorial-arch.html) many times without realising it. Every time you visit a website, your web browser communicates with a web server. The browser requests information, and the server responds. Databases work in a similar way.

```mermaid
flowchart LR
    A[Database client] -->|SQL instructions| B[(PostgreSQL server)]
    B -->|Results| A
```

The **client** sends instructions to the **database server**, which executes them and returns the results. There are several database clients available for PostgreSQL.

| Client | Interface |
|---|---|
| psql | Command line |
| pgAdmin | Graphical |
| DBeaver | Graphical |
| DataGrip | Graphical |

You can also communicate with a database directly from a programming language such as Python or JavaScript. Throughout this course, we'll use [**psql**](https://www.postgresql.org/docs/17/app-psql.html), the command-line client included with PostgreSQL.

## What do we need to connect?

Imagine that Superstore's IT department has just sent you the following email.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department  
> **Subject:** Database access
>
> Hi!
>
> Your database access has been configured. Here are your [connection details](https://www.postgresql.org/docs/17/libpq-connect.html#LIBPQ-PARAMKEYWORDS).
>
> - **Host:** database.superstore.example
> - **Port:** 5432
> - **Database:** superstore
> - **Username:** analyst
>
> You'll receive your temporary password separately.
>
> Welcome aboard!

Let's understand what each of these pieces of information means.

### Host

The address of the computer running the database server. It can be:

- **A domain name**, e.g. `database.superstore.example`, `db.pepsico.com` or `postgres.internal.churiska.com`.
- **An IP address**, e.g. `192.168.1.100`.
- `localhost`, when the database server is running on the same computer as the client.

You might also encounter the IP address `127.0.0.1`, which refers to **your own computer** and is sometimes displayed as `localhost`. For example, if you install PostgreSQL on your laptop and connect to it from that same laptop, you can typically use `localhost` as the host.

However, if PostgreSQL is running on another computer within your company's network, you'll need to provide that computer's **domain name** or **IP address**.

### Port

A computer can run multiple services simultaneously. Ports help identify which service we want to communicate with. PostgreSQL's default network port is **5432**.

### Database

A single PostgreSQL server can manage **multiple databases**. For example, Superstore might have separate databases for its online shop, employees and accounting department.

```mermaid
flowchart TD
    A[PostgreSQL server]
    A --> B[(superstore)]
    A --> C[(human_resources)]
    A --> D[(accounting)]
```

We need to specify which database we want to work with.

### Username

The identity we use to connect to PostgreSQL. Different users can have different permissions. Someone working in sales might be allowed to register new orders but shouldn't necessarily be able to delete an entire database.

### Password

Used to verify our identity when the server requires password authentication.

## Connecting with psql

Using the information from our imaginary email, we could connect with the following command.

```bash
psql -h database.superstore.example -p 5432 -U analyst -d superstore
```

> [!WARNING]
> ❌ Don't run this command yet. Our fictional Superstore server doesn't exist, and we haven't created our **database** or **user** either.

Let's break it down.

| Argument | Meaning |
|---|---|
| `psql` | Launch the PostgreSQL client. |
| `-h` | Host |
| `-p` | Port |
| `-U` | Username |
| `-d` | Database name |

The client would then ask us for our password if required.

## Your turn!

When the **PostgreSQL server** is first initialised, it creates:

- A **default database** called `postgres` 
- An administrator account named `postgres`

We'll use these to connect to our own **PostgreSQL server**. 

### Step 1 — Open the terminal

You'll find a terminal alongside this lesson, already connected to your **virtual machine**. A terminal allows you to interact with an operating system by typing commands.

### Step 2 — Connect to PostgreSQL

Type the following command and press **Enter**:

```bash
psql -U postgres -d postgres
```

<p align="center"><img src="../../assets/hacker-cat.png" width="280" alt="The SQL Hero cat types at a terminal, green code reflected in its sunglasses."></p>

You should see something similar to this.

```text
psql (17.x)
Type "help" for help.

postgres=#
```

🎉 Congratulations! You're connected to PostgreSQL!

<p align="center"><img src="../../assets/celebration-cat.png" width="240" alt="The SQL Hero cat jumps for joy in a shower of confetti."></p>

You might have noticed that we didn't specify a **host** or **port**. That's because both the **client** and the **server** are running inside the same virtual machine, so PostgreSQL can use a **local connection**. We've also configured our **learning environment** to allow local connections without a password.

### Step 3 — Check your connection

Execute the following command.

```text
\conninfo
```

You should see information similar to this.

```text
You are connected to database "postgres" as user "postgres"
via socket in "/var/run/postgresql" at port "5432".
```

We can now confirm which database we're connected to and which user we're connected as.

### Step 4 — Explore the available databases

Type the following command.

```text
\l
```

This lists the databases available on your PostgreSQL server. You should find three databases:

| Database | Purpose |
|---|---|
| `postgres` | Default database available for general use. |
| `template0` | A clean template used to create databases. |
| `template1` | The default template for new databases. |

Don't worry about the templates for now. If the output fills your terminal and you see `(END)` at the bottom, press `q` to return to the prompt.

### Step 5 — Disconnect

To leave the PostgreSQL client, execute the following command.

```text
\q
```

The command above returns you to your Linux terminal. The PostgreSQL server will continue running in the **background**, which you can easily verify by running:

```sh
pg_isready -U postgres
```

You should see something similar to this:

```text
/var/run/postgresql:5432 - accepting connections
```

[`pg_isready`](https://www.postgresql.org/docs/17/app-pg-isready.html) is a command-line utility included with PostgreSQL that checks whether the database server is ready to accept connections. 

> [!TIP]
> Remember, closing the **client** (`psql`) doesn't stop the **server** (`postgres`). They are two separate programs.

## Two different environments

Before moving on, it's important to understand where you're typing commands.

| Linux terminal | PostgreSQL client |
|---|---|
| `root@machine:/work#` | `postgres=#` |
| Operating system commands | SQL statements and psql commands |
| `ls`, `pwd`, `psql` | `\conninfo`, `\l`, `\q` |

The commands beginning with a backslash (`\`) are special commands understood by `psql`. They are called [**meta-commands**](https://www.postgresql.org/docs/17/app-psql.html#APP-PSQL-META-COMMANDS), and this is **not SQL**. We'll start writing actual SQL very soon.

✅ Click **Mark as done** below the lesson.

## What's next?

We've successfully connected to our PostgreSQL server, but we're still using the **default values** for the administrator account and database. It's time to give **Superstore** its own home. In the next lesson, we'll create our first database and a dedicated user to work with it.
