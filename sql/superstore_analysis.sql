-- =====================================
-- 01. DATA UNDERSTANDING
-- =====================================
-- DATA GRAIN ANALYSIS
-- Table: superstore
-- Grain: 1 row = 1 product (line item) within an order.
-- Order ID can appear multiple times because one order may contain multiple products.
-- Therefore, counting rows != counting orders.

SELECT 
	s."Order ID" 
	, count(*) 
FROM superstore s
GROUP BY s."Order ID" 
HAVING count(*) > 1
LIMIT 5;

-- =====================================
-- 02. DATA VALIDATION
-- =====================================

-- 1️ Check date range
-- Purpose: understand the time period covered in the dataset
-- This helps validate completeness and build time-based KPIs later

SELECT 
	MIN(s."Order Date" ) AS first_order_date
	, MAX(s."Order Date" ) AS last_order_date
FROM superstore s 

-- 2️ Count total rows
-- Purpose: understand dataset size
-- Since grain = line item, this counts product rows, NOT orders

SELECT count(*) AS total_rows
FROM superstore s 

-- 3️⃣Count unique orders
-- Purpose: calculate real number of orders
-- Important because Order ID repeats (multiple products per order)

SELECT count(DISTINCT s."Order ID" ) AS total_order
FROM superstore s 

-- =====================================
-- 03. ORDER LEVEL ANALYSIS
-- =====================================

-- 1 Create CTE profit_by_order
-- Purpose: move from line level to order level
-- We aggregate data by Order ID


-- 2 Extract year from Order Date
-- Purpose: needed for year KPI later


-- 3 Calculate total profit per order
-- Sum profit inside each order

-- 4 Calculate total sales per order
-- Sum sales inside each order

-- Important:
-- Result must have 1 row = 1 Order ID
-- Number of rows should be 5009 (total orders)
WITH profit_by_order AS (
	SELECT 
		s."Order ID" 
		, EXTRACT(YEAR FROM CAST(s."Order Date" AS date)) AS year
		, SUM(s."Profit" ) AS total_profit_by_order
		, SUM(s."Sales" ) AS total_sales_by_order
	FROM superstore s 
	GROUP BY 1,2
)
SELECT *
FROM profit_by_order

-- =====================================
-- 04. YEAR KPI ANALYSIS
-- =====================================

-- 1 Calculate total orders per year
-- Purpose: understand yearly order volume
-- Use order-level data (profit_by_order)

-- 2 Calculate negative orders per year
-- Purpose: count orders where total_profit_by_order < 0

-- 3 Calculate share of negative orders
-- Purpose: % of loss-making orders per year
-- Formula: negative_orders / total_orders * 100

-- Important:
-- Use data from profit_by_order CTE
-- 1 row = 1 order
-- Do NOT go back to line-item table
WITH profit_by_order AS (
	SELECT 
		s."Order ID" 
		, EXTRACT(YEAR FROM CAST(s."Order Date" AS date)) AS year
		, SUM(s."Profit" ) AS total_profit_by_order
		, SUM(s."Sales" ) AS total_sales_by_order
	FROM superstore s 
	GROUP BY 1,2
)
SELECT 
	"year" 
	, count(*) AS orders_count
	, SUM(
		CASE 
			WHEN total_profit_by_order < 0 THEN 1
			ELSE 0 
		END) AS negative_profit_orders
	, 	round(SUM(
				CASE 
					WHEN total_profit_by_order < 0 THEN 1
					ELSE 0 
			END) * 100.0
		/ nullif(count(*), 0) , 2) AS share_negative_orders_pct
FROM profit_by_order
GROUP BY 1
ORDER BY 1

-- =====================================
-- 05. CATEGORY YEAR KPI
-- =====================================

-- 1 Create order_category level
-- Purpose: move from line level to order + category level

-- 2 Aggregate per year and category
-- Purpose: calculate KPI by category

-- 3 Calculate:
-- total orders
-- negative orders
-- share of negative orders (%)
-- total sales
-- total profit

-- Important:
-- 1 row in first CTE = 1 order in 1 category
-- Do NOT calculate directly from line items
WITH order_by_cat AS (
	SELECT 
		s."Category"
		, s."Order ID" 
		, EXTRACT(YEAR FROM CAST(s."Order Date" AS date)) AS year
		, SUM(s."Profit") AS total_profit_per_order_by_cat
		, SUM(s."Sales") AS total_sales_per_order_by_cat
	FROM superstore s 
	GROUP BY 1,2,3
)
SELECT 
	"Category" 
	, year
	, count(*) AS total_orders_in_cat
	, SUM(
		CASE
			WHEN total_profit_per_order_by_cat < 0 THEN 1
			ELSE 0
		END) AS negative_orders_in_cat
	, round(SUM(
			CASE
				WHEN total_profit_per_order_by_cat < 0 THEN 1
				ELSE 0
			END) * 100.0
		/ nullif(count(*), 0), 2) AS share_negative_orders_pct	
	, SUM(total_sales_per_order_by_cat)	AS total_sales_by_cat
	, SUM(total_profit_per_order_by_cat) AS total_profit_by_cat
FROM order_by_cat 
GROUP BY 1,2
ORDER BY 2,1

