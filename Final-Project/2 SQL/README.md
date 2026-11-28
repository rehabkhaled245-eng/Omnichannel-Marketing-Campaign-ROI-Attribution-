# AdPulse_BI
# SQL Database & Data Preparation

---

##  PROJECT OVERVIEW

As part of the **AdPulse_BI – Advertising Campaign Performance Analysis** project, I worked on the SQL component using Microsoft SQL Server.

My contribution focused on database creation, relational database design, data quality assessment, data cleaning, and basic SQL analysis.

---

## 1. DATABASE CREATION & DESIGN

- Created a database named `AdPulse_BI`.
- Designed and created **6 relational tables**.
- Defined appropriate data types for each column.
- Established Primary Keys and Foreign Keys.
- Created relationships between the database tables.

### DATABASE TABLES

| Table Name | Description |
|:---|:---|
| Channels | Advertising channels and platforms |
| Campaigns | Campaign details, objectives, budgets, and dates |
| Ad_Groups | Advertising groups and audience targeting |
| Daily_Performance | Daily campaign performance metrics |
| Conversions | Customer conversions and revenue |
| Touchpoints | Customer interactions across advertising channels |

---

## 2. DATA QUALITY ASSESSMENT

Performed SQL queries to identify potential data quality issues.

### A. RECORD COUNT
- Used `COUNT(*)` to calculate the total number of records in each table.
- Reviewed the data volume across all tables.

### B. MISSING VALUES ANALYSIS
- Checked columns across all six tables.
- Used `CASE WHEN` and `IS NULL` to count missing values.
- Identified columns requiring further investigation.

### C. DUPLICATE RECORDS DETECTION
- Checked identifier columns across the tables.
- Used `GROUP BY` to group records.
- Applied `HAVING COUNT(*) > 1` to detect duplicate identifiers.

### D. NEGATIVE VALUES DETECTION

Checked negative values in:

- Spend
- Impressions
- Clicks
- Conversions
- Conversion_Value
- Planned_Budget
- Revenue

### E. DATE VALIDATION
- Checked campaigns where the end date was earlier than the start date.
- Identified invalid placeholder dates such as `1900-01-01`.

---

## 3. DATA CLEANING

Applied SQL updates to handle identified data issues:

- Used `ABS()` to convert negative values in the `Spend` column into positive values.
- Replaced invalid placeholder dates (`1900-01-01`) with `NULL`.
- Rechecked negative Spend values after applying updates.

---

##  4. SQL QUERIES & BASIC ANALYSIS

Executed SQL queries to explore campaign data and calculate basic statistics.

- Retrieved campaign records using `SELECT`.
- Filtered campaigns using `WHERE`.
- Sorted campaigns by planned budget using `ORDER BY`.
- Retrieved unique campaign statuses using `DISTINCT`.
- Calculated total campaigns using `COUNT()`.
- Calculated total planned budget using `SUM()`.
- Calculated average budget using `AVG()`.
- Identified minimum and maximum budgets using `MIN()` and `MAX()`.

---

##  TOOLS & TECHNOLOGIES

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- SQL
- Relational Database Design
- Data Quality Assessment
- Data Cleaning

---

## PROJECT SUMMARY

The SQL component involved creating a relational database with six connected tables, performing data quality checks, identifying missing values and duplicate identifiers, detecting invalid values and dates, applying selected data cleaning operations, and writing SQL queries to explore campaign data and analyze budget statistics.

---

**👩‍💻 Eman Negm Shams**

*Data Analyst | SQL | Power BI | Excel | Python*
