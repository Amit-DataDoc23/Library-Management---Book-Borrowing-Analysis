# Library Management and Book Borrowing Analysis

An exploratory data analysis (EDA) project built with **PostgreSQL**. It models a small library as a relational database, validates the data, and answers 20 business questions about members, books and borrowing behaviour using SQL.

## Project Animated view
![Demo](https://github.com/Amit-DataDoc23/Library-Management---Book-Borrowing-Analysis/blob/dbeb8ae72189fbdafdbc90d11b7aef8213719dd8/Animated_view.gif)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Objectives](#objectives)
3. [Dataset Summary](#dataset-summary)
4. [Database Schema](#database-schema)
5. [Project Workflow](#project-workflow)
6. [Data Validation](#data-validation)
7. [Business Questions](#business-questions)
8. [Query Walkthrough](#query-walkthrough)
9. [SQL Concepts Used](#sql-concepts-used)
10. [How to Run](#how-to-run)
11. [Repository Structure](#repository-structure)
12. [Author](#author)

---

## Project Overview

Libraries generate useful data every day: who joins, which books are popular, and what is currently on loan. This project turns that data into answers. It covers the full path from creating tables and enforcing relationships to writing analytical queries that a library manager could act on.

## Objectives

- Design a clean relational model for members, books and borrowings.
- Check data quality and referential integrity before analysing.
- Identify the most active members, most borrowed books and most popular categories.
- Find members who have never borrowed and books that have never been borrowed.
- Produce a single summary query that reports the library's key borrowing figures.

## Dataset Summary

| Table | Records | Description |
|---|---|---|
| `members` | 100 | Library members with city and membership date |
| `books` | 50 | Book catalogue with author, category and price |
| `borrowings` | 300 | Individual borrowing transactions with dates and status |

The `status` column in `borrowings` is used with the values `Borrowed` and `Returned`.

## Database Schema

```sql
CREATE TABLE members (
    member_id        INT PRIMARY KEY,
    member_name      VARCHAR(50) NOT NULL,
    city             VARCHAR(50),
    membership_date  DATE
);

CREATE TABLE books (
    book_id     INT PRIMARY KEY,
    book_title  VARCHAR(100) NOT NULL,
    author      VARCHAR(50),
    category    VARCHAR(30),
    price       NUMERIC(10,2)
);

CREATE TABLE borrowings (
    borrowing_id  INT PRIMARY KEY,
    member_id     INT,
    book_id       INT,
    borrow_date   DATE,
    return_date   DATE,
    status        VARCHAR(50),
    CONSTRAINT fk_borrowing_member FOREIGN KEY (member_id) REFERENCES members(member_id),
    CONSTRAINT fk_borrowing_book   FOREIGN KEY (book_id)   REFERENCES books(book_id)
);
```

### Entity Relationship Diagram

```mermaid
erDiagram
    MEMBERS ||--o{ BORROWINGS : makes
    BOOKS   ||--o{ BORROWINGS : "is borrowed in"

    MEMBERS {
        int member_id PK
        varchar member_name
        varchar city
        date membership_date
    }
    BOOKS {
        int book_id PK
        varchar book_title
        varchar author
        varchar category
        numeric price
    }
    BORROWINGS {
        int borrowing_id PK
        int member_id FK
        int book_id FK
        date borrow_date
        date return_date
        varchar status
    }
```

`borrowings` is the bridge table. Members and books are not directly related, so any question that involves both needs a three-table join through `borrowings`.

## Project Workflow

1. Create the database and the three tables with primary and foreign keys.
2. Load the data into each table and confirm the row counts.
3. Run validation checks for invalid prices, date logic and status values.
4. Test relationships with joins.
5. Answer 20 business questions, moving from simple retrieval to aggregation and gap analysis.

## Data Validation

Before any analysis, the following checks were written:

| Check | Purpose |
|---|---|
| `COUNT(*)` on each table | Confirm 50 books, 100 members and 300 borrowings were loaded |
| Books with `price = 0` | Detect missing or invalid prices |
| `return_date < borrow_date` | Detect impossible date sequences |
| `status NOT IN ('Borrowed', 'Returned')` | Detect unexpected status values |
| Joins between tables | Confirm each borrowing links to a valid member and book |

Example, finding impossible dates:

```sql
SELECT *
FROM borrowings
WHERE return_date < borrow_date;
```

## Business Questions

| No. | Question | Main technique |
|---|---|---|
| Q1 - Q3 | Show all members, books and borrowings | `SELECT *` |
| Q4 | Total number of members | `COUNT` |
| Q5 | Total number of books | `COUNT` |
| Q6 | Member name and borrowing id | `INNER JOIN` |
| Q7 | Member name, book id and borrow date | `INNER JOIN` |
| Q8 | Member name and book title | Three-table join |
| Q9 | Complete borrowing information | Three-table join |
| Q10 | Books currently borrowed | `WHERE status = 'Borrowed'` |
| Q11 | Books borrowed by a particular member | Exact match and `LIKE` |
| Q12 | Technology books that have been borrowed | Multiple filters |
| Q13 | Number of books borrowed by each member | `GROUP BY` |
| Q14 | Top 5 members by books borrowed | `ORDER BY` with `LIMIT` |
| Q15 | Most borrowed book | `GROUP BY` and ranking |
| Q16 | Number of borrowings by category | `GROUP BY` |
| Q17 | Members who have never borrowed | `LEFT JOIN` anti-join |
| Q18 | Books that have never been borrowed | `LEFT JOIN` anti-join |
| Q19 | Most popular book category | `GROUP BY` with `LIMIT 1` |
| Q20 | Complete library borrowing summary | `COUNT(DISTINCT)` with `CASE` |

## Query Walkthrough

### Q9. Complete borrowing information

```sql
SELECT br.borrowing_id, m.member_name, b.book_title, b.author,
       br.borrow_date, br.return_date, br.status
FROM borrowings br
INNER JOIN members m ON br.member_id = m.member_id
INNER JOIN books   b ON b.book_id    = br.book_id;
```

**Explanation:** `borrowings` sits in the middle and links to `members` and `books` through its foreign keys. Starting from `borrowings` and joining outward produces one row per transaction with readable member and book details. This query is the foundation for most of the later questions.

### Q11. Books borrowed by a particular member

```sql
-- Full name known
WHERE m.member_name = 'Kavya Reddy';

-- Only part of the name known
WHERE m.member_name LIKE '%Sharma%';
```

**Explanation:** Both versions reuse the three-table join from Q9 and differ only in the filter. The exact match returns one person's history, while `LIKE` with wildcards supports a partial name search, which is how a librarian would often look someone up.

### Q14. Top 5 members who borrowed the most books

```sql
SELECT m.member_id, m.member_name, COUNT(br.borrowing_id) AS books_borrowed
FROM members m
INNER JOIN borrowings br ON m.member_id = br.member_id
GROUP BY m.member_id, m.member_name
ORDER BY books_borrowed DESC
LIMIT 5;
```

**Explanation:** Rows are grouped per member and counted, then sorted from highest to lowest. `LIMIT 5` keeps only the leaders. Grouping by both `member_id` and `member_name` guards against two members sharing the same name.

### Q17. Members who have never borrowed a book

```sql
SELECT m.member_id, m.member_name
FROM members m
LEFT JOIN borrowings br ON m.member_id = br.member_id
WHERE br.borrowing_id IS NULL;
```

**Explanation:** This is a left anti-join. A `LEFT JOIN` keeps every member, and members with no matching borrowing get `NULL` in the borrowing columns. Filtering on `IS NULL` leaves only those members. The same pattern is used in Q18 to find books that were never borrowed.

### Q19. Most popular book category

```sql
SELECT b.category, COUNT(br.borrowing_id) AS total_borrowings
FROM books b
INNER JOIN borrowings br ON b.book_id = br.book_id
GROUP BY b.category
ORDER BY total_borrowings DESC
LIMIT 1;
```

**Explanation:** Category lives in `books` while borrowing events live in `borrowings`, so the tables are joined first. Counting per category and keeping the top row answers which category is borrowed most.

### Q20. Complete library borrowing summary

```sql
SELECT
    COUNT(DISTINCT member_id)    AS active_members,
    COUNT(DISTINCT borrowing_id) AS total_borrowings,
    COUNT(DISTINCT book_id)      AS books_borrowed,
    COUNT(DISTINCT CASE WHEN status = 'Borrowed' THEN borrowing_id END) AS currently_borrowed,
    COUNT(DISTINCT CASE WHEN status = 'Returned' THEN borrowing_id END) AS books_returned
FROM borrowings;
```

**Explanation:** One query returns the headline figures. `COUNT(DISTINCT ...)` counts unique members, transactions and books. Wrapping `CASE` inside `COUNT` gives conditional counts, because `CASE` returns `NULL` when the status does not match and `COUNT` ignores `NULL` values. Here, "active members" means members who appear at least once in `borrowings`.

## SQL Concepts Used

- Table creation with primary keys, foreign keys and named constraints
- `INNER JOIN` and `LEFT JOIN`, including the left anti-join pattern
- Joining three tables through a bridge table
- Aggregation with `COUNT`, `COUNT(DISTINCT)` and `GROUP BY`
- Sorting and limiting with `ORDER BY` and `LIMIT`
- Pattern matching with `LIKE`
- Conditional aggregation with `CASE`
- Data quality checks using `WHERE` conditions

## How to Run

1. Install PostgreSQL and open a client such as `psql` or pgAdmin.
2. Create a database:
   ```sql
   CREATE DATABASE library_management;
   ```
3. Connect to the database and run the table creation section of `Library_management_Analysis.sql`.
4. Load your data into `members`, `books` and `borrowings` in that order, so foreign keys are satisfied. For CSV files, use the pgAdmin Import/Export tool or the `COPY` command.
5. Run the validation checks, then the 20 business questions.

## Repository Structure

```
.
|-- Library_management_Analysis.sql   # Schema, validation checks and 20 business queries
|-- README.md                         # Project documentation
`-- data/                             # Optional: CSV files for members, books, borrowings
```



## Author

**Amit Mohan Srivastav**
 [LinkedIn](https://www.linkedin.com/in/amit-mohan-srivastav/) | [Portfolio](https://amit-mohan-srivastav.lovable.app/#home)
## Source
SkillCourse ( DAMC Sql Projects)
