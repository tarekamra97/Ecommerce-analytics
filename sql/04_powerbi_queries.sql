-- ============================================================
--  04 | Power BI Ready Views & KPI Queries
--  Import results of these queries directly into Power BI
--  as data sources for your dashboard visuals
-- ============================================================


-- ─── KPI 1: Executive Summary Card Metrics ────────────────────────────────────
-- Load this as "KPI_Summary" table in Power BI
SELECT
    COUNT(DISTINCT o.order_id)                                           AS total_orders,
    COUNT(DISTINCT o.customer_id)                                        AS unique_customers,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS total_revenue,
    ROUND(AVG(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS avg_order_value,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2)           AS total_gross_profit,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost))
        / NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100, 1)         AS overall_margin_pct
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status = 'Delivered';


-- ─── KPI 2: Monthly Revenue Trend (Line Chart) ────────────────────────────────
-- Load as "Monthly_Trend" → Line Chart in Power BI
SELECT
    STRFTIME('%Y-%m', o.order_date)                                      AS month,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2)           AS gross_profit,
    COUNT(DISTINCT o.order_id)                                           AS orders
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY month
ORDER BY month;


-- ─── KPI 3: Category Revenue (Donut / Bar Chart) ──────────────────────────────
-- Load as "Category_Revenue" → Donut or Stacked Bar in Power BI
SELECT
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS revenue,
    SUM(oi.quantity)                                                     AS units_sold,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost))
        / NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100, 1)         AS margin_pct
FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;


-- ─── KPI 4: Loyalty Tier Revenue (Clustered Bar) ──────────────────────────────
-- Load as "Tier_Revenue" → Clustered Bar Chart in Power BI
SELECT
    c.loyalty_tier,
    COUNT(DISTINCT c.customer_id)                                        AS customers,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS revenue,
    ROUND(AVG(oi.quantity * oi.unit_price), 2)                           AS avg_order_value
FROM customers   c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.loyalty_tier
ORDER BY CASE c.loyalty_tier
    WHEN 'Platinum' THEN 1
    WHEN 'Gold'     THEN 2
    WHEN 'Silver'   THEN 3
    WHEN 'Bronze'   THEN 4
END;


-- ─── KPI 5: State Revenue Map (Filled Map Visual) ─────────────────────────────
-- Load as "State_Revenue" → Filled Map in Power BI (use "state" as location)
SELECT
    o.shipping_state                                                     AS state,
    COUNT(DISTINCT o.order_id)                                           AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY o.shipping_state
ORDER BY revenue DESC;


-- ─── KPI 6: Top 10 Customers Table (Table Visual) ─────────────────────────────
-- Load as "Top_Customers" → Table or Matrix in Power BI
SELECT
    c.first_name || ' ' || c.last_name                                   AS customer_name,
    c.loyalty_tier,
    c.state,
    COUNT(DISTINCT o.order_id)                                           AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct)), 2)   AS lifetime_value
FROM customers   c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id
ORDER BY lifetime_value DESC
LIMIT 10;


-- ─── KPI 7: Return Rate by Category ───────────────────────────────────────────
-- Load as "Return_Rate" → Bar Chart in Power BI
SELECT
    p.category,
    COUNT(CASE WHEN o.status = 'Delivered' THEN 1 END)  AS delivered,
    COUNT(CASE WHEN o.status = 'Returned'  THEN 1 END)  AS returned,
    ROUND(COUNT(CASE WHEN o.status = 'Returned' THEN 1 END) * 100.0
        / NULLIF(COUNT(*), 0), 1)                        AS return_rate_pct
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;
