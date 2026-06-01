-- create database
CREATE DATABASE coffe_shop_sales_db;
-- use database
USE coffe_shop_sales_db;

SELECT * FROM coffee_sales;
-- data cleaning
ALTER TABLE coffee_sales
CHANGE COLUMN  ï»¿transaction_id transaction_id INT PRIMARY KEY;

ALTER TABLE coffee_sales 
MODIFY COLUMN transaction_date DATE;

ALTER TABLE coffee_sales 
MODIFY COLUMN transaction_time TIME;


-- sales analysis

-- 01.calculate the total sales for each respective month

SELECT  ROUND(SUM(transaction_qty * unit_price),2) AS total_sales
FROM coffee_sales
WHERE 
MONTH(transaction_date) = 2;


-- 02. Determine the month on month increase or decrease in sales
-- difference between CM-4 to PM-3

SELECT 
MONTH(transaction_date) AS month, -- respective month
ROUND(SUM(transaction_qty * unit_price),2) AS total_sale, -- total sales of the month
SUM(transaction_qty * unit_price) - LAG(SUM(transaction_qty * unit_price),1)
OVER (ORDER BY MONTH(transaction_date)) / LAG(SUM(transaction_qty * unit_price),1)
OVER (ORDER BY MONTH(transaction_date)) * 100 AS non_increase_persent
FROM coffee_sales
WHERE 
MONTH(transaction_date) IN(1,2)
GROUP BY 
MONTH(transaction_date)
ORDER BY
MONTH(transaction_date);


SELECT  ROUND(SUM(transaction_qty * unit_price),2) AS total_sales
FROM coffee_sales
WHERE 
MONTH(transaction_date) = 2;


-- 02. Determine the month on month increase or decrease in sales
-- difference between CM-4 to PM-3

SELECT 
MONTH(transaction_date) AS month, -- respective month
ROUND(SUM(transaction_qty * unit_price),2) AS total_sale, -- total sales of the month
SUM(transaction_qty * unit_price) - LAG(SUM(transaction_qty * unit_price),1)
OVER (ORDER BY MONTH(transaction_date))  AS non_increase_persent
FROM coffee_sales
WHERE 
MONTH(transaction_date) IN(1,2)
GROUP BY 
MONTH(transaction_date)
ORDER BY
MONTH(transaction_date);

-- calculate total no of order for each respective month
-- let's assume month april.
SELECT 
MONTH(transaction_date) AS month,
COUNT(transaction_id) AS total_order
FROM coffee_sales
WHERE 
MONTH(transaction_date) = 4 -- for month april
GROUP BY 
MONTH(transaction_date);

-- determine month - on - month increase or decrease in order.
-- let's assume month march & april.
SELECT 
MONTH(transaction_date) AS month,
COUNT(transaction_id) AS total_sale,
COUNT(transaction_id)- LAG(COUNT(transaction_id),1)
OVER (ORDER BY MONTH(transaction_date)) AS status
FROM coffee_sales
WHERE 
MONTH(transaction_date) IN(3,4)
GROUP BY
MONTH(transaction_date)
ORDER BY
MONTH(transaction_date);

-- find total sales, total order, total quantity sold in 06 april 2023.
SELECT
CONCAT(ROUND(SUM(transaction_qty * unit_price)/1000,1) ,'k') AS total_sales,
CONCAT(ROUND(COUNT(transaction_id)/1000,1), 'k') AS total_orders,
CONCAT(ROUND(SUM(transaction_qty)/1000,1), 'k') AS total_quantity_sold
FROM coffee_sales
WHERE transaction_date = '2023-04-06';


-- weekdays and weekends sales analysis.
SELECT
	CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'weekends'
    ELSE 'weekdays'
    END AS day_type,
    SUM(transaction_qty * unit_price) AS total_sale
    FROM coffee_sales
WHERE
	MONTH(transaction_date) = 4 -- in april
    GROUP BY 
    CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'weekends'
    ELSE 'weekdays'
    END;
    
-- best selling store as per total amount sold in april.
SELECT 
store_location,
CONCAT(ROUND(SUM(transaction_qty * unit_price)/1000,1),'K') AS total_sale
FROM coffee_sales
WHERE
MONTH(transaction_date) = 4
GROUP BY store_location
ORDER BY total_sale DESC;


-- which days the sales is above avarege line or below avarege line in a month.
SELECT 
day_of_month,
	CASE 
		WHEN daily_sales>monthly_sale THEN 'above avarege'
		WHEN daily_sales<monthly_sale THEN 'below avarege'
        ELSE 'avarege'
	END AS sales_status,
    total_sales
    FROM (
SELECT
	DAY(transaction_date) AS day_of_month,
    SUM(transaction_qty * unit_price) AS daily_sales,
    AVG(SUM(transaction_qty * unit_price)) OVER() monthly_sale
    FROM coffee_sales
    WHERE MONTH(transaction_date) = 4
    GROUP BY DAY(transaction_date)
    ) AS total_sales
ORDER BY 
    day_of_month;
    
    -- Analyze sales performance across different categories.
    SELECT * FROM coffee_sales;
    SELECT product_category, ROUND(SUM(transaction_qty * unit_price),2) AS total_sale
    FROM coffee_sales
    WHERE MONTH(transaction_date) = 4 -- for April
    GROUP BY product_category
    ORDER BY total_sale DESC
    LIMIT 5;
    
-- Top 10 products based on sales.
SELECT product_type,SUM(transaction_qty) AS total_qty FROM coffee_sales
GROUP BY product_type
ORDER BY total_qty DESC
LIMIT 10;

    
    































