# 📦 E-Commerce Sales & Customer Analytics

A data analytics project analyzing e-commerce sales performance and customer behavior using **SQL** and **Power BI**. Includes a full relational dataset, business intelligence queries, and a step-by-step Power BI dashboard guide.

---

## 📐 Project Overview

```
data/ (CSV files)
      │
      ▼
 01_schema.sql         → Create relational database tables
      │
      ▼
 02_sales_performance  → Revenue, top products, state breakdown
 03_customer_behavior  → CLV, loyalty tiers, age groups, churn signals
      │
      ▼
 04_powerbi_queries    → 7 Power BI-ready result sets
      │
      ▼
 Power BI Dashboard    → 3-page interactive dashboard
```

---

## 📁 Project Structure

```
ecommerce-analytics/
├── data/
│   ├── customers.csv          # 20 customers with demographics & loyalty tier
│   ├── products.csv           # 20 products across 6 categories
│   ├── orders.csv             # 60 orders (Jan–Jun 2024)
│   └── order_items.csv        # 110 line items linked to orders & products
├── sql/
│   ├── 01_schema.sql          # Database schema (tables + relationships)
│   ├── 02_sales_performance.sql  # Sales KPIs and revenue breakdowns
│   ├── 03_customer_behavior.sql  # Customer segmentation and CLV
│   └── 04_powerbi_queries.sql    # 7 queries ready to import into Power BI
├── docs/
│   └── powerbi_setup_guide.md    # Step-by-step Power BI dashboard guide
└── README.md
```

---

## 🗃️ Data Model

```
customers ──────────────────► orders ──────────────► order_items
(customer_id)                 (order_id)              (item_id)
                                                          │
products ◄────────────────────────────────────────────────┘
(product_id)
```

**Tables:**
- `customers` — Demographics, city/state, loyalty tier (Bronze → Platinum)
- `products` — Category, subcategory, cost, price, and stock
- `orders` — Date, status, payment method, discount, shipping state
- `order_items` — Individual products per order with quantity and price

---

## 📊 SQL Analysis Modules

### 02 — Sales Performance
- Monthly revenue, orders, and average order value
- Revenue and gross profit by product category
- Top 10 best-selling products with margin %
- Revenue by state (Power BI map-ready)
- Order status breakdown (Delivered / Returned / Cancelled)
- Payment method distribution

### 03 — Customer Behavior
- Customer Lifetime Value (CLV) ranking
- Revenue by loyalty tier
- Purchase frequency distribution
- Age group revenue segmentation (18–25, 26–35, 36–45, 46–60)
- Gender-based category preferences
- Repeat vs. one-time buyer breakdown
- New customer signup trend by month

### 04 — Power BI Ready
7 pre-built queries formatted for direct import into Power BI as tables for cards, charts, maps, and tables.

---

## 🚀 Getting Started

### Option A — SQLite (Recommended)
1. Install [DB Browser for SQLite](https://sqlitebrowser.org/)
2. Create a new database → import all 4 CSVs from `data/`
3. Run `sql/01_schema.sql` to validate structure
4. Run any query from `sql/02_*` through `sql/04_*`

### Option B — Run in PostgreSQL / MySQL
The SQL is compatible with minor dialect adjustments:
- Replace `STRFTIME('%Y-%m', date)` with `TO_CHAR(date, 'YYYY-MM')` for PostgreSQL
- `NULLIF()` and `OVER()` window functions work on both

---

## 📈 Power BI Dashboard

See [`docs/powerbi_setup_guide.md`](docs/powerbi_setup_guide.md) for a complete guide including:
- How to connect Power BI to the data
- Which visual to use for each query result
- 5 DAX measures for calculated KPIs
- Slicer setup for interactive filtering

**Dashboard Pages:**
1. **Executive Overview** — Revenue, orders, category breakdown, monthly trend
2. **Customer Analysis** — Loyalty tiers, CLV, geographic map, age groups
3. **Product Performance** — Top products, margin analysis, return rates

---

## 🛠️ Tech Stack

| Tool | Purpose |
|------|---------|
| SQL (SQLite) | Data storage and analysis queries |
| Power BI Desktop | Interactive dashboard and visualization |
| DB Browser for SQLite | Local database management |
| CSV | Raw data format |

---

## 📈 Future Improvements
- [ ] Add Python script to auto-generate synthetic data at scale (10k+ rows)
- [ ] Build Tableau version of the dashboard
- [ ] Add cohort retention analysis (month-over-month customer return rate)
- [ ] Connect to a cloud database (AWS RDS or Google BigQuery)

---

## 📄 License
MIT License
