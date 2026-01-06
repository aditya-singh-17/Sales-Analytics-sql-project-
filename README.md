

# Sales & Customer Analytics – SQL Data Analysis Project

## Overview

This project is a **comprehensive SQL-based data analysis solution** built on a dimensional data model.
It performs **time-series analysis, performance benchmarking, segmentation, and reporting** using transactional sales data and related dimension tables.

The analysis is designed to support **business decision-making** by answering questions related to sales trends, product performance, customer behavior, and revenue distribution.

---

## Data Model

The project operates on a **star schema** consisting of:

* `gold.fact_sales` – transactional sales data
* `gold.dim_products` – product attributes
* `gold.dim_customers` – customer attributes

### Key Fields Used

* `order_date`
* `sales_amount`
* `price`
* `quantity`
* `product_key`
* `customer_key`
* `category`
* `cost`

---

## Analysis Components

### 1. Time-Series Sales Trend Analysis

**Yearly Sales Trend**

* Aggregates total sales per year
* Identifies years of business activity and long-term growth patterns

**Monthly Sales Trend**

* Calculates total sales by month
* Uses `DATETRUNC` to correctly group by month and year
* Ensures chronological accuracy across multiple years

---

### 2. Monthly Sales with Running Total and Moving Average

This section computes:

* Monthly total sales
* Running cumulative sales over time
* Moving average of product prices

**Techniques Used**

* Window functions (`SUM() OVER`, `AVG() OVER`)
* Ordered analytical windows
* Subqueries for clean aggregation

This enables:

* Revenue growth tracking
* Trend smoothing
* Identification of sales momentum changes

---

### 3. Product Performance Analysis (Year-over-Year)

Evaluates product performance using multiple benchmarks:

* Current year sales per product
* Average sales of each product across all years
* Year-over-year sales comparison using `LAG()`

Each product-year record is classified as:

* Above or below average performance
* Increasing, decreasing, or stable compared to the previous year

**Key SQL Concepts**

* Common Table Expressions (CTEs)
* Window functions
* Conditional logic with `CASE`

---

### 4. Part-to-Whole (Category Contribution) Analysis

Analyzes how each product category contributes to overall revenue:

* Calculates total sales per category
* Computes overall sales using window aggregation
* Derives percentage contribution of each category

This helps identify:

* High-impact categories
* Revenue concentration risks

---

### 5. Product Cost-Based Segmentation

Segments products into cost ranges:

* Below 100
* 100–500
* 500–1000
* Above 1000

Counts the number of products in each range to understand:

* Product portfolio distribution
* Pricing strategy balance

---

### 6. Customer Segmentation Based on Spending & Lifespan

Customers are segmented using:

* Total spending
* Relationship duration (lifespan in months)

Segments:

* **VIP**: Long-term customers with high spending
* **Regular**: Long-term customers with moderate spending
* **New**: Recently acquired customers

This segmentation supports:

* Targeted marketing strategies
* Customer retention analysis

---

## Customer Reporting View

### `gold.report_customers`

A **production-ready analytical view** is created to consolidate customer insights.

#### Base Layer

* Joins fact and dimension tables
* Computes customer age
* Filters valid orders

#### Aggregation Layer

* Total orders
* Total sales
* Product diversity
* Customer lifespan

#### Final Metrics

* Age group classification
* Customer segment
* Average order value
* Average monthly spend
* Last purchase date

This view is designed for:

* BI tools
* Dashboards
* Business reporting
* Advanced analytics

---

## SQL Techniques Demonstrated

* Aggregations (`SUM`, `AVG`, `COUNT`)
* Window functions (`OVER`, `LAG`)
* Time functions (`YEAR`, `MONTH`, `DATETRUNC`, `DATEDIFF`)
* CTEs for modular query design
* Conditional logic with `CASE`
* Analytical views for reporting

---

## How to Use

1. Ensure the `gold` schema and required tables exist
2. Execute the script in a SQL environment supporting window functions
3. Query `gold.report_customers` for customer-level insights

---

## Business Value

This project demonstrates how SQL can be used to:

* Transform raw transactional data into actionable insights
* Support sales performance tracking
* Enable customer and product segmentation
* Build reusable analytical reporting layers

---

## Author

Aditya Singh

