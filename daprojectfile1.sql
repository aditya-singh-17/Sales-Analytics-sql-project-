
select
year(order_date) as order_year ,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by year(order_date)
order by year(order_date)
/* trend ananlysis we found the number of years of activity pf teh company
now the monthly sales of our business */
select
month(order_date) as order_month ,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by month(order_date)
order by month(order_date)
/* now using datetrunc we can identify both month and year */
select
datetrunc(month,order_date) as order_date ,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
order by datetrunc(month,order_date)
--calculate tital sales per month 
--and the running total of sales
-- Calculate monthly total and running total of sales
SELECT 
    order_date,
    total_sales,
    SUM(total_sales) OVER (partition by order_date ORDER BY order_date) AS running_total,
	avg(avg_price) over(order by order_date) as mving_avg

	--- partition by helped us in finding running tiotal of each year as the year changes it resets the sum
FROM (
    SELECT 
        DATETRUNC(month, order_date) AS order_date,
        SUM(sales_amount) AS total_sales,
		Avg(price) as avg_price
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(month, order_date)
) AS t
ORDER BY order_date;

-- perfromance analysis 
-- current[Measure]-target[measure]
-- analyze the yearly perfomanance of products by comparing their sales to both
--the avg sales performance of the product and the previous years sales
with yearly_product_sales as (
select 

year(f.order_date) as order_year,
p.product_name,
sum(f.sales_amount) as current_sales 
from gold.fact_sales f
left join gold.dim_products p
on f.product_key=p.product_key
where order_date is not null
group by year(f.order_date),
p.product_name)
select 
order_year,
product_name,
current_sales,
avg(current_sales)over(partition by product_name)avg_sales,
current_sales-avg(current_sales) over(partition by product_name) diff_avg,
case when current_sales-avg(current_sales)over(partition by product_name)>0 then 'above_avg_sale'
     when current_sales-avg(current_sales)over(partition by product_name)<0 then 'below_avg_sales'
	 else 'Avg'
end avg_change,
lag(current_sales)over(partition by product_name order by order_year asc) previous_year_sales,
current_sales-lag(current_sales) over(partition by product_name order by order_year asc) sales_comp_prev,
case when current_sales-lag(current_sales)over(partition by product_name order by order_year asc)>0 then 'increasing_sales'
     when current_sales-avg(current_sales)over(partition by product_name order by order_year asc )<0 then 'decreasing sales'
	 else 'stable'
end py_sales
from yearly_product_sales
order by  product_name,order_year
-- part to whole analysis
with category_sales as(
select 
category,
sum(sales_amount)total_sales
from gold.fact_sales f left join
gold.dim_products p
on p.product_key=f.product_key
group by category)
select 
category,
total_sales,
sum(total_sales)over() overall_sales,
(cast (total_sales as float)/sum(total_sales)over())*100 as percentage_of_total
from category_sales
order by total_sales
------data segmentation---
--[measure] by[measure]
with product_segment as (
select 
product_key,
product_name,
cost,
case when cost<100then 'below 100'
     when cost between 100 and 500 then '100-500'
	 when cost between 500 and 1000 then '500-1000'
	 else 'above 1000'
end cost_range
from gold.dim_products)
select 
cost_range,
count(product_key) as totalproducts
from product_segment
group by cost_range
order by totalproducts desc
------ customer segmentation based on tere spend duration
with customer_spending as(
select 
c.customer_key,
sum(f.sales_amount) as total_spending,
min(order_date) as first_order,
max(order_date) as last_order,
datediff(month,min(order_date),max(order_date)) lifespan
from gold.fact_sales f left join
gold.dim_customers c 
on f.customer_key=c.customer_key
group by c.customer_key)
select 
customer_segment,
count(customer_key)as total_customer
from(
select 
customer_key,
case when lifespan>=12 and total_spending >5000 then 'vip'
     when lifespan>=12  and total_spending <=5000 then 'regular'
	 else 'new'
end  customer_segment
from customer_spending
)t
group by customer_segment 
order by total_customer desc



-- building customer report ---
--1 base query : retrives core columns form tables 
create view gold.report_customers as
with base_query as(
select 
f.order_number ,
f.product_key,
f.order_date ,
f.sales_amount,
f.quantity,
c.customer_key,
c.customer_number ,
concat(c.first_name,' ',c.last_name) as customer_name,
datediff(year,c.birthdate,getdate()) age
from gold.fact_sales f
left join  gold.dim_customers c
on c.customer_key=f.customer_key
where order_date is not null)
----- customer aggregation 
,customer_aggregation as(
select 
customer_key,
customer_name,
customer_number,
age,
count(distinct(order_number)) as total_orders,
sum(sales_amount) as total_sales,
count(distinct product_key) as total_products,
max(order_date) as last_order,
datediff(month,min(order_date),max(order_date)) as lifespan
from base_query
group by
customer_key,
customer_name,
customer_number,
age
)
---final query 
select
customer_key,
customer_name,
customer_number,
age,
case when age<20 then 'under 20'
     when age between 20 and 29 then '20-29'
	 when age between 30 and 39 then '30-39'
	 when age between 40 and 49 then '40-49'
	 else '50 and above '
end as age_group ,
case when lifespan>=12 and total_sales >5000 then 'vip'
     when lifespan>=12  and total_sales <=5000 then 'regular'
	 else 'new'
end  customer_segment,
 total_orders,
 total_sales,
 total_products,
 last_order,
 lifespan,
 --- compute avg order value 
case when total_orders =0 then 0
      else  total_sales/total_orders 
end  as avg_order_value,
--compute avg monthly spent 
case when lifespan=0 then total_sales
     else total_sales/lifespan 
end as monthly_spend 
from customer_aggregation
--- view 
select * from gold.report_customers



