-- STAR Schema - FACT Sales


CREATE TABLE fact_sales(
sales_key INTEGER PRIMARY KEY AUTOINCREMENT,
order_id INTEGER, 
date_key INTEGER  REFERENCES dim_date (date_key), 
customer_key INTEGER  REFERENCES dim_customer (customer_key), 
product_key INTEGER  REFERENCES dim_product (product_key), 
quantity INTEGER, 
unit_price REAL, 
revenue REAL, 
cost_amount REAL
);



INSERT INTO fact_sales ( order_id, date_key, customer_key, product_key,quantity, 
unit_price, revenue, cost_amount  )


SELECT order_id, CAST(strftime('%Y%m%d', order_date) AS INTEGER),

customer_key, product_key, quantity, unit_price,

quantity*unit_price,

quantity*cost

FROM order_items_ok
JOIN orders_ok USING (order_id)
JOIN dim_customer using (customer_id)
JOIN dim_product using (product_id);




-- STAR Schema - Dimension Product

CREATE TABLE dim_product(
product_key INTEGER PRIMARY KEY AUTOINCREMENT,
product_id INTEGER,
product_name TEXT, category_name  TEXT, supplier_name TEXT,
list_price REAL, cost REAL
)


INSERT INTO dim_product(product_id, product_name,category_name, supplier_name, list_price, cost )
SELECT product_id, product_name,category_name, supplier_name, price, cost
FROM products
JOIN categories USING (category_id)
JOIN suppliers USING (supplier_id)


-- STAR Schema - Dimension Customer

CREATE TABLE dim_customer(
customer_key INTEGER PRIMARY KEY AUTOINCREMENT,
customer_id INTEGER,
full_name TEXT, city TEXT, state TEXT,
valid_from TEXT DEFAULT '1900-01-01',
valid_to TEXT DEFAULT '2099-12-31',
is_current INTEGER DEFAULT 1
)


INSERT into dim_customer (customer_id, full_name, city, state)
SELECT customer_id, first_name || ' ' || last_name, city, state
FROM customers_ok



-- STAR Schema - Dimension Date

CREATE TABLE dim_date

( 
date_key INTEGER PRIMARY KEY, -- 20240315 (YYYYMMDD)
full_date TEXT,
year INTEGER,
month INTEGER,
year_month TEXT,
day_name TEXT,
is_weekend INTEGER
)



INSERT INTO dim_date 
SELECT DISTINCT
CAST (strftime('%Y%m%d', order_date) AS INTEGER),
order_date,
strftime('%Y', order_date),
strftime('%m', order_date),
strftime('%Y-%m', order_date),
SUBSTR('SunMonTueWedThuFriSat', strftime('%w', order_date)*3 + 1, 3),
strftime('%w', order_date) IN ('0', '6')

from orders_ok

