# Coffee Shop Sales Analysis (SQL)

## 📌 Project Overview
This project presents an end-to-end SQL-based data analysis of a coffee shop's transactional sales data across over 149,000 records from **Coffee Shop Sales.csv**. The goal is to transform raw transaction records into actionable business insights. By cleaning the data and executing advanced analytical queries, this project uncovers critical trends in sales momentum, product performance, consumer behavior across weekdays vs. weekends, and location-based performance metrics.

## 🗂️ Tech Stack & SQL Skills Demonstrated
* **Database Engine:** MySQL
* **Advanced SQL Concepts:** 
  * **Data Wrangling:** Schema modification (`ALTER`, `MODIFY`), Data type casting, and handling encoding artifacts (`ï»¿transaction_id`).
  * **Analytical Functions:** Window Functions (`LAG()`, `OVER()`) for Month-on-Month (MoM) growth/decline calculations.
  * **Time-Series Analysis:** Extracting and parsing dates (`MONTH()`, `DAYOFWEEK()`, `DAY()`) to analyze customer habits.
  * **Conditional Logic:** `CASE WHEN` statements for benchmarking daily performance against moving averages.
  * **Aggregations:** Dynamic groupings (`GROUP BY`), sorting (`ORDER BY`), and numeric rounding.

---

## 💡 Key Business Insights & Analytical Queries

### 1. Data Cleaning & Optimization
Before analysis, the raw dataset required normalization. I resolved a common BOM encoding issue on the primary key and updated date/time strings to proper temporal formats to optimize query indexing.
```sql
ALTER TABLE coffee_sales CHANGE COLUMN ï»¿transaction_id transaction_id INT PRIMARY KEY;
ALTER TABLE coffee_sales MODIFY COLUMN transaction_date DATE;
ALTER TABLE coffee_sales MODIFY COLUMN transaction_time TIME;
```
### 2. Month-on-Month (MoM) Sales Performance
Using the LAG() window function, I calculated the absolute variance in sales volume between consecutive months. For instance, between January and February, the shop experienced a slight seasonal dip of $5,532.55 (from $81,677.74 down to $76,145.19) before rebounding strongly in the spring.

```sql
SELECT 
    MONTH(transaction_date) AS month,
    ROUND(SUM(transaction_qty * unit_price), 2) AS total_sale,
    SUM(transaction_qty * unit_price) - LAG(SUM(transaction_qty * unit_price), 1) 
        OVER (ORDER BY MONTH(transaction_date)) AS mom_absolute_change
FROM coffee_sales
WHERE MONTH(transaction_date) IN (1, 2)
GROUP BY MONTH(transaction_date);
```
### 3. Weekday vs. Weekend Performance Metrics
To optimize staff scheduling and promotional campaigns, I segmented revenue based on the day of the week, isolating traditional weekends from weekdays.

```sql
SELECT
    CASE WHEN DAYOFWEEK(transaction_date) IN (1, 7) THEN 'Weekends'
         ELSE 'Weekdays'
    END AS day_type,
    ROUND(SUM(transaction_qty * unit_price), 2) AS total_sale
FROM coffee_sales
WHERE MONTH(transaction_date) = 4 -- April Analysis
GROUP BY day_type;
```
### 4. Best Selling Store Locations
Analyzing performance by region in April revealed a highly competitive landscape, with Hell's Kitchen leading the pack at $40.3K in sales, closely followed by Astoria ($39.5K) and Lower Manhattan ($39.2K).

```sql
SELECT 
    store_location,
    CONCAT(ROUND(SUM(transaction_qty * unit_price)/1000,1),'K') AS total_sale
FROM coffee_sales
WHERE MONTH(transaction_date) = 4
GROUP BY store_location
ORDER BY total_sale DESC;
```
### 5. Product Performance & Inventory Drivers
I isolated the core business drivers by filtering categories and specific items. In April, Coffee ($45,971.20) and Tea ($33,356.95) were the dominant revenue categories. Looking at inventory volumes overall, Brewed Chai tea took the #1 spot with 26,250 units sold, narrowly beating out Gourmet brewed coffee (25,973 units) and Barista Espresso (24,943 units).

```sql
-- Top 10 product types by quantity sold overall
SELECT product_type, SUM(transaction_qty) AS total_qty 
FROM coffee_sales
GROUP BY product_type
ORDER BY total_qty DESC
LIMIT 10;
```
### 🚀 How to Run the Project
Clone this repository to your local machine.

Open your MySQL Workbench or preferred SQL IDE.

Run the setup queries to initialize the database:
```sql
   CREATE DATABASE coffe_shop_sales_db;
   USE coffe_shop_sales_db;
```
**Import the Coffee Shop Sales.csv dataset into the coffee_sales table and run the analysis script!**
