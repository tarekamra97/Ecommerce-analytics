-- ============================================================
--  E-Commerce Database Schema
--  Run this first to create all tables
--  Compatible with: SQLite, PostgreSQL, MySQL
-- ============================================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id   TEXT PRIMARY KEY,
    first_name    TEXT NOT NULL,
    last_name     TEXT NOT NULL,
    email         TEXT UNIQUE NOT NULL,
    gender        TEXT,
    age           INTEGER,
    city          TEXT,
    state         TEXT,
    signup_date   DATE,
    loyalty_tier  TEXT  -- Bronze, Silver, Gold, Platinum
);

CREATE TABLE IF NOT EXISTS products (
    product_id    TEXT PRIMARY KEY,
    product_name  TEXT NOT NULL,
    category      TEXT,
    subcategory   TEXT,
    unit_cost     REAL,
    unit_price    REAL,
    stock_qty     INTEGER
);

CREATE TABLE IF NOT EXISTS orders (
    order_id         TEXT PRIMARY KEY,
    customer_id      TEXT REFERENCES customers(customer_id),
    order_date       DATE NOT NULL,
    status           TEXT,   -- Delivered, Returned, Cancelled
    payment_method   TEXT,
    shipping_state   TEXT,
    discount_pct     REAL DEFAULT 0.0
);

CREATE TABLE IF NOT EXISTS order_items (
    item_id     TEXT PRIMARY KEY,
    order_id    TEXT REFERENCES orders(order_id),
    product_id  TEXT REFERENCES products(product_id),
    quantity    INTEGER NOT NULL,
    unit_price  REAL NOT NULL
);
