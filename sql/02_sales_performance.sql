-- ============================================================
--  02 | Sales Performance Analysis
--  Answers: How much are we selling, when, and where?
-- ============================================================


-- ─── 1. Total Revenue, Orders & Avg Order Value by Month ────────────────────
SELECT
    STRFTIME('%Y-%m', o.order_date)                          AS month,
    COUNT(DISTINCT o.order_id)                               AS total_orders,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)) AS gross_revenue,
    ROUND(AVG(oi.quantity * oi.unit_price), 2)               AS avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY month
ORDER BY month ASC;


-- ─── 2. Revenue by Product Category ─────────────────────────────────────────
SELECT
    p.category,
    COUNT(DISTINCT o.order_id)                                AS total_orders,
    SUM(oi.quantity)                                          AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2) AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2)        AS gross_profit
FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;


-- ─── 3. Top 10 Best-Selling Products ────────────────────────────────────────
SELECT
    p.product_name,
    p.category,
    SUM(oi.quantity)                                                   AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2) AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost))
        / NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100, 1)       AS margin_pct
FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY p.product_id
ORDER BY units_sold DESC
LIMIT 10;


-- ─── 4. Revenue by State (for Power BI Map Visual) ───────────────────────────
SELECT
    o.shipping_state                                                    AS state,
    COUNT(DISTINCT o.order_id)                                          AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)  AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY o.shipping_state
ORDER BY revenue DESC;


-- ─── 5. Order Status Breakdown ───────────────────────────────────────────────
SELECT
    status,
    COUNT(*)                                   AS order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct_of_total
FROM orders
GROUP BY status
ORDER BY order_count DESC;


-- ─── 6. Payment Method Preference ───────────────────────────────────────────
SELECT
    payment_method,
    COUNT(DISTINCT order_id)                   AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct_of_orders
FROM orders
WHERE status = 'Delivered'
GROUP BY payment_method
ORDER BY orders DESC;
