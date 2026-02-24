# 📊 Power BI Dashboard Setup Guide

This guide walks you through importing the project data into Power BI and building each dashboard visual from scratch.

---

## Step 1 — Load the Data into SQLite

1. Download and install [DB Browser for SQLite](https://sqlitebrowser.org/) (free)
2. Create a new database called `ecommerce.db`
3. Go to **File → Import → Table from CSV** and import all 4 CSV files from the `data/` folder:
   - `customers.csv`
   - `products.csv`
   - `orders.csv`
   - `order_items.csv`
4. Run `sql/01_schema.sql` to verify your table structure

---

## Step 2 — Connect Power BI to SQLite

1. Open **Power BI Desktop**
2. Click **Get Data → More → Database → ODBC**
3. Select your `ecommerce.db` file
4. In the Navigator, select all 4 tables and click **Load**

> **Alternative:** Run each query in `sql/04_powerbi_queries.sql` and export results as CSVs, then import CSVs directly into Power BI.

---

## Step 3 — Set Up Relationships (Data Model)

In Power BI, go to the **Model view** and confirm these relationships:

```
customers  ──(customer_id)──►  orders
products   ──(product_id)───►  order_items
orders     ──(order_id)─────►  order_items
```

---

## Step 4 — Build the Dashboard

### Page 1: Executive Overview
| Visual | Type | Fields |
|--------|------|--------|
| Total Revenue | Card | SUM(revenue) |
| Total Orders | Card | COUNT(order_id) |
| Avg Order Value | Card | AVERAGE(order_value) |
| Monthly Revenue | Line Chart | month → revenue |
| Revenue by Category | Donut Chart | category → revenue |
| Order Status | Pie Chart | status → count |

### Page 2: Customer Analysis
| Visual | Type | Fields |
|--------|------|--------|
| Revenue by Loyalty Tier | Bar Chart | loyalty_tier → revenue |
| Top 10 Customers | Table | customer_name, orders, lifetime_value |
| Revenue by State | Filled Map | state → revenue |
| Age Group Breakdown | Clustered Bar | age_group → orders |
| Repeat vs One-Time | Donut | customer_type → count |

### Page 3: Product Performance
| Visual | Type | Fields |
|--------|------|--------|
| Top Products by Revenue | Horizontal Bar | product_name → revenue |
| Margin % by Category | Column Chart | category → margin_pct |
| Return Rate | Bar Chart | category → return_rate_pct |
| Units Sold by Subcategory | Treemap | subcategory → units_sold |

---

## Step 5 — Add Slicers (Filters)

Add these slicers to every page so viewers can filter interactively:
- **Date Range** — order_date
- **Category** — product category
- **State** — shipping_state
- **Loyalty Tier** — loyalty_tier

---

## DAX Measures (Copy into Power BI)

```dax
Total Revenue = SUMX(order_items, order_items[quantity] * order_items[unit_price])

Gross Profit = SUMX(order_items,
    order_items[quantity] * (order_items[unit_price] - RELATED(products[unit_cost])))

Profit Margin % = DIVIDE([Gross Profit], [Total Revenue]) * 100

Avg Order Value = AVERAGEX(orders, CALCULATE([Total Revenue]))

Return Rate % = DIVIDE(
    CALCULATE(COUNTROWS(orders), orders[status] = "Returned"),
    COUNTROWS(orders)) * 100
```
