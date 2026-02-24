CREATE VIEW customer_feature_table AS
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


SELECT * FROM customer_feature_table;