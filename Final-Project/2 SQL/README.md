# AdPulse_BI – SQL Database & Data Preparation

## Project Overview
As part of the **AdPulse_BI – Advertising Campaign Performance Analysis** project, I worked on the SQL component using **Microsoft SQL Server**. 

My contribution focused on relational database design, database creation, data quality assessment, data cleaning, and exploratory SQL analysis.

---

## 1. Database Creation & Design
- Created a relational database named `AdPulse_BI`.
- Designed and implemented **6 connected tables** with appropriate data types.
- Established **Primary Keys (PK)** and **Foreign Keys (FK)** to enforce referential integrity.

### Database Schema
| Table Name | Description |
| :--- | :--- |
| `Channels` | Advertising channels and platforms (Google Ads, Facebook, TikTok, etc.) |
| `Campaigns` | Campaign details, objectives, planned budgets, and start/end dates |
| `Ad_Groups` | Advertising groups and audience targeting parameters |
| `Daily_Performance` | Daily campaign performance metrics (impressions, clicks, spend) |
| `Conversions` | Customer conversions and generated revenue |
| `Touchpoints` | Customer interactions across advertising channels |

---

## 2. Data Quality Assessment
Executed diagnostic SQL queries across all six tables to identify anomalies before analysis:
- **Record Count:** Used `COUNT(*)` to verify data volume across all tables.
- **Missing Values Analysis:** Used `CASE WHEN` and `IS NULL` to count missing values per column.
- **Duplicate Records Detection:** Grouped identifier columns using `GROUP BY` and filtered with `HAVING COUNT(*) > 1`.
- **Negative Values Detection:** Audited financial and metric columns (`Spend`, `Impressions`, `Clicks`, `Conversions`, `Conversion_Value`, `Planned_Budget`, `Revenue`) for invalid negative entries.
- **Date Validation:** Flagged logical inconsistencies where `End_Date < Start_Date` and identified placeholder dates (`1900-01-01`).

---

## 3. Data Cleaning
Applied SQL `UPDATE` operations to resolve detected anomalies:
- Standardized negative entries in the `Spend` column using `ABS()`.
- Replaced invalid placeholder dates (`1900-01-01`) with `NULL`.
- Re-ran validation queries post-cleaning to confirm zero remaining negative `Spend` values.

---

## 4. SQL Queries & Exploratory Analysis
Wrote analytical queries to explore campaign performance and budget distribution:
- Filtered and sorted campaign records using `SELECT`, `WHERE`, and `ORDER BY`.
- Extracted unique campaign statuses using `DISTINCT`.
- Computed aggregate budget metrics (`COUNT()`, `SUM()`, `AVG()`, `MIN()`, `MAX()`) on `Planned_Budget`.

---

## Tools & Technologies
- **Database Engine:** Microsoft SQL Server
- **Environment:** SQL Server Management Studio (SSMS)
- **Core Skills:** T-SQL, Relational Database Modeling, Data Quality Auditing, Data Cleaning

---

## Summary
The SQL component established a clean, normalized 6-table relational foundation for **AdPulse_BI**, ensuring data integrity through systematic quality checks, targeted cleaning updates, and baseline budget aggregations ready for Python preprocessing and Power BI visualization.
