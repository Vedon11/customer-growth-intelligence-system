SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

ALTER TABLE dbo.olist_customers_dataset
ADD CONSTRAINT PK_customers 
PRIMARY KEY (customer_id);
ALTER TABLE dbo.olist_orders_dataset
ADD CONSTRAINT PK_orders 
PRIMARY KEY (order_id);
ALTER TABLE dbo.olist_order_items_dataset
ADD CONSTRAINT PK_order_items 
PRIMARY KEY (order_id, order_item_id);
ALTER TABLE dbo.olist_order_payments_dataset
ADD CONSTRAINT PK_order_payments 
PRIMARY KEY (order_id, payment_sequential);
ALTER TABLE dbo.olist_products_dataset
ADD CONSTRAINT PK_products 
PRIMARY KEY (product_id);
ALTER TABLE dbo.olist_sellers_dataset
ADD CONSTRAINT PK_sellers 
PRIMARY KEY (seller_id);

ALTER TABLE dbo.olist_orders_dataset
ADD CONSTRAINT FK_orders_customers
FOREIGN KEY (customer_id)
REFERENCES dbo.olist_customers_dataset(customer_id);
ALTER TABLE dbo.olist_order_items_dataset
ADD CONSTRAINT FK_items_orders
FOREIGN KEY (order_id)
REFERENCES dbo.olist_orders_dataset(order_id);
ALTER TABLE dbo.olist_order_items_dataset
ADD CONSTRAINT FK_items_orders
FOREIGN KEY (order_id)
REFERENCES dbo.olist_orders_dataset(order_id);
ALTER TABLE dbo.olist_order_items_dataset
ADD CONSTRAINT FK_items_orders
FOREIGN KEY (order_id)
REFERENCES dbo.olist_orders_dataset(order_id);
ALTER TABLE dbo.olist_order_payments_dataset
ADD CONSTRAINT FK_payments_orders
FOREIGN KEY (order_id)
REFERENCES dbo.olist_orders_dataset(order_id);
ALTER TABLE dbo.olist_order_items_dataset
ADD CONSTRAINT FK_items_sellers
FOREIGN KEY (seller_id)
REFERENCES dbo.olist_sellers_dataset(seller_id);
ALTER TABLE dbo.olist_order_items_dataset
ADD CONSTRAINT FK_items_products
FOREIGN KEY (product_id)
REFERENCES dbo.olist_products_dataset(product_id);

SELECT customer_id, COUNT(*) AS duplicate_count
FROM dbo.olist_customers_dataset
GROUP BY customer_id
HAVING COUNT(*) > 1;
SELECT order_id, COUNT(*) AS duplicate_count
FROM dbo.olist_orders_dataset
GROUP BY order_id
HAVING COUNT(*) > 1;
SELECT product_id, COUNT(*) AS duplicate_count
FROM dbo.olist_products_dataset
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT *
FROM dbo.olist_orders_dataset
WHERE order_purchase_timestamp IS NULL;
SELECT *
FROM dbo.olist_order_items_dataset
WHERE price IS NULL 
   OR freight_value IS NULL;
SELECT *
FROM dbo.olist_order_items_dataset
WHERE price IS NULL 
   OR freight_value IS NULL;
SELECT *
FROM dbo.olist_orders_dataset
WHERE order_delivered_customer_date < order_purchase_timestamp;
SELECT o.order_id,
       SUM(oi.price + oi.freight_value) AS order_total,
       SUM(op.payment_value) AS payment_total
FROM dbo.olist_orders_dataset o
JOIN dbo.olist_order_items_dataset oi 
    ON o.order_id = oi.order_id
JOIN dbo.olist_order_payments_dataset op 
    ON o.order_id = op.order_id
GROUP BY o.order_id
HAVING SUM(oi.price + oi.freight_value) 
     <> SUM(op.payment_value);

SELECT 
    SUM(price + freight_value) AS Total_Revenue
FROM dbo.olist_order_items_dataset;

SELECT 
    COUNT(DISTINCT order_id) AS Total_Orders
FROM dbo.olist_orders_dataset;

SELECT 
    SUM(price + freight_value) * 1.0 
    / COUNT(DISTINCT order_id) AS Avg_Order_Value
FROM dbo.olist_order_items_dataset;

SELECT 
    FORMAT(o.order_purchase_timestamp, 'yyyy-MM') AS Month,
    SUM(oi.price + oi.freight_value) AS Monthly_Revenue
FROM dbo.olist_orders_dataset o
JOIN dbo.olist_order_items_dataset oi 
    ON o.order_id = oi.order_id
GROUP BY FORMAT(o.order_purchase_timestamp, 'yyyy-MM')
ORDER BY Month;

SELECT TOP 10
    oi.product_id,
    SUM(oi.price + oi.freight_value) AS Revenue
FROM dbo.olist_order_items_dataset oi
GROUP BY oi.product_id
ORDER BY Revenue DESC;

SELECT TOP 10
    p.product_category_name,
    SUM(oi.price + oi.freight_value) AS Revenue
FROM dbo.olist_order_items_dataset oi
JOIN dbo.olist_products_dataset p 
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY Revenue DESC;

SELECT TOP 10
    p.product_category_name,
    SUM(oi.price + oi.freight_value) AS Revenue
FROM dbo.olist_order_items_dataset oi
JOIN dbo.olist_products_dataset p 
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY Revenue DESC;

SELECT TOP 10
    seller_id,
    SUM(price + freight_value) AS Seller_Revenue
FROM dbo.olist_order_items_dataset
GROUP BY seller_id
ORDER BY Seller_Revenue DESC;

SELECT 
    payment_type,
    COUNT(*) AS Transaction_Count,
    SUM(payment_value) AS Total_Payment_Value
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY Total_Payment_Value DESC;

SELECT 
    AVG(
        DATEDIFF(
            DAY, 
            order_estimated_delivery_date, 
            order_delivered_customer_date
        )
    ) AS Avg_Delay_Days
FROM dbo.olist_orders_dataset
WHERE order_delivered_customer_date IS NOT NULL;

WITH order_values AS (
    SELECT 
        order_id,
        SUM(price + freight_value) AS order_value
    FROM dbo.olist_order_items_dataset
    GROUP BY order_id
)

SELECT 
    r.review_score,
    AVG(ov.order_value) AS Avg_Order_Value
FROM dbo.olist_order_reviews_dataset r
JOIN order_values ov
    ON r.order_id = ov.order_id
GROUP BY r.review_score
ORDER BY r.review_score;


SELECT 
    c.customer_id,
    c.customer_state,
    
    COUNT(DISTINCT o.order_id) AS total_orders,
    
    SUM(oi.price + oi.freight_value) AS total_revenue,
    
    AVG(oi.price + oi.freight_value) AS avg_order_value,
    
    MAX(o.order_purchase_timestamp) AS last_purchase_date,
    
    DATEDIFF(DAY, MAX(o.order_purchase_timestamp), GETDATE()) AS recency_days,
    
    COUNT(o.order_id) AS frequency,
    
    SUM(oi.price + oi.freight_value) AS monetary_value,
    
    AVG(r.review_score) AS avg_review_score,
    
    AVG(DATEDIFF(DAY, 
        o.order_purchase_timestamp, 
        o.order_delivered_customer_date)) AS avg_delivery_days

FROM dbo.olist_customers_dataset c
JOIN dbo.olist_orders_dataset o 
    ON c.customer_id = o.customer_id

JOIN dbo.olist_order_items_dataset oi 
    ON o.order_id = oi.order_id

LEFT JOIN dbo.olist_order_reviews_dataset r 
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'

GROUP BY 
    c.customer_id,
    c.customer_state;