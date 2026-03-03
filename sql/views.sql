CREATE OR REPLACE VIEW vw_kpi_year AS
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
			END) * 1.0
		/ nullif(count(*), 0) , 2) AS share_negative_orders_pct
FROM profit_by_order
GROUP BY 1
ORDER BY 1;

CREATE OR REPLACE VIEW vw_kpi_category_year AS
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
			END) * 1.0
		/ nullif(count(*), 0), 2) AS share_negative_orders_pct	
	, SUM(total_sales_per_order_by_cat)	AS total_sales_by_cat
	, SUM(total_profit_per_order_by_cat) AS total_profit_by_cat
FROM order_by_cat 
GROUP BY 1,2
ORDER BY 2,1;

