-- singup date (impossible)

select * from customers 
where signup_date > '2024-12-31' OR signup_date < '2022-12-31'

-- negative or zero quantity

select order_item_id, order_id, product_id, quantity
from order_items oi 
where oi.quantity <= 0

-- Which emails will never arrive? 

select customer_id, email
from customers 
where email <> '' AND email NOT LIKE '%@%'

-- state variables - diff spellings

select count(distinct state) as raw_val,
       count(distinct upper(TRIM(state))) as after_upper_trim
       
from customers


select distinct state from customers

-- Customers coming back?

select case when n = 1 then 'one_order' else 'repeat buyer' end as customer_type,
count(*) as customer

from
(select COUNT(*) as n from orders group by customer_id)
group by customer_type


-- any items priced too low?

select * from products where price < cost

-- which products are being sold together?

select x.product_id, y.product_id, COUNT(*) as together

FROM order_items x
JOIN order_items y 

ON x.order_id = y.order_id 
	AND x.product_id < y.product_id

GROUP BY x.product_id, y.product_id

order by together desc


select * from products where product_id in (12,15)


-- What has never sold? 

select product_name, order_item_id 
FROM products
LEFT JOIN order_items USING (product_id)
where order_item_id is NULL



-- Who might we be losing? which customers ordered before but not in 2024



WITH lapse_active AS 

(select customer_id, MAX(order_date) 
from customers 
JOIN orders USING (customer_id)
WHERE is_active is True
GROUP BY customer_id
HAVING  MAX(order_date) < '2024-01-01')

select count(*) from lapse_active

-- Who signed up but never ordered? - but there 4 people active on platform but never ordered.

select * from customers 
left join orders 
USING (customer_id)
WHERE order_id is NULL AND is_active is True


-- Who are our best customers? Revenue , Most orders

SELECT first_name, last_name, ROUND(SUM(quantity*unit_price),0) as revenue
FROM customers
JOIN orders USING (customer_id)
JOIN order_items USING (order_id)
GROUP BY customer_id
ORDER BY revenue DESC

-- pareto principle


-- Did Potting Soil get more expensive? we compare avg prices

select * from products where product_name = 'Potting Soil 20L'

select STRFTIME('%Y', order_date) as year, avg(unit_price) as avg_unit_price
From order_items 
JOIN orders USING (order_id)
where product_id = 15
GROUP BY year


-- When do people buy seeds? which months people buy seeds...

SELECT STRFTIME('%m', order_date) as month,
SUM(quantity) as seed_units
FROM order_items
JOIN orders USING (order_id)
JOIN products USING (product_id)
WHERE product_name LIKE '%Seeds%'
GROUP BY month


-- What flies off the shelves? top selling products

SELECT product_name, SUM(quantity) as units
FROM order_items 
JOIN products USING (product_id)
GROUP BY product_name
ORDER BY units DESC
LIMIT 5

-- How many orders do we lose? 
select count(*) from orders o
where o.status = 'cancelled'



-- do coupons lead to bigger basket or spend more?

WITH  order_total AS 
(select order_id, SUM(quantity*unit_price) AS total
from order_items 
Group by order_id ) 

SELECT CASE WHEN  UPPER(coupon_code) IN ('SPRING10', 'SUMMER15', 'HOLIDAY20', 'WELCOME5')
				  THEN UPPER(coupon_code)
				  ELSE 'NO COUPON' END AS coupon,
				  
				  COUNT(*) AS orders,
				  ROUND(AVG(total),0) as avg_order_value
				  
				  
from orders 
JOIN order_total USING (order_id)
GROUP BY coupon
ORDER BY avg_order_value DESC;


--  Where do we keep the most from each sale? / most profitable category

select category_name, ROUND(AVG((price -cost)*100/price),0) as profit_percentage
from products
JOIN categories USING (category_id)
GROUP BY category_name
ORDER BY profit_percentage DESC


-- which category earns the most revenue?

select category_name, ROUND(sum(quantity * unit_price),0) as revenue
from order_items 
join products USING (product_id)
join categories USING (category_id)
GROUP BY category_name 
ORDER BY revenue DESC;



-- JOIN

select *
from orders o  
JOIN customers c 
ON o.customer_id = c.customer_id 
order by customer_id


-- slowest month to ship

select strftime('%Y-%m', order_date) AS month,
	   ROUND(AVG(julianday(shipped_date) - julianday(order_date)),1) as avg_days_to_ship
	   FROM orders
	   group by month
	   order by avg_days_to_ship DESC
	   LIMIT 5



-- avg order value


select ROUND(AVG(revenue),1) as avg_revenue
FROM
(select order_id, SUM(quantity * unit_price) as revenue
from order_items 
Group by order_id)



-- which weekdays are busy 

select CASE STRFTIME('%w', order_date ) 
WHEN '0' THEN 'SUNDAY' 
WHEN '1' THEN 'MONDAY'
WHEN '2' THEN 'TUESDAY' 
WHEN '3' THEN 'WEDNESDAY'
WHEN '4' THEN 'THURSDAY'
WHEN '5' THEN 'FRIDAY' 
WHEN '6' THEN 'SATURDAY' END
as weekday, 
count(*) as orders
from orders 
group by weekday
order by orders DESC





select STRFTIME('%Y-%m', order_date) as months, count(*) as orders
FROM orders 
GROUP BY months
ORDER BY orders DESC
LIMIT 5;



select STRFTIME('%Y', order_date) as order_year, count(*) as orders
FROM 
orders
GROUP BY order_year




select product_name, price
FROM products 
WHERE product_name LIKE '%Seeds%'






-- pending / processing

select * from orders 
where
status in ('pending', 'processing')
AND order_date < '2024-12-01';



select count(*) 
from orders 
where coupon_code is not NULL



select count(*) AS west_coast
FROM customers 
WHERE state IN ('CA', 'OR', 'WA')


select *
FROM products 
ORDER BY price DESC 
limit 5


select product_name, quantity_on_hand, reorder_level from products 
where quantity_on_hand < reorder_level
order by quantity_on_hand 
limit 5



