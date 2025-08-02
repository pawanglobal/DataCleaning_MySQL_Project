# Superstore Data Cleaning Project

## Overview
This project focuses on cleaning and preparing a Superstore dataset using MySQL to ensure accurate analysis and reliable business insights. The dataset contains sales, customer, and product information, which is processed to remove duplicates, standardize data, handle missing values, and check for outliers. The project includes SQL scripts for schema creation, table creation, data ingestion, and comprehensive data cleaning steps.

## Project Structure
The project consists of the following SQL files:
- `schema.sql`: Creates the `superstore` database.
- `create_table.sql`: Defines the `superstore_clean` table structure.
- `data_inject.sql`: Imports data from a source table (`samplesuperstore`) into `superstore_clean` with appropriate data type conversions.
- `project.sql`: Performs data cleaning operations, including duplicate removal, whitespace trimming, null value checks, outlier detection, and final table creation.

## Dataset Description
The dataset includes the following columns:
- `row_id`: Unique identifier for each row
- `order_id`: Order identifier
- `order_date`: Date of the order
- `ship_date`: Date of shipment
- `ship_mode`: Shipping mode (e.g., Second Class, Standard Class)
- `customer_id`: Customer identifier
- `customer_name`: Customer name
- `segment`: Customer segment (e.g., Consumer, Corporate)
- `country`: Country of the customer
- `city`: City of the customer
- `state`: State of the customer
- `postal_code`: Postal code
- `region`: Region (e.g., South, West)
- `product_id`: Product identifier
- `category`: Product category (e.g., Furniture, Office Supplies)
- `sub_category`: Product sub-category (e.g., Bookcases, Labels)
- `product_name`: Product name
- `sales`: Sales amount
- `quantity`: Quantity ordered
- `discount`: Discount applied
- `profit`: Profit amount

## Data Cleaning Steps
The cleaning process, detailed in `project.sql`, includes:
1. **Table Creation and Data Copy**:
   - A staging table (`superstore_clean_staging`) is created as a copy of `superstore_clean`.
   - Data is inserted into the staging table for processing.
2. **Duplicate Removal**:
   - Duplicates are identified using a Common Table Expression (CTE) with `ROW_NUMBER()` based on all relevant columns.
   - A new table (`superstore_clean_staging1`) is created to store deduplicated data.
   - Duplicates are deleted based on `row_num > 1`.
3. **Whitespace Trimming**:
   - Whitespace is checked and removed from columns like `customer_name`, `city`, `state`, `product_name`, `category`, and `sub_category` using `TRIM()`.
4. **Null and Missing Value Checks**:
   - Null values are checked in critical columns (`order_id`, `order_date`, `sales`, `quantity`, `profit`).
   - No significant null issues were found in the provided dataset.
5. **Outlier Detection**:
   - Negative quantities, sales, and invalid discounts (outside 0-1 range) are checked; no issues were found.
6. **Postal Code Validation**:
   - Postal codes are verified for non-numeric characters and length; all appear valid.
7. **Date Range Verification**:
   - Order and ship date ranges are checked for consistency.
8. **Final Table Creation**:
   - The cleaned data is stored in `superstore_clean_final` after dropping the temporary `row_num` column.

## Prerequisites
- MySQL Server (version 8.0 or later) installed and running.
- Access to a MySQL client (e.g., MySQL Workbench, command-line client).
- The source dataset (`samplesuperstore`) in CSV format, compatible with the structure shown in the sample data. This dataset is often available on platforms like Kaggle or Tableau's sample datasets.

## Setup Instructions (We can use UI of MySQL or bash for setup)
1. **Create the Database**:
   
   ```bash
   mysql -u <username> -p < schema.sql
   ```
2. **Create the Table**:
   
   ```bash
   mysql -u <username> -p superstore < create_table.sql
   ```
3. **Load the Data**:
   - Ensure the `samplesuperstore` table exists or import the CSV data into it.
   - Run the data injection script:
     
     ```bash
     mysql -u <username> -p superstore < data_inject.sql
     ```
4. **Execute Data Cleaning**:
   
   ```bash
   mysql -u <username> -p superstore < project.sql
   ```

## Usage
After running the scripts, the `superstore_clean_final` table will contain the cleaned dataset, ready for analysis. Example queries include:
- Total sales by region:
  
  ```sql
  SELECT region, SUM(sales) AS total_sales
  FROM superstore_clean_final
  GROUP BY region;
  ```
- Profit by customer segment:
  
  ```sql
  SELECT segment, SUM(profit) AS total_profit
  FROM superstore_clean_final
  GROUP BY segment;
  ```

## Notes
- The dataset assumes US-based postal codes and does not contain non-numeric postal codes.
- The cleaning process assumes no significant data quality issues beyond duplicates and whitespace.
- If additional data quality issues arise (e.g., inconsistent spellings in `product_name`), further standardization may be needed.

## Future Improvements
- Add checks for inconsistent product names or customer names (e.g., fuzzy matching).
- Implement automated data validation scripts for new data imports.
- Create views or stored procedures for common analytical queries.

## License
This project is for educational purposes and does not include a specific license. The dataset is assumed to be publicly available or used with permission.
