-- E-COMMERCE SALES ANALYSIS 

USE ecommerce_analysis;

-- 1. DATA VALIDATION 
SELECT * FROM ecommerce_sales;
SELECT COUNT(*) FROM ecommerce_sales;

DESCRIBE ecommerce_sales;

-- 2. DATE TRANSFORMATION
SELECT Date, STR_TO_DATE(Date, '%d-%m-%Y') AS converted_date
FROM ecommerce_sales LIMIT 10; 

ALTER TABLE ecommerce_sales ADD COLUMN order_date DATE;

UPDATE ecommerce_sales SET order_date = STR_TO_DATE(Date, '%d-%m-%Y');

SELECT Date, order_date FROM ecommerce_sales LIMIT 10;

SELECT SUM(`Total Sales`) AS total_revenue FROM ecommerce_sales;

SELECT `Product Category`, SUM(`Total Sales`) AS Total_Revenue FROM
 ecommerce_sales GROUP BY `Product Category` ORDER BY Total_Revenue DESC; 

SELECT `Payment Method`, COUNT(`Order ID`) AS Total_Orders FROM ecommerce_sales GROUP BY `Payment Method`;

SELECT `Product Name`, ROUND(SUM(`Total Sales`),2) AS Total_sales FROM ecommerce_sales
 GROUP BY `Product Name` ORDER BY Total_sales DESC LIMIT 3; 

SELECT `Order Status`, COUNT(`Order ID`) AS Total_Orders FROM ecommerce_sales GROUP BY `Order Status`;

SELECT `Customer Location`, SUM(`Total Sales`) AS total_revenue FROM 
ecommerce_sales GROUP BY `Customer Location` ORDER BY total_revenue DESC LIMIT 1;

SELECT MONTH(order_date), SUM(`Total Sales`) AS Total_revenue FROM ecommerce_sales
GROUP BY MONTH(order_date) ORDER BY Total_revenue DESC;

SELECT `Customer Segment`,ROUND(AVG(`Total Sales`),2) AS Avg_order_value FROM ecommerce_sales
GROUP BY`Customer Segment` ORDER BY Avg_order_value DESC  ;

SELECT `Product Name`, SUM(`Quantity Sold`) AS total_qty_sold FROM ecommerce_sales
GROUP BY `Product Name` ORDER BY total_qty_sold DESC;

SELECT ROUND(SUM(`Total Sales`),2) AS total_revenue FROM ecommerce_sales
WHERE `Order Status` = 'Completed';

SELECT SUM(`Total Sales`) AS total_revenue FROM ecommerce_sales
WHERE `Order Status` = 'Completed' AND `Customer Gender` = 'Female';

SELECT ROUND(SUM(`Total Sales`),2) AS total_revenue FROM ecommerce_sales 
WHERE MONTH(order_date) = 1 AND YEAR(order_date) = 2024;

SELECT `Product Category`, SUM(`Total Sales`) AS total_revenue FROM ecommerce_sales
GROUP BY `Product Category` HAVING total_revenue > 15000  ;

SELECT `Product Category`, SUM(`Total Sales`) AS total_revenue FROM ecommerce_sales  
WHERE `Customer Gender` = 'Female' GROUP BY `Product Category` HAVING total_revenue > 5000;

SELECT  
		CASE 
			WHEN `Customer Age` < 25 THEN 'Young'
            WHEN `Customer Age` BETWEEN 25 AND 40 THEN 'Adult'
            ELSE 'Senior'
		END AS Age_group ,
	COUNT(*) AS Total_customers
FROM ecommerce_sales
GROUP BY 
		CASE
			WHEN `Customer Age` < 25 THEN 'Young'
            WHEN `Customer Age` BETWEEN 25 AND 40 THEN 'Adult'
            ELSE 'Senior'
		END;

WITH age_data AS (
	SELECT *,
		CASE 
			WHEN `Customer Age` < 25 THEN 'Young'
			WHEN `Customer Age` BETWEEN 25 AND 40 THEN 'Adult'
			ELSE 'Senior'
		END AS Age_group
	FROM ecommerce_sales
)

SELECT Age_group,
	COUNT(*) AS total_customers
FROM age_data
GROUP BY Age_group;

SELECT 
	CASE 
		WHEN `Total Sales` < 500 THEN 'Low Value'
        WHEN `Total Sales` BETWEEN 500 AND 1000 THEN 'Medium Value'
        ELSE 'High Value'
	END AS Total_Order,
    COUNT(*) AS Order_Value_category
FROM ecommerce_sales
GROUP BY 
	CASE 
		WHEN `Total Sales` < 500 THEN 'Low Value'
        WHEN `Total Sales` BETWEEN 500 AND 1000 THEN 'Medium Value'
        ELSE 'High Value'
	END;

WITH order_data AS (
	SELECT *,
		CASE 
			WHEN `Total Sales` < 500 THEN 'Low Value'
            WHEN `Total Sales` BETWEEN 500 AND 1000 THEN 'Medium Value'
            ELSE 'High Value'
		END AS order_value
	FROM ecommerce_sales
)
SELECT order_value,
	COUNT(*) AS Total_Orders
FROM order_data
GROUP BY order_value;

WITH completed_orders AS (
	SELECT * FROM ecommerce_sales WHERE `Order Status` = 'Completed'
)
SELECT `Product Category`,
ROUND(SUM(`Total Sales`),2) AS Total_Revenue
FROM completed_orders
GROUP BY `Product Category`;

WITH segment_revenue AS (
	SELECT `Customer Segment`,
	ROUND(SUM(`Total Sales`),2) AS Total_Revenue 
    FROM ecommerce_sales
    GROUP BY `Customer Segment`
)
SELECT `Customer Segment`, Total_Revenue
FROM segment_revenue
ORDER BY Total_Revenue
DESC LIMIT 1;

WITH payment_avg AS (
	SELECT `Payment Method`, 
    ROUND(AVG(`Total Sales`),2) AS Average_Order_Value
    FROM ecommerce_sales
    GROUP BY `Payment Method`
)
SELECT `Payment Method`, Average_Order_Value
FROM payment_avg
WHERE Average_Order_Value > 700;

SELECT `Product Name`, `Unit Price`
FROM ecommerce_sales
WHERE `Unit Price` > (SELECT AVG(`Unit Price`)
FROM ecommerce_sales);

SELECT `Order ID`, `Total Sales`
FROM ecommerce_sales
WHERE `Total Sales` > 
(SELECT  MAX(`Total Sales`)
 FROM ecommerce_sales
 WHERE `Customer Gender` = 'Female');

SELECT `Product Name`, `Total Sales`
FROM ecommerce_sales
WHERE `Total Sales` > 
(SELECT AVG(`Total Sales`) 
FROM ecommerce_sales
WHERE `Order Status` = 'Completed');

SELECT `Order ID`, `Total Sales` ,
RANK() OVER (ORDER BY `Total Sales` DESC) AS Sales_rank
FROM ecommerce_sales ;

WITH product_revenue AS (
	SELECT `Product Name`,
    SUM(`Total Sales`) AS Total_Revenue
    FROM ecommerce_sales
    GROUP BY `Product Name`
)
SELECT `Product Name`,
	ROUND(Total_Revenue,2) AS Total_Revenue,
    RANK() OVER (ORDER BY Total_Revenue DESC) AS Revenue_Rank
FROM product_revenue;

WITH location_revenue AS (
	SELECT `Customer Location`,
    SUM(`Total Sales`) AS Total_Revenue
    FROM ecommerce_sales
    GROUP BY `Customer Location`
)
SELECT `Customer Location`,
	ROUND(Total_Revenue,2) AS Total_Revenue,
    RANK() OVER (ORDER BY Total_Revenue DESC) AS Revenue_Rank
FROM location_revenue;

SELECT `Order ID`, `Total Sales`,
ROW_NUMBER() OVER (ORDER BY `Total Sales` DESC) AS Row_no
FROM ecommerce_sales;

UPDATE ecommerce_sales
SET `Product Category` = 
	CASE 
		WHEN `Product Name` = 'Lipstick' THEN 'Beauty'
        WHEN `Product Name` = 'T-Shirt' THEN 'Clothing'
        WHEN `Product Name` = 'Smartphone' THEN 'Electronics'
        WHEN `Product Name` = 'Yoga Mat' THEN 'Sports'
        WHEN `Product Name` = 'Coffee Maker' THEN 'Home & Kitchen'
		ELSE `Product Category`
	END;

SELECT `Product Name`, `Product Category`
FROM ecommerce_sales
GROUP BY `Product Name`, `Product Category`
ORDER BY `Product Name`;

SELECT `Product Category`, `Order ID`, `Total Sales`,
ROW_NUMBER() OVER(PARTITION BY `Product Category`
ORDER BY `Total Sales` DESC) AS Row_no
FROM ecommerce_sales;

SELECT `Payment Method`, `Order ID`, `Total Sales`,
ROW_NUMBER() OVER(PARTITION BY `Payment Method`
ORDER BY `Total Sales` DESC) AS Row_no
FRom ecommerce_sales; 

WITH customer_revenue AS (
	SELECT `Customer ID`, 
	SUM(`Total Sales`) AS Total_Revenue
    FROM ecommerce_sales
    WHERE `Order Status` = 'Completed'
    GROUP BY `Customer ID`
	ORDER BY Total_Revenue DESC LIMIT 3
)
SELECT `Customer ID`,
	ROUND(Total_Revenue,2) AS Total_Revenue
    FROM customer_revenue;

SELECT `Customer ID`, 
ROUND(SUM(`Total Sales`),2) AS Total_Revenue
FROM ecommerce_sales
WHERE `Order Status` = 'Completed'
GROUP BY `Customer ID`
ORDER BY Total_Revenue DESC LIMIT 3;
