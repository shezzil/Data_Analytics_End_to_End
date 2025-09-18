
--find top 10 highest reveue generating products 

select top 10 product_id, sum(sale_price) as sales
from df_orders
group by product_id

--find top 5 highest selling products in each region

with cte as(
	select product_id, region, sum(sale_price) as sales
	from df_orders
	group by product_id, region
)
select *
from	(select * 
		, ROW_NUMBER() over(partition by region order by sales desc) rn
		from cte) x
where x.rn<=5

--find month over month growth comparison for 2022 and 2023 sales eg : jan 2022 vs jan 2023

with cte as
		(select year(order_date) as order_year, MONTH(order_date) as order_month 
		, sum(sale_price) as sales
		from df_orders
		group by year(order_date), MONTH(order_date)
		)
select order_month
, sum(case when order_year = 2022 then sales else 0 end) as sales_2022
, sum(case when order_year = 2023 then sales else 0 end) as sales_2023
from cte
group by order_month
order by order_month

--for each category which month had highest sales 
with cte as
		(select category, format(order_date, 'yyyyMM') as order_year_month
		, sum(sale_price) sales
		from df_orders
		group by category, format(order_date, 'yyyyMM')
		)
select *
from (select * 
	, row_number() over(partition by category order by sales desc) as rn
	from cte)x
where x.rn = 1

--which sub category had highest growth by profit in 2023 compare to 2022

with cte as
		(select sub_category, year(order_date) as order_year 
		, sum(sale_price) as sales
		from df_orders
		group by sub_category, year(order_date)
		),
cte_yearsales as
		(select sub_category
		, sum(case when order_year = 2022 then sales else 0 end) as sales_2022
		, sum(case when order_year = 2023 then sales else 0 end) as sales_2023
		from cte
		group by sub_category
		)
select top 1 sub_category, sales_2022, sales_2023
, (sales_2023 - sales_2022)*100/sales_2022 as growth_percent
from cte_yearsales
order by growth_percent desc