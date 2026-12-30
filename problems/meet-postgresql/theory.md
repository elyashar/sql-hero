# Meet PostgreSQL

Now that we know what a **relational database** is and what SQL is used for, there's still one question left to answer:

> **Where** do we actually write and run our SQL **queries**?

Just like we use Excel to work with spreadsheets, we need software to manage our databases and execute our SQL instructions. 
This software is called a [Database Management System (DBMS)](https://en.wikipedia.org/wiki/Database#Database_management_system).

> [!NOTE]
> You'll often come across the following terms when working with databases:
>
> - **Database Management System (DBMS)** — the software responsible for managing databases.
> - **Database engine** — the core component of a DBMS responsible for storing, retrieving and modifying data.
> - **Database server** — the software running in the background that accepts connections and processes requests from clients.
>
> Although these terms are often used interchangeably, they have slightly different meanings.

## One language, many engines

There are many relational database management systems available. You might have heard of some of them.

| Database | Commonly used for |
|---|---|
| PostgreSQL | Web applications, business systems and data analysis |
| MySQL | Websites and web applications |
| SQLite | Mobile applications and embedded systems |
| Microsoft SQL Server | Enterprise applications and Microsoft environments |
| Oracle Database | Large enterprise systems |

All of them support SQL, although each has its own features and slight differences in syntax. These variations are known as **SQL dialects**. The good news is that most of what you'll learn throughout this course will also be useful if you work with a different database engine in the future.

<p align="center"><img src="../../assets/one-language-many-engines.png" width="420" alt="The smiling SQL Hero cat holds up a SQL sign surrounded by the logos of PostgreSQL, MySQL, SQLite, Microsoft SQL Server and Oracle Database."></p>

## Why PostgreSQL?

For our Superstore migration project, we've chosen **PostgreSQL**, often referred to as **Postgres**. There are several reasons for this choice.

- It's free and open source.
- It runs on Linux, Windows and macOS.
- It has excellent documentation and a large community.
- It supports both simple and complex database operations.
- It's widely used in professional environments.

You can learn more about it on the [official PostgreSQL website](https://www.postgresql.org/).

> [!NOTE]
> Technically, PostgreSQL is known as an **RDBMS**. Each letter stands for a word:
>
> - **R**elational
> - **D**ata**B**ase
> - **M**anagement
> - **S**ystem

## Where does PostgreSQL run?

PostgreSQL is a piece of software that you can install on your computer, just like many other applications. However, once installed, PostgreSQL typically runs in the **background**, waiting for other applications or users to send it instructions. This is what we call a **database server**, and there are several ways to run one.

### On your own computer

You can install PostgreSQL directly on your laptop or desktop computer. This is a common choice for learning, experimenting and developing applications.

### On a dedicated server

In a company like Superstore, several departments might need to access the same database simultaneously. The sales department needs to register new orders, the warehouse needs to check stock levels, and management needs to generate reports. Instead of keeping separate copies of the data on everyone's computers, the company can maintain a central database server.

```mermaid
flowchart TD
    A[Sales department] --> D
    B[Warehouse] --> D
    C[Management] --> D
    D[(Superstore Database<br/>PostgreSQL)]
```

Linux is a very common operating system for these servers.

### Inside a container

PostgreSQL can also run inside a [**container**](https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-a-container/), using tools such as Docker. A container provides an isolated environment containing the software and dependencies required to run an application. This makes it convenient to set up and reproduce database environments across different machines.

### In the cloud

Companies can also use managed database services offered by cloud providers such as Amazon Web Services, Microsoft Azure and Google Cloud. These services can take care of many administrative tasks, including software updates, backups and infrastructure maintenance.

## Installing PostgreSQL

> **Optional reading**
>
> You don't need to install anything to complete this course. However, it's useful to understand how you could set up PostgreSQL yourself.

PostgreSQL provides [installation instructions](https://www.postgresql.org/download/) for the most common operating systems.

Let's see how simple it can be to install it on Ubuntu, a popular Linux distribution.

### A quick introduction to package managers

If you've ever installed software on Windows or macOS, you're probably familiar with downloading an installer and following a series of steps. On Linux, software is often installed using a **package manager**. A package manager is a tool that helps you find, install, update and remove software. It also takes care of installing other software that a program depends on.

Different Linux distributions use different package managers.

| Linux distribution | Package manager |
|---|---|
| Ubuntu, Debian | APT |
| Fedora | DNF |
| Arch Linux | Pacman |
| Alpine Linux | APK |

Ubuntu uses [APT](https://documentation.ubuntu.com/server/how-to/software/package-management/). To install PostgreSQL, we would open a terminal and execute two commands:

1. First, update the list of available packages.

```bash
sudo apt update
```

2. Then, install PostgreSQL.

```bash
sudo apt install postgresql
```

Let's break down the second command.

| Part | Meaning |
|---|---|
| `sudo` | Run the command with administrator privileges. |
| `apt` | Use Ubuntu's package manager. |
| `install` | Install a software package. |
| `postgresql` | The name of the package we want to install. |

APT downloads PostgreSQL and its dependencies, and Ubuntu automatically configures the database service. We can check its status by running the following command on a standard Ubuntu system.

```bash
sudo systemctl status postgresql
```

And that's it! We now have a PostgreSQL installation ready to work with.

## Your own database server

Throughout this course, you'll have your very own **virtual machine (VM)**. A virtual machine is a computer running inside another computer. It has its own operating system, files and installed software. We've already prepared yours.

| | Your environment |
|---|---|
| Operating system | Alpine Linux |
| Database engine | PostgreSQL 17 |
| Machine lifetime | Entire course |
| Installation required | None |

Your virtual machine is isolated from other students' environments and your own operating system. More importantly, **your work will persist throughout the course** ✅.

<p align="center"><img src="../../assets/postgresql-server.png" width="320" alt="The SQL Hero cat guards a PostgreSQL 17 server with a golden key."></p>

Every database you create, every table you design and every record you insert will become part of your Superstore migration project. We'll start with an **empty project** and gradually build a relational database capable of replacing Superstore's existing Excel workbook.

## What's next?

Our PostgreSQL server is ready, and in the next lesson, we'll learn how to connect to it using a command-line tool called `psql`.
