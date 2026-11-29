-- =====================================================================
-- SAMPLE PROJECT 3: Cleaning a Messy Dataset with SQL (cleaning)
-- Run project3_01_raw_data.sql first, then Write Changes.
-- Run each STEP in order. Highlight one statement and press Ctrl+E.
-- Assumption: dates written as 05/01/2026 mean DD/MM/YYYY.
-- =====================================================================

-- ---------------------------------------------------------------------
-- STEP 1: PROFILE THE PROBLEMS (look before you clean)
-- ---------------------------------------------------------------------

-- 1a. How many different spellings of each city?
SELECT city, COUNT(*) AS rows_found
FROM raw_sales
GROUP BY city
ORDER BY city;

-- 1b. How many different spellings of each status?
SELECT status, COUNT(*) AS rows_found
FROM raw_sales
GROUP BY status
ORDER BY status;

-- 1c. Missing values per column
SELECT SUM(email  IS NULL) AS missing_email,
       SUM(phone  IS NULL) AS missing_phone,
       SUM(amount IS NULL) AS missing_amount
FROM raw_sales;

-- 1d. Which date formats are present?
SELECT CASE
           WHEN order_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' THEN 'YYYY-MM-DD'
           WHEN order_date GLOB '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]' THEN 'DD/MM/YYYY'
           WHEN order_date GLOB '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]' THEN 'DD-Mon-YYYY'
           ELSE 'UNRECOGNISED'
       END AS date_format,
       COUNT(*) AS rows_found
FROM raw_sales
GROUP BY date_format;

-- ---------------------------------------------------------------------
-- STEP 2: STANDARDISE EVERY COLUMN INTO A STAGING TABLE
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_sales;

CREATE TABLE stg_sales AS
WITH step AS (
    SELECT raw_id,
           TRIM(REPLACE(customer_name, '  ', ' '))                    AS customer_name,
           LOWER(TRIM(email))                                          AS email,
           REPLACE(REPLACE(REPLACE(phone, ' ', ''), '-', ''), '+', '') AS phone_digits,
           LOWER(TRIM(city))                                           AS city_key,
           TRIM(order_date)                                            AS d,
           CAST(REPLACE(REPLACE(REPLACE(UPPER(TRIM(amount)), 'RM', ''), ',', ''), ' ', '')
                AS REAL)                                               AS amount,
           LOWER(TRIM(status))                                         AS status_key
    FROM raw_sales
)
SELECT raw_id,
       customer_name,
       email,
       -- phone: digits only, always in 60xxxxxxxxx form
       CASE
           WHEN phone_digits IS NULL THEN NULL
           WHEN phone_digits LIKE '0%'  AND LENGTH(phone_digits) BETWEEN 10 AND 11
                THEN '6' || phone_digits
           WHEN phone_digits LIKE '60%' AND LENGTH(phone_digits) BETWEEN 11 AND 12
                THEN phone_digits
           ELSE NULL
       END AS phone,
       -- city: one standard spelling per city
       CASE
           WHEN city_key IN ('jb', 'johor bahru', 'johor baru')   THEN 'Johor Bahru'
           WHEN city_key IN ('kl', 'kuala lumpur')                THEN 'Kuala Lumpur'
           WHEN city_key IN ('penang', 'pulau pinang')            THEN 'Penang'
           WHEN city_key = 'melaka'                               THEN 'Melaka'
           WHEN city_key = 'ipoh'                                 THEN 'Ipoh'
           ELSE NULL
       END AS city,
       -- date: convert all three formats to YYYY-MM-DD
       CASE
           WHEN d GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' THEN d
           WHEN d GLOB '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                THEN substr(d, 7, 4) || '-' || substr(d, 4, 2) || '-' || substr(d, 1, 2)
           WHEN d GLOB '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                THEN substr(d, 8, 4) || '-' ||
                     printf('%02d', (instr('janfebmaraprmayjunjulaugsepoctnovdec',
                                           lower(substr(d, 4, 3))) + 2) / 3) || '-' ||
                     substr(d, 1, 2)
           ELSE NULL
       END AS order_date,
       amount,
       -- status: three standard values
       CASE
           WHEN status_key IN ('completed', 'done') THEN 'Completed'
           WHEN status_key = 'cancelled'            THEN 'Cancelled'
           WHEN status_key = 'pending'              THEN 'Pending'
           ELSE NULL
       END AS status
FROM step;

-- ---------------------------------------------------------------------
-- STEP 3: FLAG BAD ROWS (and say why)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_flagged;

CREATE TABLE stg_flagged AS
SELECT *,
       CASE
           WHEN email IS NULL                          THEN 'missing email'
           WHEN email NOT LIKE '%_@_%._%'              THEN 'invalid email'
           WHEN order_date IS NULL
                OR date(order_date) IS NULL            THEN 'invalid date'
           WHEN amount IS NULL                         THEN 'missing amount'
           WHEN amount <= 0                            THEN 'non-positive amount'
           WHEN status IS NULL                         THEN 'unknown status'
           WHEN city IS NULL                           THEN 'unknown city'
       END AS reject_reason
FROM stg_sales;

-- ---------------------------------------------------------------------
-- STEP 4: REMOVE DUPLICATES AND BUILD THE CLEAN TABLE
-- A duplicate = same customer email + same date + same amount.
-- We keep the first row (lowest raw_id) and reject the others.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS ranked_sales;

CREATE TABLE ranked_sales AS
SELECT *,
       ROW_NUMBER() OVER (PARTITION BY email, order_date, amount
                          ORDER BY raw_id) AS rn
FROM stg_flagged
WHERE reject_reason IS NULL;

DROP TABLE IF EXISTS clean_sales;

CREATE TABLE clean_sales AS
SELECT raw_id, customer_name, email, phone, city, order_date, amount, status
FROM ranked_sales
WHERE rn = 1;

DROP TABLE IF EXISTS rejected_rows;

CREATE TABLE rejected_rows AS
SELECT raw_id, reject_reason FROM stg_flagged WHERE reject_reason IS NOT NULL
UNION ALL
SELECT raw_id, 'duplicate' FROM ranked_sales WHERE rn > 1;

-- ---------------------------------------------------------------------
-- STEP 5: CHECK THE RESULT
-- ---------------------------------------------------------------------

-- 5a. Rows before and after
SELECT (SELECT COUNT(*) FROM raw_sales)     AS raw_rows,
       (SELECT COUNT(*) FROM clean_sales)   AS clean_rows,
       (SELECT COUNT(*) FROM rejected_rows) AS rejected_rows;

-- 5b. Why rows were rejected
SELECT reject_reason, COUNT(*) AS rows_found
FROM rejected_rows
GROUP BY reject_reason
ORDER BY rows_found DESC;

-- 5c. The rejected rows next to their original raw values
SELECT r.raw_id, r.reject_reason, s.customer_name, s.email, s.order_date, s.amount
FROM rejected_rows r
JOIN raw_sales s ON s.raw_id = r.raw_id
ORDER BY r.raw_id;

-- 5d. Look at the clean table
SELECT * FROM clean_sales ORDER BY order_date;

-- ---------------------------------------------------------------------
-- STEP 6: A REPORT THAT WAS NOT POSSIBLE BEFORE CLEANING
-- ---------------------------------------------------------------------

-- 6a. Completed revenue by city (raw data would split JB / johor baru / ...)
SELECT city,
       COUNT(*)              AS orders,
       ROUND(SUM(amount), 2) AS revenue
FROM clean_sales
WHERE status = 'Completed'
GROUP BY city
ORDER BY revenue DESC;

-- 6b. Completed revenue by month
SELECT substr(order_date, 1, 7) AS month,
       COUNT(*)                 AS orders,
       ROUND(SUM(amount), 2)    AS revenue
FROM clean_sales
WHERE status = 'Completed'
GROUP BY substr(order_date, 1, 7)
ORDER BY month;

-- 6c. Unique customers (counted by email)
SELECT COUNT(DISTINCT email) AS unique_customers FROM clean_sales;
