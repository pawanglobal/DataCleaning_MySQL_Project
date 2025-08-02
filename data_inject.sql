INSERT INTO superstore_clean
SELECT
    CAST(`Row ID` AS UNSIGNED),
    `Order ID`,
    STR_TO_DATE(`Order Date`, '%m/%d/%Y'),
    STR_TO_DATE(`Ship Date`, '%m/%d/%Y'),
    `Ship Mode`,
    `Customer ID`,
    `Customer Name`,
    `Segment`,
    `Country`,
    `City`,
    `State`,
    `Postal Code`,
    `Region`,
    `Product ID`,
    `Category`,
    `Sub-Category`,
    `Product Name`,
    CAST(`Sales` AS DECIMAL(10,2)),
    CAST(`Quantity` AS UNSIGNED),
    CAST(`Discount` AS DECIMAL(4,2)),
    CAST(`Profit` AS DECIMAL(10,2))
FROM samplesuperstore;