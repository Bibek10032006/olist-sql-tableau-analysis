-- Phase 3: business questions
-- Assumptions: delivered orders only; Jan 2017 to Aug 2018 for trends

-- Q1. Monthly revenue
SELECT 
  DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(oi.price), 2) AS revenue
FROM olist.orders o
JOIN olist.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY order_month
ORDER BY order_month;

-- Q2. Top 10 product categories by revenue
SELECT 
  COALESCE(ct.product_category_name_english, p.product_category_name, 'unknown') AS category,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(oi.price), 2) AS revenue
FROM olist.orders o
JOIN olist.order_items oi ON o.order_id = oi.order_id
JOIN olist.products p ON oi.product_id = p.product_id
LEFT JOIN olist.category_translation ct ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- Q3. Top 10 states by revenue, with average delivery time
WITH order_revenue AS (
  SELECT order_id, SUM(price) AS revenue
  FROM olist.order_items
  GROUP BY order_id
)
SELECT 
  c.customer_state,
  COUNT(*) AS total_orders,
  ROUND(SUM(r.revenue), 2) AS revenue,
  ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) AS avg_delivery_days
FROM olist.orders o
JOIN olist.customers c ON o.customer_id = c.customer_id
JOIN order_revenue r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;

-- Q4. Late vs on-time deliveries and review scores
SELECT 
  CASE 
    WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
    ELSE 'On time'
  END AS delivery_status,
  COUNT(*) AS total_orders,
  ROUND(AVG(r.avg_review_score), 2) AS avg_review_score
FROM olist.orders o
JOIN olist.order_review_summary r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY delivery_status;

-- Q5. Top 3 sellers per state (SP, RJ, MG) by revenue
WITH seller_revenue AS (
  SELECT 
    s.seller_state,
    s.seller_id,
    ROUND(SUM(oi.price), 2) AS revenue
  FROM olist.order_items oi
  JOIN olist.orders o ON oi.order_id = o.order_id
  JOIN olist.sellers s ON oi.seller_id = s.seller_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp < '2018-09-01'
  GROUP BY s.seller_state, s.seller_id
),
ranked AS (
  SELECT 
    seller_state,
    seller_id,
    revenue,
    RANK() OVER (PARTITION BY seller_state ORDER BY revenue DESC) AS rank_in_state
  FROM seller_revenue
)
SELECT *
FROM ranked
WHERE rank_in_state <= 3
  AND seller_state IN ('SP', 'RJ', 'MG')
ORDER BY seller_state, rank_in_state;

-- Q6. Month-over-month revenue growth
WITH monthly AS (
  SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    ROUND(SUM(oi.price), 2) AS revenue
  FROM olist.orders o
  JOIN olist.order_items oi ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp < '2018-09-01'
  GROUP BY order_month
)
SELECT 
  order_month,
  revenue,
  LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
  ROUND(
    (revenue - LAG(revenue) OVER (ORDER BY order_month)) 
    / LAG(revenue) OVER (ORDER BY order_month) * 100, 1
  ) AS growth_pct
FROM monthly
ORDER BY order_month;

-- Q7. Repeat customer rate (uses customer_unique_id, all delivered orders)
WITH customer_orders AS (
  SELECT 
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count
  FROM olist.orders o
  JOIN olist.customers c ON o.customer_id = c.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT 
  COUNT(*) AS total_customers,
  SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
  ROUND(SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS repeat_rate_pct
FROM customer_orders;