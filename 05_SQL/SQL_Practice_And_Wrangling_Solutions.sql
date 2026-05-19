-- =====================================================================
-- SQL Practice + Data Wrangling Project — reference solutions
-- Tested on MySQL 8.x. Run sections independently.
--
-- Part 1 - extensions to practice_example2.sql (CRUD + transactions)
-- Part 2 - full data-wrangling pipeline that mirrors the
--          "Significant Earthquakes 1965-2016" project described in
--          045_1st February_Files__MY DATA WRANGLING PROJECT WITH SQL.pdf
-- =====================================================================


-- =====================================================================
-- PART 1 — customer_details schema (extends practice_example2.sql)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS customer_details;
USE customer_details;

DROP TABLE IF EXISTS customer;
CREATE TABLE customer (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    Age           INT,
    Gender        VARCHAR(6),
    location      VARCHAR(50)
);

INSERT INTO customer VALUES
    (1, 'Vishal', 25, 'Male',   'Bangalore'),
    (2, 'Karan',  28, 'Male',   'Mysore'),
    (3, 'Avni',   24, 'Female', 'Kolkata'),
    (4, 'Pooja',  30, 'Female', 'Pune'),
    (5, 'Arjun',  35, 'Male',   'Delhi'),
    (6, 'Sneha',  22, 'Female', 'Mumbai');

-- 1. simple SELECTs
SELECT * FROM customer;
SELECT customer_name, Age FROM customer WHERE Gender = 'Female';
SELECT * FROM customer WHERE Age BETWEEN 25 AND 30;
SELECT * FROM customer WHERE location LIKE 'M%';            -- starts with M
SELECT * FROM customer ORDER BY Age DESC;

-- 2. aggregations
SELECT Gender,   COUNT(*) AS cnt, AVG(Age) AS avg_age FROM customer GROUP BY Gender;
SELECT location, COUNT(*) AS cnt FROM customer GROUP BY location HAVING COUNT(*) >= 1;

-- 3. UPDATE / DELETE (as in the original file)
UPDATE customer SET customer_name = 'Priya' WHERE customer_name = 'Avni';

-- 4. transaction semantics
SET autocommit = 0;
START TRANSACTION;
    DELETE FROM customer WHERE customer_name = 'Vishal';
    SELECT * FROM customer;   -- Vishal is gone in this transaction
ROLLBACK;                     -- restores Vishal
SELECT * FROM customer;
SET autocommit = 1;

-- 5. add a second table and JOIN it
CREATE TABLE orders (
    order_id    INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    product     VARCHAR(50),
    amount      DECIMAL(10,2),
    order_date  DATE,
    CONSTRAINT fk_cust FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);
INSERT INTO orders (customer_id, product, amount, order_date) VALUES
    (1, 'Laptop',  65000.00, '2024-01-15'),
    (1, 'Mouse',     899.00, '2024-02-01'),
    (3, 'Phone',   42000.00, '2024-02-12'),
    (4, 'Headset',  2300.00, '2024-02-20'),
    (5, 'Laptop',  72000.00, '2024-03-01'),
    (5, 'Monitor', 18500.00, '2024-03-04');

-- INNER JOIN — customers with at least one order
SELECT c.customer_id, c.customer_name, o.product, o.amount
FROM   customer c
JOIN   orders   o ON o.customer_id = c.customer_id
ORDER BY c.customer_id, o.order_id;

-- LEFT JOIN — also include customers with zero orders
SELECT c.customer_name, COALESCE(SUM(o.amount), 0) AS total_spent
FROM   customer c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 6. window function — rank customers by total spend
SELECT customer_name,
       total_spent,
       DENSE_RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM (
    SELECT c.customer_name, COALESCE(SUM(o.amount), 0) AS total_spent
    FROM   customer c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name
) t;

-- 7. CTE to find big-ticket buyers
WITH big_orders AS (
    SELECT customer_id, amount
    FROM   orders
    WHERE  amount > 10000
)
SELECT c.customer_name, COUNT(*) AS big_purchases, SUM(amount) AS big_spend
FROM   big_orders b
JOIN   customer  c USING (customer_id)
GROUP BY c.customer_id, c.customer_name;


-- =====================================================================
-- PART 2 — Earthquake data-wrangling project
-- Source: 045_1st February_Files__MY DATA WRANGLING PROJECT WITH SQL.pdf
-- Dataset (Kaggle): "Significant Earthquakes, 1965-2016", ~23 k rows.
-- After loading the CSV into a fresh schema via the MySQL import wizard
-- you typically end up with everything stored as TEXT — this script
-- cleans the table end-to-end.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS datacleaning;
USE datacleaning;

-- ---------- 0. minimal table definition for reference ----------
-- (The import wizard creates this for you. Re-shown so the script is
--  self-contained; columns mirror the Kaggle CSV.)
-- DROP TABLE IF EXISTS earthquakes;
-- CREATE TABLE earthquakes (
--     Date TEXT, Time TEXT, Latitude TEXT, Longitude TEXT, Type TEXT,
--     Depth TEXT, Depth_Error TEXT, Depth_Seismic_Stations TEXT,
--     Magnitude TEXT, Magnitude_Type TEXT, Magnitude_Error TEXT,
--     Magnitude_Seismic_Stations TEXT, Azimuthal_Gap TEXT,
--     Horizontal_Distance TEXT, Horizontal_Error TEXT, Root_Mean_Square TEXT,
--     ID TEXT, Source TEXT, Location_Source TEXT,
--     Magnitude_Source TEXT, Status TEXT
-- );


-- ---------- 1. Data Discovery ----------
SELECT * FROM earthquakes LIMIT 5;
DESCRIBE earthquakes;             -- everything TEXT after raw import


-- ---------- 2. Inspect length of Date / Time strings ----------
-- Most rows are length 10 ("01/02/1965"); a few rows show 24 because
-- they were stored as ISO datetimes like "1975-02-23T02:58:41.000Z".
SELECT LENGTH(Date) AS len, COUNT(*) AS n
FROM earthquakes
GROUP BY LENGTH(Date)
ORDER BY len;

SELECT LENGTH(Time) AS len, COUNT(*) AS n
FROM earthquakes
GROUP BY LENGTH(Time)
ORDER BY len;


-- ---------- 3. Fix the three "ISO-format" outliers ----------
-- For Date: keep just the YYYY-MM-DD part.
-- For Time: keep just the HH:MM:SS part.
UPDATE earthquakes
SET Date = LEFT(Date, 10)
WHERE LENGTH(Date) = 24;

UPDATE earthquakes
SET Time = SUBSTR(Time, 12, 8)
WHERE LENGTH(Time) = 24;


-- ---------- 4. Standardize Date into a real DATE column ----------
ALTER TABLE earthquakes ADD COLUMN Date2 DATE;

-- First attempt with %d/%m/%Y — most rows convert, three NULL out:
UPDATE earthquakes
SET Date2 = STR_TO_DATE(Date, '%d/%m/%Y');

-- Inspect the offenders:
SELECT Date FROM earthquakes WHERE Date2 IS NULL;

-- Three rows were stored using "-" separators. Normalize them:
UPDATE earthquakes
SET Date = REPLACE(Date, '-', '/')
WHERE Date2 IS NULL;

-- Re-parse those rows; the rest are already correct.
UPDATE earthquakes
SET Date2 = STR_TO_DATE(Date, '%d/%m/%Y')
WHERE Date2 IS NULL;

-- Sanity check
SELECT COUNT(*) AS still_null FROM earthquakes WHERE Date2 IS NULL;


-- ---------- 5. Standardize Time into a real TIME column ----------
ALTER TABLE earthquakes ADD COLUMN Time2 TIME;
UPDATE earthquakes
SET Time2 = CAST(Time AS TIME);

SELECT COUNT(*) AS bad_times FROM earthquakes WHERE Time2 IS NULL;


-- ---------- 6. Replace blanks in numeric-looking text columns ----------
-- Anywhere a numeric measurement is missing, the import stored an empty
-- string. Convert those to 0 (matches the PDF's choice) so we can re-type.
UPDATE earthquakes SET Depth                       = '0' WHERE Depth                       = '';
UPDATE earthquakes SET Depth_Error                 = '0' WHERE Depth_Error                 = '';
UPDATE earthquakes SET Depth_Seismic_Stations      = '0' WHERE Depth_Seismic_Stations      = '';
UPDATE earthquakes SET Magnitude                   = '0' WHERE Magnitude                   = '';
UPDATE earthquakes SET Magnitude_Error             = '0' WHERE Magnitude_Error             = '';
UPDATE earthquakes SET Magnitude_Seismic_Stations  = '0' WHERE Magnitude_Seismic_Stations  = '';
UPDATE earthquakes SET Azimuthal_Gap               = '0' WHERE Azimuthal_Gap               = '';
UPDATE earthquakes SET Horizontal_Distance         = '0' WHERE Horizontal_Distance         = '';
UPDATE earthquakes SET Horizontal_Error            = '0' WHERE Horizontal_Error            = '';
UPDATE earthquakes SET Root_Mean_Square            = '0' WHERE Root_Mean_Square            = '';


-- ---------- 7. Convert TEXT-numeric columns to DOUBLE ----------
ALTER TABLE earthquakes
    MODIFY COLUMN Latitude                    DOUBLE,
    MODIFY COLUMN Longitude                   DOUBLE,
    MODIFY COLUMN Depth                       DOUBLE,
    MODIFY COLUMN Depth_Error                 DOUBLE,
    MODIFY COLUMN Depth_Seismic_Stations      DOUBLE,
    MODIFY COLUMN Magnitude                   DOUBLE,
    MODIFY COLUMN Magnitude_Error             DOUBLE,
    MODIFY COLUMN Magnitude_Seismic_Stations  DOUBLE,
    MODIFY COLUMN Azimuthal_Gap               DOUBLE,
    MODIFY COLUMN Horizontal_Distance         DOUBLE,
    MODIFY COLUMN Horizontal_Error            DOUBLE,
    MODIFY COLUMN Root_Mean_Square            DOUBLE;


-- ---------- 8. Duplicate check using CTE + ROW_NUMBER ----------
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY Date2, Time2, Latitude, Longitude, Magnitude
               ORDER BY ID
           ) AS rn
    FROM earthquakes
)
SELECT COUNT(*) AS duplicate_rows FROM ranked WHERE rn > 1;
-- If > 0 you would: DELETE e FROM earthquakes e JOIN ranked r ON e.ID = r.ID WHERE r.rn > 1;


-- ---------- 9. Derived columns from Date2 ----------
ALTER TABLE earthquakes
    ADD COLUMN yr   INT,
    ADD COLUMN mth  INT,
    ADD COLUMN dy   INT,
    ADD COLUMN wk   INT,
    ADD COLUMN dow  VARCHAR(10),
    ADD COLUMN mthname VARCHAR(10);

UPDATE earthquakes
SET yr      = EXTRACT(YEAR    FROM Date2),
    mth     = EXTRACT(MONTH   FROM Date2),
    dy      = EXTRACT(DAY     FROM Date2),
    wk      = EXTRACT(WEEK    FROM Date2),
    dow     = DAYNAME(Date2),
    mthname = MONTHNAME(Date2);


-- ---------- 10. Outlier check ----------
-- The dataset declares "earthquakes, magnitude >= 5.5, 1965-2016".
SELECT COUNT(*) AS bad_magnitude FROM earthquakes WHERE Magnitude < 5.5;
SELECT COUNT(*) AS bad_year      FROM earthquakes WHERE yr NOT BETWEEN 1965 AND 2016;


-- ---------- 11. Drop the raw TEXT columns we no longer need ----------
ALTER TABLE earthquakes
    DROP COLUMN Date,
    DROP COLUMN Time;


-- ---------- 12. Sample analytical queries on the cleaned table ----------
-- Top 10 strongest earthquakes
SELECT Date2, Time2, Latitude, Longitude, Magnitude, Depth
FROM   earthquakes
ORDER BY Magnitude DESC
LIMIT 10;

-- Earthquakes per year
SELECT yr, COUNT(*) AS quakes, AVG(Magnitude) AS avg_mag
FROM   earthquakes
GROUP  BY yr
ORDER  BY yr;

-- Day-of-week distribution
SELECT dow, COUNT(*) AS cnt
FROM   earthquakes
GROUP  BY dow
ORDER  BY FIELD(dow,'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');

-- 5-year moving average of magnitudes
SELECT yr,
       AVG(Magnitude) AS yearly_avg,
       AVG(AVG(Magnitude)) OVER (
           ORDER BY yr ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
       ) AS five_year_avg
FROM   earthquakes
GROUP  BY yr
ORDER  BY yr;
