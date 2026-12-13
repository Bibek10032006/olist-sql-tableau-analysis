-- Phase 2: data quality checks

-- 1. Orders by status
SELECT order_status, COUNT(*) AS total_orders
FROM olist.orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 2. Delivered orders with no delivery date
SELECT COUNT(*) AS delivered_without_date
FROM olist.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- 3. Orders delivered before they were purchased
SELECT COUNT(*) AS delivered_before_purchase
FROM olist.orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- 4. Date range of the data
SELECT 
  MIN(order_purchase_timestamp) AS first_order,
  MAX(order_purchase_timestamp) AS last_order
FROM olist.orders;

-- 5. Orders per month
SELECT 
  DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
  COUNT(*) AS total_orders
FROM olist.orders
GROUP BY order_month
ORDER BY order_month;

-- 6. Orders with no items, by status
SELECT o.order_status, COUNT(*) AS orders_without_items
FROM olist.orders o
LEFT JOIN olist.order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;

-- 7. Orders with more than one review
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
  SELECT order_id
  FROM olist.order_reviews
  GROUP BY order_id
  HAVING COUNT(*) > 1
) AS t;

-- 8. View: one review score per order
CREATE VIEW olist.order_review_summary AS
SELECT 
  order_id,
  AVG(review_score) AS avg_review_score,
  COUNT(*) AS review_count
FROM olist.order_reviews
GROUP BY order_id;