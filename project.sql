-- 1. COPY OF THE TABLE
CREATE TABLE superstore_clean_staging
LIKE superstore_clean;

-- 2. INSERTING VALUES
INSERT superstore_clean_staging
SELECT *
FROM superstore_clean;

-- 3. Check the data
SELECT * FROM superstore_clean_staging LIMIT 10;

-------------------------------------------------------------------
--------- CHECK THE DATA QUALITY AND TAKE APPROPRIATE STEPS -------
-------------------------------------------------------------------

-- 1. Check total rows 
SELECT COUNT(*) AS total_rows FROM superstore_clean_staging;

-- 2. First Lets check the duplicates

-- We already have id's column in the table; uniqueness to see Duplicate
-- We could use CTE (Common Table Exressions) if there would no ID's

-- The process to create id's
-- SELECT *,
-- ROW_NUMBER() OVER(
-- PARTITION BY order_id, `order_date`, `ship_date`, ship_mode, customer_id, customer_name, 
-- 	segment, country, city, state, postal_code, region, product_id, category, sub_category, product_name, sales, quantity, discount, profit) AS row_num
-- FROM superstore_clean_staging;

-- Now we need to find row_num where it is 2 or greater than 2
-- For duplicates
-- We will use the CTE for this

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'superstore'
  AND TABLE_NAME = 'superstore_clean_staging';


WITH duplicate_CTE AS
(
SELECT *,
ROW_NUMBER() OVER( PARTITION BY Order_ID,Order_Date,Ship_Date,Ship_Mode,Customer_ID,Customer_Name,
Segment,Country,City,State,Postal_Code,Region,Product_ID,Category,Sub_Category,Product_Name,Sales,Quantity,Discount,Profit) As row_num
FROM superstore_clean_staging)

SELECT *
FROM duplicate_CTE
WHERE row_num >= 2;

-- Confirmed these are the duplicates

-- We can't perform any update on CTE directly
-- DELETE is like an update

WITH duplicate_CTE AS
(
SELECT *,
ROW_NUMBER() OVER( PARTITION BY Order_ID,Order_Date,Ship_Date,Ship_Mode,Customer_ID,Customer_Name,
Segment,Country,City,State,Postal_Code,Region,Product_ID,Category,Sub_Category,Product_Name,Sales,Quantity,Discount,Profit) As row_num
FROM superstore_clean_staging)

DELETE
FROM duplicate_CTE
WHERE row_num > 1;

-- To delete the duplicates we need to create a new table
-- The process is simple use 'Create Statement'

CREATE TABLE `superstore_clean_staging1` (
  `row_id` int DEFAULT NULL,
  `order_id` varchar(25) DEFAULT NULL,
  `order_date` date DEFAULT NULL,
  `ship_date` date DEFAULT NULL,
  `ship_mode` varchar(50) DEFAULT NULL,
  `customer_id` varchar(25) DEFAULT NULL,
  `customer_name` varchar(100) DEFAULT NULL,
  `segment` varchar(50) DEFAULT NULL,
  `country` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `state` varchar(50) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `region` varchar(50) DEFAULT NULL,
  `product_id` varchar(25) DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `sub_category` varchar(50) DEFAULT NULL,
  `product_name` varchar(255) DEFAULT NULL,
  `sales` decimal(10,2) DEFAULT NULL,
  `quantity` int DEFAULT NULL,
  `discount` decimal(4,2) DEFAULT NULL,
  `profit` decimal(10,2) DEFAULT NULL,
  `row_num` INT 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Check the empty table
SELECT *
FROM superstore_clean_staging1;

-- Now load the data
INSERT INTO superstore_clean_staging1
SELECT *,
ROW_NUMBER() OVER( PARTITION BY Order_ID,Order_Date,Ship_Date,Ship_Mode,Customer_ID,Customer_Name,
Segment,Country,City,State,Postal_Code,Region,Product_ID,Category,Sub_Category,Product_Name,Sales,Quantity,Discount,Profit) As row_num
FROM superstore_clean_staging;

SELECT *
FROM superstore_clean_staging1
WHERE row_num >= 2;

-- Delete the duplicates
DELETE 
FROM superstore_clean_staging1
WHERE row_num > 1;

-- Check for duplicates based on order_id
SELECT order_id, product_id, COUNT(*) AS count_duplicates
FROM superstore_clean
GROUP BY order_id, product_id
HAVING count_duplicates > 1;

-- Confirm that duplicates has been removed
SELECT *
FROM superstore_clean_staging1
WHERE row_num > 1;

-- Check the data
SELECT *
FROM superstore_clean_staging1;

-- 3. Standardizing the data

-- Check if there are any white spaces before adn after the values
SELECT customer_name
FROM superstore_clean_staging1
WHERE customer_name != TRIM(customer_name);

-- Check all the relevant columns at once for white space issues    
SELECT
    SUM(customer_name != TRIM(customer_name)) AS customer_name_issues,
    SUM(city != TRIM(city)) AS city_issues,
    SUM(state != TRIM(state)) AS state_issues,
    SUM(product_name != TRIM(product_name)) AS product_name_issues,
    SUM(category != TRIM(category)) AS category_issues,
    SUM(`sub_category` != TRIM(`sub_category`)) AS sub_category_issues
FROM superstore_clean_staging1;

-- Remove the white spaces
UPDATE superstore_clean_staging1
SET
    customer_name = TRIM(customer_name),
    city = TRIM(city),
    state = TRIM(state),
    product_name = TRIM(product_name),
    category = TRIM(category),
    `sub_category` = TRIM(`sub_category`)
WHERE
    customer_name != TRIM(customer_name)
    OR city != TRIM(city)
    OR state != TRIM(state)
    OR product_name != TRIM(product_name)
    OR category != TRIM(category)
    OR `sub_category` != TRIM(`sub_category`);
    
SELECT LENGTH(city), LENGTH(TRIM(city))
FROM superstore_clean_staging1
WHERE city != TRIM(city)
LIMIT 5;

SELECT DISTINCT
  CONCAT('→', city, '←') AS raw_city,
  CONCAT('→', TRIM(city), '←') AS trimmed_city
FROM superstore_clean_staging1
WHERE city != TRIM(city);

SELECT city, HEX(city)
FROM superstore_clean_staging1
WHERE city != TRIM(city)
LIMIT 10;

SELECT city
FROM superstore_clean_staging1
WHERE city != TRIM(city);


SELECT DISTINCT city
FROM superstore_clean_staging1
WHERE city != TRIM(city);

SELECT DISTINCT city, TRIM(city)
FROM superstore_clean_staging1;


-- Check the data again
SELECT *
FROM superstore_clean_staging1;

-- Check other issues like spellings, different names for the same company etc.

SELECT distinct segment
FROM superstore_clean_staging1
ORDER BY 1;

SELECT distinct product_name
FROM superstore_clean_staging1
ORDER BY 1;

-- Check postal codes that may have been incorrectly converted to numbers
SELECT DISTINCT postal_code
FROM superstore_clean_staging1
ORDER BY postal_code;

-- This tells you the actual data type assigned to the column
SHOW COLUMNS FROM superstore_clean_staging1
WHERE Field = 'postal_code';

-- This returns all postal codes that are NOT fully numeric (contain letters or symbols)
SELECT DISTINCT postal_code
FROM superstore_clean_staging1
WHERE postal_code REGEXP '[^0-9]';

-- Find postal codes with fewer than 5 characters
SELECT DISTINCT postal_code
FROM superstore_clean_staging1
WHERE LENGTH(postal_code) < 4;





-- Everything looks fine untill now, lets move forward.
 
-- 3. Check for NULL or missing values in important columns

SELECT country, city, quantity, discount, profit
FROM superstore_clean_staging1
WHERE country is NULL
AND city is NULL
AND quantity is NULL
AND discount is NULL
AND profit is NULL;

-- TO calculate the NULL and empty values
SELECT
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS missing_order_id,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS missing_order_date,
    SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END) AS missing_sales,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS missing_quantity,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END) AS missing_profit
FROM superstore_clean_staging;

-- Check for NULL values in date columns
SELECT COUNT(*) AS null_order_dates
FROM superstore_clean_staging1
WHERE order_date IS NULL;

SELECT COUNT(*) AS null_ship_dates
FROM superstore_clean_staging1
WHERE ship_date IS NULL;



-- 4. Remove the unnecessary columns

-- Drop the row_num column, we don't need it

ALTER TABLE superstore_clean_staging1
DROP COLUMN row_num;

-- Check the columns 
SELECT *
FROM superstore_clean_staging1
ORDER BY 1;



-- 5. Check for outliers or invalid values

-- Negative quatities
SELECT COUNT(*) AS negative_quantity_count
FROM superstore_clean_staging1
WHERE quantity < 0;

-- Negative sales
SELECT COUNT(*) AS negative_sales_count
FROM superstore_clean_staging1
WHERE sales < 0;

-- Discount outside 0-1 range?
SELECT COUNT(*) AS invalid_discount_count
FROM superstore_clean_staging1
WHERE discount < 0 OR discount > 1;

-- 6. Check date ranges
SELECT MIN(order_date) AS earliest_order, MAX(order_date) AS latest_order FROM superstore_clean_staging1;

-- 7. Final Summary of the table
SELECT 
  COUNT(*) AS total_rows,
  COUNT(DISTINCT order_id) AS unique_orders,
  COUNT(DISTINCT customer_id) AS unique_customers,
  COUNT(DISTINCT product_id) AS unique_products
FROM superstore_clean_staging1;

-- 8. Create a final table
CREATE TABLE superstore_clean_final AS
SELECT *
FROM superstore_clean_staging1;
