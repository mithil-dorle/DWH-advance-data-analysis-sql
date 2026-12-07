# 📊 Advance Data Analysis | SQL Server Sales & Customer Analytics

![SQL Server](https://img.shields.io/badge/Database-Microsoft%20SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/Language-T--SQL-blue)
![Status](https://img.shields.io/badge/Status-Completed-success)

## 📌 Project Overview
This repository contains an end-to-end data analysis and reporting project built with **T-SQL** on **Microsoft SQL Server**. 

The workflow follows two core stages:
1. **Exploratory & Advanced Data Analysis:** Investigating database structure, sales trends, cumulative growth, part-to-whole contributions, and customer/product performance.
2. **Automated Reporting Scripts:** Consolidating key metrics, KPIs, and business segmentation rules into reusable **SQL Reporting Views** ready for downstream BI tools (Power BI, Tableau, or Excel).

---

## 🏗️ Data Warehouse Dependency
All queries and reporting scripts in this repository run directly against the analytical database built in my separate Data Warehouse project:

🔗 **Data Warehouse Repository:** [[sql-data-warehouse-project]](https://github.com/mithil-dorle/sql-data-warehouse-project)

### Database & Schema Used
* **Target Database:** `[DataWarehouse]` (SQL Server)
* **Schema Layer:** `gold` (Star Schema modeled for analytics)
  * **Fact Table:** `gold.fact_sales`
  * **Dimension Tables:** `gold.dim_customers`, `gold.dim_products`

> **Prerequisite:** Before running any scripts in this repository, clone and execute the DDL and ETL scripts from [[sql-data-warehouse-project]](https://github.com/mithil-dorle/sql-data-warehouse-project) to build and populate the SQL Server database.

---

## 📂 Repository Structure
```text
├── scripts/
│   ├── 01_exploratory_analysis/
│   │   ├── 01_database_exploration.sql      # Schema, tables, columns, and date range checks
│   │   ├── 02_dimensions_exploration.sql    # Unique categories, countries, and product lines
│   │   ├── 03_measures_exploration.sql      # Core KPIs (Total Sales, Orders, Quantity, Avg Price)
│   │   └── 04_magnitude_ranking.sql         # Top/bottom performers and revenue by dimension
│   ├── 02_advanced_analysis/
│   │   ├── 05_change_over_time.sql          # Monthly and yearly sales & customer trends
│   │   ├── 06_cumulative_analysis.sql       # Running totals and moving averages
│   │   ├── 07_performance_analysis.sql      # YoY comparisons and average benchmark variance
│   │   ├── 08_part_to_whole.sql             # Category % contribution to overall revenue
│   │   └── 09_data_segmentation.sql         # Customer spending tiers and product cost brackets
│   └── 03_reporting_scripts/
│       ├── report_customers.sql             # Final Customer Report View (gold.report_customers)
│       └── report_products.sql              # Final Product Report View (gold.report_products)
├── docs/
│   └── key_findings.md                      # Summary of analytical insights & business takeaways
└── README.md
```

---

## 🛠️ Tech Stack
- Database Engine: Microsoft SQL Server
- Query Language: T-SQL (CTEs, Window Functions, Views, Date Functions, Aggregations, Conditional Logic)
- IDE: SQL Server Management Studio (SSMS)
- Version Control: Git & GitHub

---

