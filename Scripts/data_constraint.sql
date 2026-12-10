-- constraints for garden shop data sets - order_items


CREATE TABLE order_items_ok (
  order_id INTEGER REFERENCES orders_ok(order_id),
  product_id INTEGER REFERENCES products(product_id),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price REAL NOT NULL CHECK ( unit_price > 0),
  PRIMARY KEY (order_id, product_id )
);


INSERT OR IGNORE INTO order_items_ok
select oi.order_id, p.product_id, oi.quantity, oi.unit_price
FROM order_items oi 
JOIN products p USING (product_id)
WHERE oi.quantity > 0 AND oi.unit_price > 0
AND oi.order_id IN (select order_id from orders_ok)




-- constraints for garden shop data sets - orders_ok table


CREATE TABLE orders_ok (
  order_id INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL REFERENCES customers_ok(customer_id),
  order_date DATE NOT NULL,
  shipped_date DATE,
  status VARCHAR(255) CHECK (status IN ('pending', 'processing', 'shipped', 'cancelled')),
  coupon_code VARCHAR(255) CHECK (coupon_code IN ('SPRING10', 'WELCOME5', 'HOLIDAY20', 'SUMMER15' )),
  CHECK (shipped_date IS NULL OR shipped_date >= order_date)
  
);


INSERT OR IGNORE INTO orders_ok
SELECT order_id, 
customer_id, 
order_date, 
CASE WHEN shipped_date  >= order_date THEN shipped_date END,
CASE WHEN LOWER(TRIM(status)) LIKE 'cancel%' THEN 'cancelled'
 ELSE LOWER(TRIM(status)) END, 
 
 CASE WHEN UPPER(TRIM(coupon_code)) IN ('SPRING10', 'WELCOME5', 'HOLIDAY20', 'SUMMER15' )
  THEN UPPER(TRIM(coupon_code)) END

FROM orders;


select * from orders_ok where status in ('pending', 'processing')


-- constraints for garden shop data sets - customers_ok table

CREATE TABLE customers_ok (
  customer_id INTEGER PRIMARY KEY,
  first_name VARCHAR(255) NOT NULL,
  last_name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE CHECK (email LIKE '%@%'),
  phone VARCHAR(255) NOT NULL,
  city VARCHAR(255) NOT NULL,
  state VARCHAR(255) NOT NULL CHECK (LENGTH(state) = 2 AND state = UPPER(state)),
  signup_date TEXT CHECK (signup_date BETWEEN '2022-12-31' AND '2024-12-31'),
  is_active BOOLEAN
);

INSERT OR IGNORE INTO customers_ok
SELECT customer_id,
TRIM(first_name), TRIM(last_name),
CASE WHEN email  LIKE '%@%' THEN LOWER(TRIM(email)) END,
CASE WHEN phone IN ('', 'N/A', 'unknown') THEN '' ELSE phone END,
TRIM(city),

CASE UPPER(TRIM(state))
         WHEN 'PENNSYLVANIA' THEN 'PA'  WHEN 'WASHINGTON' THEN 'WA'
         WHEN 'NEW YORK' THEN 'NY'      WHEN 'FLORIDA' THEN 'FL'
         WHEN 'OHIO' THEN 'OH'          WHEN 'CALIFORNIA' THEN 'CA'
         WHEN 'TEXAS' THEN 'TX'         WHEN 'OREGON' THEN 'OR'
         WHEN 'NEW JERSEY' THEN 'NJ'
         ELSE UPPER(TRIM(state)) END,
         

CASE WHEN signup_date BETWEEN '2022-12-31' AND '2024-12-31' THEN signup_date  END,
is_active

from customers
order by customer_id;









-- demo constraint check

create table demo_items (

order_id INTEGER NOT NULL,
product_id INTEGER NOT NULL,
quantity INTEGER NOT NULL CHECK (quantity > 0),
unit_price REAL NOT NULL CHECK (unit_price > 0),
PRIMARY KEY (order_id, product_id)

)

INSERT INTO demo_items VALUES(1, 1, 1, 32.00)
INSERT INTO demo_items VALUES(1, 2, 1, 32.00)
INSERT INTO demo_items VALUES(1, 3, NULL, 32.00)