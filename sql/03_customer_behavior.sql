-- ============================================================
--  03 | Customer Behavior Analysis
--  Answers: Who are our customers and how do they shop?
-- ============================================================


-- ─── 1. Customer Lifetime Value (CLV) ────────────────────────────────────────
-- Total revenue generated per customer, ranked highest to lowest
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name                                  AS customer_name,
    c.loyalty_tier,
    c.state,
    COUNT(DISTINCT o.order_id)                                           AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS lifetime_value,
    ROUND(AVG(oi.quantity * oi.unit_price), 2)                           AS avg_order_value,
    MIN(o.order_date)                                                    AS first_order,
    MAX(o.order_date)                                                    AS last_order
FROM customers c
JOIN orders     o  ON c.customer_id  = o.customer_id
JOIN order_items oi ON o.order_id   = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id
ORDER BY lifetime_value DESC;


-- ─── 2. Revenue & Orders by Loyalty Tier ─────────────────────────────────────
SELECT
    c.loyalty_tier,
    COUNT(DISTINCT c.customer_id)                                        AS customers,
    COUNT(DISTINCT o.order_id)                                           AS total_orders,
    ROUND(AVG(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS avg_order_value,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS total_revenue
FROM customers c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.loyalty_tier
ORDER BY total_revenue DESC;


-- ─── 3. Purchase Frequency Distribution ──────────────────────────────────────
-- How many orders has each customer placed?
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS order_count
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    order_count               AS orders_placed,
    COUNT(*)                  AS num_customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct_of_customers
FROM customer_orders
GROUP BY order_count
ORDER BY order_count ASC;


-- ─── 4. Customer Age Group Analysis ──────────────────────────────────────────
SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END                                                                  AS age_group,
    COUNT(DISTINCT c.customer_id)                                        AS customers,
    COUNT(DISTINCT o.order_id)                                           AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS revenue
FROM customers c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY age_group
ORDER BY age_group;


-- ─── 5. Gender-Based Purchasing Preferences ──────────────────────────────────
SELECT
    c.gender,
    p.category,
    SUM(oi.quantity)                                                     AS units_bought,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS revenue
FROM customers   c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.gender, p.category
ORDER BY c.gender, revenue DESC;


-- ─── 6. Repeat vs One-Time Customers ─────────────────────────────────────────
SELECT
    CASE WHEN order_count = 1 THEN 'One-Time Buyer'
         ELSE 'Repeat Buyer'
    END                                                AS customer_type,
    COUNT(*)                                           AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct_of_customers
FROM (
    SELECT customer_id, COUNT(order_id) AS order_count
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY customer_id
) sub
GROUP BY customer_type;


-- ─── 7. New Customer Signups by Month ────────────────────────────────────────
SELECT
    STRFTIME('%Y-%m', signup_date) AS signup_month,
    COUNT(customer_id)             AS new_customers
FROM customers
GROUP BY signup_month
ORDER BY signup_month ASC;
