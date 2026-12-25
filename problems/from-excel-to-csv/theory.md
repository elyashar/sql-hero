# From Excel to CSV

We've created five tables, connected them and migrated four orders. There are another **5,107 order IDs** in Superstore's workbook. How do you feel about writing a few thousand `INSERT` statements? 😅

<p align="center"><img src="../../assets/endless-inserts-cat.png" width="350" alt="The SQL Hero cat has grown a long white beard while typing one INSERT statement after another."></p>

Fortunately, Superstore's IT department has been working on this very same problem.

<p align="center"><img src="../../assets/youve-got-mail.png" width="300" alt="The SQL Hero cat pops out of an envelope and announces, “You've got mail!”"></p>

> **From:** IT Department\
> **Subject:** The rest of the workbook
>
> Hi!
>
> We've exported each worksheet to a separate CSV file. Could you import all three files into PostgreSQL and check the data before adding it to the tables you've created?
>
> Please keep the records you've already migrated. If you find anything you can't explain, set it aside and let us know.
>
> Thanks!

## What's a CSV file?

Open your [Superstore Excel workbook](../../downloads/superstore.xls) and take a look at the **People** worksheet. It's the smallest of the three.

| Regional Manager | Region |
|---|---|
| Sadie Pawthorne | West |
| Chuck Magee | East |
| Roxanne Rodriguez | Central |
| Fred Suzuki | South |

Here's what the same information looks like in a **CSV** file.

```csv
regional_manager,region
Sadie Pawthorne,West
Chuck Magee,East
Roxanne Rodriguez,Central
Fred Suzuki,South
```

**CSV** stands for **Comma-Separated Values**. It's a plain text file. In our example, each line contains one record and a comma separates the two values. The first line contains the column names. We call it the **header**.

Remember when we agreed to use `snake_case`? We've applied the same convention to our headers. That explains why `Regional Manager` has become `regional_manager`.

<p align="center"><img src="../../assets/handshake-cats.png" width="270" alt="The SQL Hero cat and a colleague shake paws to agree on naming conventions."></p>

## What if a value contains a comma?

Remember the burgundy chair that both Phillina and Vivek bought? Imagine exporting just its product code and name.

```csv
product_code,product_name
FUR-CH-10002880,Global High-Back Leather Tilter, Burgundy
```

How many values can you see in the second line? We've got **two columns** in the header and **three values** underneath! How do we tell the programme reading the file that the second comma is part of the product's name?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>

We enclose the entire name in **double quotation marks**.

```csv
product_code,product_name
FUR-CH-10002880,"Global High-Back Leather Tilter, Burgundy"
```

> [!NOTE]
> These are the rules of the [CSV format](https://www.postgresql.org/docs/17/sql-copy.html). When we write a string in a SQL statement, we'll continue to use **single quotation marks**.

## Exporting CSV files from Excel

If you have Microsoft Excel installed, you can try exporting the files yourself. Let's start with the **Orders** worksheet.

1. Open the [Superstore Excel workbook](../../downloads/superstore.xls).
2. Select the **Orders** worksheet.
3. Go to **File → Save As**.
4. Choose **CSV UTF-8 (Comma delimited)** if available.
5. Name the file `orders.csv` and click **Save**.

> [!NOTE]
> Excel might warn you that only the active worksheet will be saved. That's perfectly normal! A CSV file can only hold one table, so we'll need a separate file for each worksheet.

Go back to the original workbook and repeat the process for **People** and **Returns**. Name the files `people.csv` and `returns.csv` respectively.

📖 You can find Microsoft's instructions for [Windows](https://support.microsoft.com/en-us/excel/get-started/import-or-export-text-txt-or-csv-files) and [macOS](https://support.microsoft.com/en-us/excel/file-formats-supported-in-excel-for-mac) here.

### What's UTF-8?

Search for `Anna Häberlin` in the **Orders** worksheet. See the little dots above the `a`? How does Excel make sure PostgreSQL can read Anna's surname correctly?

[**UTF-8**](https://www.w3.org/International/questions/qa-what-is-encoding) is a **character encoding**, a set of rules for storing text as numbers. If Excel writes the file using UTF-8 and the programme reading it assumes a different encoding, `Häberlin` might end up looking like `HÃ¤berlin`!

### Why does my CSV file use semicolons?

Open `orders.csv` in a plain text editor. Depending on your regional settings, you might see semicolons separating the values. But didn't we just say that CSV stands for **Comma-Separated Values**? 🤔

Imagine exporting just the **Row ID** and **Sales** columns for Phillina's first purchase. If you write decimal numbers using a full stop, the first two lines might look like this.

```csv
Row ID,Sales
2,3.54
```

If you use a comma as the decimal separator, Excel might use a **semicolon** to separate the columns instead.

```csv
Row ID;Sales
2;3,54
```

Same sale, same amount! The character that separates the fields is called the **delimiter**. When we import a file, we need to tell PostgreSQL which delimiter we're using.

> [!IMPORTANT]
> This exercise is optional. In the next lesson, use the CSV files we've prepared for you. We've standardised the column names, date formats and separators so that everyone can run the same commands.

## Where are our files?

We've prepared the following files from the same workbook you've been using throughout the course. You'll find them in the **next lesson's terminal**. You don't need to install Excel or export anything yourself.

| File | Worksheet | Data rows |
|---|---|---:|
| `people.csv` | People | 4 |
| `orders.csv` | Orders | 10,194 |
| `returns.csv` | Returns | 296 |

We've kept the columns in worksheet order, written dates as `YYYY-MM-DD` and used `product_code` for Excel's **Product ID**. The files contain the underlying figures, so you might see more decimal places than Excel displays.

## Where should we put the data?

Could we import `orders.csv` straight into our `orders` table? Our table has **four columns** and the file has **twenty-one**. There's another problem. Phillina's first order appears on three lines in the file, but our primary key only allows us to store that order once.

<p align="center"><img src="../../assets/excel-to-sql-cat.png" width="330" alt="The SQL Hero cat carries a box of spreadsheets from Excel to a SQL database."></p>

Remember the two meanings of the word **schema**? We're going to use a PostgreSQL schema as a separate place to put the data while we check it. This is often called a **staging area**. We'll call ours `staging`.

```mermaid
flowchart TD
    accTitle: Importing three worksheets and setting uncertain orders aside
    A["Three CSV files"] --> B["staging schema"]
    B --> C["Check and clean the data"]
    C --> D["public schema"]
    C --> E["Orders to review"]
```

We'll have a table called `staging.orders` containing **one row per line in the file** and another called `public.orders` containing **one row per order**. Both tables will live in our `superstore` database.

## What's next?

Let's start with the four regional managers. Once we know how to import four records, how much extra SQL do you think we'll need to import 10,194?

<p align="center"><img src="../../assets/thinking-cat.png" width="150" alt="The SQL Hero cat rests a paw on its chin and looks up at a question mark."></p>
