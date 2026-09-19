-- ApexPlanet Internship - Task 2
-- SQL for Data Extraction
-- Dataset: Superstore Sales

-- ==========================================
-- 1. Basic Data Exploration
-- ==========================================

SELECT *
FROM superstore
LIMIT 10;


-- ==========================================
-- 2. Top 5 Products by Sales
-- ==========================================

SELECT
    "Product Name",
    ROUND(SUM(Sales), 2) AS total_sales
FROM superstore
GROUP BY "Product Name"
ORDER BY total_sales DESC
LIMIT 5;


-- ==========================================
-- 3. Sales by Category
-- ==========================================

SELECT
    Category,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore
GROUP BY Category
ORDER BY total_sales DESC;


-- ==========================================
-- 4. Monthly Sales Trend
-- ==========================================

SELECT
    strftime('%Y-%m', "Order Date") AS month,
    ROUND(SUM(Sales), 2) AS total_sales
FROM superstore
GROUP BY month
ORDER BY month;


-- ==========================================
-- 5. Top 10 Customers by Sales
-- ==========================================

SELECT
    "Customer ID",
    "Customer Name",
    ROUND(SUM(Sales), 2) AS total_sales
FROM superstore
GROUP BY "Customer ID", "Customer Name"
ORDER BY total_sales DESC
LIMIT 10;


-- ==========================================
-- 6. Sales and Profit by Region
-- ==========================================

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore
GROUP BY Region
ORDER BY total_sales DESC;


-- ==========================================
-- 7. Loss-Making Products
-- ==========================================

SELECT
    "Product Name",
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore
GROUP BY "Product Name"
HAVING total_profit < 0
ORDER BY total_profit ASC;


-- ==========================================
-- 8. Sales by Ship Mode
-- ==========================================

SELECT
    "Ship Mode",
    COUNT(*) AS number_of_orders,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore
GROUP BY "Ship Mode"
ORDER BY total_sales DESC;


-- ==========================================
-- 9. Top 10 Customers by Profit
-- ==========================================

SELECT
    "Customer ID",
    "Customer Name",
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore
GROUP BY "Customer ID", "Customer Name"
ORDER BY total_profit DESC
LIMIT 10;


-- ==========================================
-- 10. Product Ranking Within Each Category
-- Uses Window Function
-- ==========================================

WITH product_sales AS (
    SELECT
        Category,
        "Product Name",
        SUM(Sales) AS total_sales
    FROM superstore
    GROUP BY Category, "Product Name"
)

SELECT
    Category,
    "Product Name",
    ROUND(total_sales, 2) AS total_sales,
    RANK() OVER (
        PARTITION BY Category
        ORDER BY total_sales DESC
    ) AS sales_rank
FROM product_sales
ORDER BY Category, sales_rank;
-- ==========================================
-- ADVANCED SQL ANALYSIS
-- ==========================================

-- 11. CTE: Calculate category performance
WITH category_performance AS (
    SELECT
        Category,
        SUM(Sales) AS total_sales,
        SUM(Profit) AS total_profit
    FROM superstore
    GROUP BY Category
)
SELECT
    Category,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    ROUND((total_profit / total_sales) * 100, 2) AS profit_margin_percent
FROM category_performance
ORDER BY total_profit DESC;


-- ==========================================
-- 12. ROW_NUMBER(): Rank products by sales
-- ==========================================

SELECT
    Category,
    "Product Name",
    ROUND(SUM(Sales), 2) AS total_sales,
    ROW_NUMBER() OVER (
        PARTITION BY Category
        ORDER BY SUM(Sales) DESC
    ) AS product_rank
FROM superstore
GROUP BY Category, "Product Name"
ORDER BY Category, product_rank;


-- ==========================================
-- 13. LAG(): Month-over-Month Sales
-- ==========================================

WITH monthly_sales AS (
    SELECT
        strftime('%Y-%m', "Order Date") AS month,
        SUM(Sales) AS total_sales
    FROM superstore
    GROUP BY month
)
SELECT
    month,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(
        total_sales - LAG(total_sales) OVER (ORDER BY month),
        2
    ) AS sales_change
FROM monthly_sales
ORDER BY month;


-- ==========================================
-- 14. Customers with High Sales but Low Profit
-- ==========================================

SELECT
    "Customer ID",
    "Customer Name",
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore
GROUP BY "Customer ID", "Customer Name"
HAVING SUM(Sales) > 5000
   AND SUM(Profit) < 500
ORDER BY total_sales DESC;


-- ==========================================
-- 15. Create a reusable SQL VIEW
-- ==========================================

DROP VIEW IF EXISTS category_summary;

CREATE VIEW category_summary AS
SELECT
    Category,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(
        (SUM(Profit) / SUM(Sales)) * 100,
        2
    ) AS profit_margin_percent
FROM superstore
GROUP BY Category;


-- Test the View
SELECT *
FROM category_summary
ORDER BY total_profit DESC;