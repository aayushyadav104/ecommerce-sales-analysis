## 1.Weekday Vs Weekend (order_purchase_timestamp) Payment Statistics. ##
SELECT 
  CASE 
    WHEN DAYOFWEEK(o.purchase_dt) IN (1,7) THEN 'Weekend'
    ELSE 'Weekday'
  END AS day_type,
  COUNT(DISTINCT o.order_id) AS total_orders,
  SUM(p.payment_value) AS total_payment
FROM orders o
JOIN payments p 
  ON o.order_id = p.order_id
GROUP BY 
  CASE 
    WHEN DAYOFWEEK(o.purchase_dt) IN (1,7) THEN 'Weekend'
    ELSE 'Weekday'
  END;
  

## 2.Number of Orders with review score 5 and payment type as credit card. ##
SELECT COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN reviews r 
    ON o.order_id = r.order_id
JOIN payments p 
    ON o.order_id = p.order_id
WHERE r.review_score = 5
  AND p.payment_type = 'credit_card';


## 3. Average number of days taken for order_delivered_customer_date for pet_shop. ##
select case when
 product_category_name = 'pet_shop' then 'pet_shop' else 'others'
 end as product_category, concat(round(avg(DATEDIFF(delivery_dt, purchase_dt)),2),' days') as 'Avg delivery days'
from orders
inner join order_items on
order_items.order_id=orders.order_id
inner join products on
products.product_id=order_items.product_id
 group by product_category;
 
 
 ## 4.Average price and payment values from customers of sao paulo city. ##
SELECT 
    ROUND(AVG(order_price), 2) AS avg_price,
    ROUND(AVG(order_payment), 2) AS avg_payment
FROM (
    SELECT 
        o.order_id,
        AVG(oi.price) AS order_price,
        AVG(p.payment_value) AS order_payment
    FROM Orders o
    JOIN customers c 
        ON o.customer_id = c.customer_id
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    JOIN payments p 
        ON o.order_id = p.order_id
    WHERE LOWER(TRIM(c.customer_city)) LIKE '%paulo%'
    GROUP BY o.order_id
) t;


## 5. Relationship between shipping days (order_delivered_customer_date - order_purchase_timestamp) Vs review scores. ##
SELECT 
    r.review_score,
    ROUND(AVG(DATEDIFF(o.delivery_dt, o.purchase_dt)), 1) AS avg_shipping_days
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE o.delivery_dt IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score;