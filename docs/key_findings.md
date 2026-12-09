# 📈 Key Analytical Findings & Business Insights

**Database:** `DataWarehouse` (`gold` schema)    
**Related Scripts:** `scripts/01_exploratory_analysis/`, `scripts/02_advanced_analysis/`, `scripts/03_reporting_scripts/`

---

## 1. Executive Summary
A high-level snapshot of overall business performance derived from `gold.fact_sales`:

| Metric | Value | Notes / Context |
| :--- | :--- | :--- |
| **Total Sales** | `$29,356,250` | sales across all active years |
| **Total Orders** | `27,659` | Distinct orders placed |
| **Total Units Sold** | `60,423` | Total item quantity across all orders |
| **Average Order Value (AOV)** | `$486` | Total Revenue / Total Orders |
| **Total Customers** | `18,484` | Customers with at least 1 completed order |
| **Total Products** | `295` | Distinct SKUs sold during the period |

---

## 2. Sales Trends & Growth Over Time
*Source scripts: `05_change_over_time.sql`, `06_cumulative_analysis.sql`, `07_performance_analysis.sql`*

* **Year-over-Year (YoY) Trajectory:**
  * **2010:** `$43,419` in revenue across `14` orders.
  * **2011:** `$7,075,088` across `2,216` orders).
  * **2012:** `$5,842,231` across `3,397` orders).
  * **2013:** `$16,344,878` across `17,327` orders).

---

## 3. Product Performance 
*Source scripts: `04_magnitude_ranking.sql`, `08_part_to_whole.sql`, `report_products.sql` (`gold.report_products`)*

### Category Revenue Breakdown (Part-to-Whole)
| Category | Total Revenue | % of Total Sales | Total Orders | Avg Selling Price (ASP) |
| :--- | :--- | :--- | :--- | :--- |
| **Bikes** | `$28,311,657` | `96.46%` | `15,203` | `$1826.24` |
| **Accessories** | `$699,909` | `2.38%` | `18,205` | `$19.39` |
| **Clothing** | `$339,692` | `1.16%` | `7,460` | `$37.31` |

---

## 4. Customer Segmentation
*Source scripts: `04_magnitude_ranking.sql`, `09_data_segmentation.sql`, `report_customers.sql` (`gold.report_customers`)*

### Customer Value Tiers (`gold.report_customers`)
| Segment | Criteria | Customer Count | % of Customer Base | Revenue Contribution |
| :--- | :--- | :--- | :--- | :--- |
| **VIP** | Lifespan ≥ 12 mos & Spend > `$5,000` | `1,653` | `8.94%` | **`36.66%`** |
| **Regular** | Lifespan ≥ 12 mos & Spend ≤ `$5,000` | `2,200` | `11.90%` | **`25.57%`** |
| **New** | Lifespan < 12 mos | `14,629` | `79.15%` | **`37.77%`** |

---

## 5. Actionable Business Recommendations

1. **Protect & Retain At-Risk VIP Customers:**  
   Launch a targeted re-engagement campaign for VIP customers filtered from `gold.report_customers` where `customer_segment = 'VIP'` and `recency >= 12` months.
2. **Double Down on High-Margin Core Categories:**  
   Prioritize inventory availability and ad spend for **Bikes**, which drives **`96.46%`** of total revenue, while bundling **Accessories, clothing** at checkout to lift AOV.
3. **Rationalize Underperforming SKUs:**  
   Review the `6` products flagged as `Low-Performer` in `gold.report_products` with high `recency` for clearance discounting or discontinuation.
4. **Convert "New" Customers into "Regular/VIP" Tiers:**  
   Introduce a second-purchase incentive within the first **`30–60` days** of initial order date to improve 12-month customer lifespan retention.

---

## 6. Traceability Matrix (SQL Scripts to Insights)
| Report Section | Primary SQL Script(s) | Database Objects Queried |
| :--- | :--- | :--- |
| Executive KPIs | `03_measures_exploration.sql` | `gold.fact_sales` |
| Sales & YoY Growth | `05_change_over_time.sql`, `07_performance_analysis.sql` | `gold.fact_sales` |
| Product Insights | `08_part_to_whole.sql`, `report_products.sql` | `gold.report_products` |
| Customer Insights | `09_data_segmentation.sql`, `report_customers.sql` | `gold.report_customers` |
