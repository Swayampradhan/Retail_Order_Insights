
select * from df_orders;

--find top 10 highest reveue generating products 
SELECT TOP 10 
    [Product Id], 
    SUM(sale_price) AS sales 
FROM df_orders
GROUP BY [Product Id]
ORDER BY sales DESC;

--find top 5 highest selling products in each region
WITH cte AS (
    SELECT 
        Region, 
        [Product Id], 
        SUM(sale_price) AS sales
    FROM df_orders
    GROUP BY Region, [Product Id]
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY Region ORDER BY sales DESC) AS rnk
    FROM cte
)
SELECT *
FROM ranked
WHERE rnk <= 5;

--find month growth comparison for 2022 and 2023 sales eg : jan 2022 vs jan 2023
with cte as(
select YEAR( order_date) as order_year, month(order_date) as order_month,
sum(sale_price) as sales
from df_orders
group by YEAR(order_date),month(order_date)
--order by YEAR(order_date), month(order_date)
)
select order_month
,sum(case when order_year=2022 then sales else 0 end) as sales_2022
,sum(case when order_year=2023 then sales else 0 end) as sales_2023
from cte
group by order_month
order by order_month

--for each category which month had highest sales
with cte as(
select category,format(order_date, 'yyyyMM') as order_year_month, sum(sale_price) as sales
from df_orders
group by category, format(order_date,'yyyyMM')
--order by category, format(order_date, 'yyyyMM')
)
select * from(
select *,
row_number() over(partition by category order by sales desc) as rn from cte)a
where rn=1

--which sub category had highest growth by profit in 2023 comapre to 2022
with cte as(
select [Sub Category], YEAR( order_date) as order_year,
sum(sale_price) as sales
from df_orders
group by [Sub Category],YEAR(order_date)
--order by YEAR(order_date), month(order_date)
)
,cte2 as(
select [Sub Category]
,sum(case when order_year=2022 then sales else 0 end) as sales_2022
,sum(case when order_year=2023 then sales else 0 end) as sales_2023
from cte
group by [Sub Category]
)
select top 1 *
,(sales_2023-sales_2022)*100/sales_2022
from cte2
order by (sales_2023-sales_2022) * 100/sales_2022 desc;




