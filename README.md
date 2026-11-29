# SQL Data Cleaning: Messy Sales Export

A sample project showing how I turn a messy data export into a clean, reliable table using only SQL. The raw data has the kinds of problems real exports have: inconsistent spellings, mixed date formats, duplicates, and missing values. Every removed row is kept in a rejects table with the reason, so nothing disappears silently. All data is fake and made up for demonstration.

**Skills shown:** data profiling, text cleaning (`TRIM`, `LOWER`, `REPLACE`), `CASE` standardisation, date parsing across formats, type conversion, validation rules, de-duplication with `ROW_NUMBER()`, CTEs, and before and after reporting.

## The raw data

`raw_sales` has 22 rows with these problems:

| Problem | Example |
|---|---|
| City spelled many ways | `JB`, `johor baru`, `Johor Bahru`, `Melaka ` (trailing space) |
| Status spelled many ways | `Completed`, `COMPLETED `, `Done`, `completed` |
| Three date formats | `2026-01-05`, `05/01/2026`, `28-Mar-2026` |
| Amounts stored as text | `RM 1,200.50`, `1,050.00`, `89.9` |
| Extra spaces and mixed case | `' siti.n@example.com '`, `AISYAH.R@EXAMPLE.COM` |
| Phone numbers in different styles | `012-345 6789`, `+60123456789`, `60172345678` |
| Duplicate orders | Same customer, same date, same amount |
| Missing and invalid values | Missing email, missing amount, `not-an-email`, date `N/A`, negative amount |

## What the cleaning script does

| Step | What happens |
|---|---|
| 1. Profile | Count the spellings, formats and missing values before changing anything |
| 2. Standardise | Trim and lowercase emails, convert phones to `60xxxxxxxxx`, map city and status to one standard spelling, convert all three date formats to `YYYY-MM-DD`, turn `RM 1,200.50` into the number 1200.5 |
| 3. Flag | Mark bad rows with a reason: missing email, invalid email, invalid date, missing amount, non-positive amount, unknown status, unknown city |
| 4. De-duplicate | Rows with the same email, date and amount count as duplicates. Keep the first and reject the rest |
| 5. Check | Compare row counts, list reject reasons, and view each rejected row next to its original values |
| 6. Report | Revenue by city and by month, plus unique customers |

## Results

| | Rows |
|---|---|
| Raw rows | 22 |
| Clean rows | 15 |
| Rejected rows | 7 |

Rejected rows by reason: 2 duplicates, 1 missing email, 1 invalid email, 1 missing amount, 1 non-positive amount, 1 invalid date.

A missing phone number does not reject a row, because the phone is not needed for the sales report.

Why cleaning matters: before cleaning, completed revenue for Johor Bahru would be split across `JB`, `johor baru` and `Johor Bahru`. After cleaning it is one total.

## Screenshots

RESULTS OF MESSY CITIES

<img width="215" height="351" alt="image" src="https://github.com/user-attachments/assets/279298fb-c0f8-493e-80f6-e3d90199f4f0" />

RESULTS OF ROWS BEFORE AND AFTER

<img width="250" height="57" alt="image" src="https://github.com/user-attachments/assets/e6eddfc4-c21c-4687-b06f-337a9a8abf80" />

RESULTS OF REJECTION REASONS

<img width="261" height="194" alt="image" src="https://github.com/user-attachments/assets/9b3b1d2a-393b-40db-97af-0ce73603df29" />

RESULTS OF REVENUE BY CITY

<img width="233" height="163" alt="image" src="https://github.com/user-attachments/assets/d0df3ea3-419c-4735-a1d8-917faaf05e6a" />

## How to run

1. Open DB Browser for SQLite (or another SQLite client) and create a new database.
2. Run `project3_01_raw_data.sql`, then click **Write Changes**. This builds the messy data and can be re-run safely.
3. Open `project3_02_cleaning.sql` and run it step by step. Highlight one statement at a time and press **Ctrl+E**.
4. Run Step 2 to Step 4 in order, because each step builds on the one before.

## Assumptions

- Dates written as `05/01/2026` are read as DD/MM/YYYY (day first).
- A duplicate means the same email, the same order date and the same amount.
- The name from the first row of a duplicate group is kept.
- Customers are identified by email address.

## Limitations

- Names are trimmed but not converted to proper case, which is awkward in SQLite without custom functions.
- Written and tested for SQLite. In MySQL or PostgreSQL, functions such as `printf`, `instr`, `GLOB` and the `SUM(column IS NULL)` check would need small changes.

## Author

Nur Muunawwarah | Computer Engineering graduate with database engineering internship experience
| nurmunawwarah1@gmail.com
