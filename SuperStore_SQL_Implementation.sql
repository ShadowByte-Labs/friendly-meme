-- This file contains all the (hypothetical) SQL code used for the SuperStore project report.
-- The code is organized by its function: Staging, Cleaning, Validation, and Exploration.

-- ---
-- 4.1. SQL Implementation: Data Staging and Cleaning
-- ---

-- 4.1.1. Table Creation Schema
-- This query creates the main table in SQLite to hold the raw data.
CREATE TABLE SuperStore (
    Row_ID INTEGER PRIMARY KEY,
    Order_ID TEXT,
    Order_Date TEXT,      -- Kept as TEXT for initial load, to be transformed
    Ship_Date TEXT,       -- Kept as TEXT for initial load
    Ship_Mode TEXT,
    Customer_ID TEXT,
    Customer_Name TEXT,
    Segment TEXT,
    Country TEXT,
    City TEXT,
    State TEXT,
    Region TEXT,
    Product_ID TEXT,
    Category TEXT,
    Sub_Category TEXT,
    Product_Name TEXT,
    Sales REAL,          -- REAL used for floating-point currency values
    Quantity INTEGER,
    Profit REAL,
    Returns TEXT,        -- Kept as TEXT to handle '#N/A' values
    Payment_Mode TEXT,
    ind1 REAL,           -- Loaded to inspect before dropping
    ind2 REAL            -- Loaded to inspect before dropping
);

-- 4.1.2. Data Transformation and Sanitization
-- These queries clean and standardize the data in the 'SuperStore' table.

-- 1. Handling Null/Invalid Values ('Returns' Column)
-- Convert '#N/A' or NULLs in the Returns column to 0
UPDATE SuperStore
SET Returns = 0
WHERE Returns IS NULL OR Returns = '#N/A';

-- 2. Standardizing Text Fields ('Ship_Mode')
-- Standardize Ship Mode text for consistency
UPDATE SuperStore
SET Ship_Mode =
    CASE
        WHEN Ship_Mode = 'Standard' THEN 'Standard Class'
        WHEN Ship_Mode = 'Second' THEN 'Second Class'
        WHEN Ship_Mode = 'First' THEN 'First Class'
        ELSE Ship_Mode
    END
WHERE Ship_Mode IN ('Standard', 'Second', 'First');

-- 3. Cleaning Text Data ('Product_Name' & 'Customer_Name')
-- Remove leading/trailing whitespaces
UPDATE SuperStore
SET Product_Name = TRIM(Product_Name),
    Customer_Name = TRIM(Customer_Name);

-- 4. Dropping Redundant Columns
-- Drop empty columns that were 100% null
ALTER TABLE SuperStore DROP COLUMN ind1;
ALTER TABLE SuperStore DROP COLUMN ind2;

-- 4.1.3. Data Validation Queries
-- These queries are used to check data integrity after cleaning.

-- 1. Check for negative sales or quantity (should return 0)
SELECT COUNT(*) FROM SuperStore WHERE Sales <= 0 OR Quantity <= 0;

-- 2. Check for invalid date ranges
SELECT MIN(Order_Date), MAX(Order_Date) FROM SuperStore;

-- 3. Check for invalid shipping logic (should return 0)
SELECT COUNT(*) FROM SuperStore WHERE Ship_Date < Order_Date;

-- ---
-- 4.2. SQL Implementation: Exploratory Analysis Queries
-- ---

-- 4.2.1. Regional Profitability Analysis
-- This query provides the high-level summary needed for the executive dashboard.
SELECT
    Region,
    SUM(Sales) AS Total_Sales,
    AVG(Sales) AS Average_Sales,
    SUM(Profit) AS Total_Profit,
    AVG(Profit) AS Average_Profit,
    SUM(Profit) / SUM(Sales) * 100 AS Profit_Margin,
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM
    SuperStore
GROUP BY
    Region
ORDER BY
    Total_Profit DESC;

-- 4.2.2. Top 10 Profitable Products Analysis
-- This query was run to identify the most valuable products.
SELECT
    Product_Name,
    Category,
    Sub_Category,
    SUM(Profit) AS Total_Profit,
    SUM(Sales) AS Total_Sales
FROM
    SuperStore
GROUP BY
    Product_Name, Category, Sub_Category
ORDER BY
    Total_Profit DESC
LIMIT 10;