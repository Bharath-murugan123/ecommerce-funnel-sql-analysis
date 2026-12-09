# E-Commerce Funnel, Cohort Retention & Revenue Leakage Analysis

## Project Overview

This project uses **MySQL** to analyze e-commerce customer behaviour, purchasing patterns, conversion rates, customer retention, and revenue leakage.

The objective is to transform raw e-commerce data into meaningful business insights using SQL queries.

## Technologies Used

- MySQL 8.0
- MySQL Workbench
- SQL

## Database Schema

The project contains four relational tables:

1. **users** – Stores customer information, signup dates, countries, and acquisition channels.
2. **events** – Tracks customer activities such as session starts, adding products to carts, and checkout initiation.
3. **orders** – Stores order details, amounts, and order statuses.
4. **payments** – Stores payment details and payment statuses.

## Key SQL Concepts Applied

- Database and table creation
- Primary keys and foreign keys
- Constraints and data validation
- INSERT, SELECT, WHERE, ORDER BY
- Aggregate functions: COUNT, SUM
- GROUP BY and HAVING
- INNER JOIN and LEFT JOIN
- Common Table Expressions (CTEs)
- CASE statements
- Subqueries
- Views
- Indexing
- Date functions
- Data quality checks

## Business Analysis

### 1. Conversion Funnel Analysis
Analyzed customer movement from website sessions to cart additions, checkout, and successful purchases.

### 2. Revenue Leakage Analysis
Identified cancelled orders and failed payments to understand potentially lost revenue.

### 3. Cohort Retention Analysis
Grouped customers by their first successful purchase month and analyzed their subsequent purchasing activity.

### 4. Acquisition Channel Analysis
Compared customer acquisition channels based on total users, paying users, and revenue.

### 5. Monthly Revenue Analysis
Analyzed successful order revenue across different months.

## Key Findings from Sample Data

- Total registered users: 6
- Total successful revenue: ₹9,498
- Successful paying customers: 3
- Cancelled orders: 1
- Revenue associated with the cancelled order: ₹1,299
- Organic Search generated the highest revenue among the sample acquisition channels.

*Note: This project uses a small, manually created sample dataset for learning and demonstration. These findings should not be treated as real-world business benchmarks.*

## Project Structure

```text
ecommerce-funnel-sql-analysis/
│
├── ecommerce_funnel_analysis.sql
└── README.md
```

## How to Run the Project

1. Install MySQL Server 8.0 or later.
2. Open MySQL Workbench.
3. Open `ecommerce_funnel_analysis.sql`.
4. Execute the SQL statements in the appropriate order.
5. Explore the analysis queries and their results.

## Learning Outcomes

Through this project, I gained practical experience in relational database management, SQL querying, data analysis, customer funnel analysis, revenue analysis, and extracting business insights from structured data.

## Author

**Bharath M.**

Final-Year B.E. Computer Science and Engineering Student

GitHub: [Bharath-murugan123](https://github.com/Bharath-murugan123)