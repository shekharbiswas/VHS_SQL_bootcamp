select first_name, last_name, state from customers where state = 'CA';

select product_name as prod_name, price, cost, 
	   ROUND(CAST(price - cost AS REAL)/ price * 100 ,1) as margin_pct,
	   ((price - cost)*1.0/ price) * 100 as margin_pct_no_cast
	   
	   FROM products;
	   
	   
select strftime('%m', order_date) as order_month, order_date
FROM orders


ALTER TABLE orders ADD COLUMN receipt_path_new_column TEXT;