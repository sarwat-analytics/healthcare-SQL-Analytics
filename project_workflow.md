# SQL Analytics Project — Standard Workflow
## Healthcare Analytics Project | Claude Code + MySQL

---

## When to Use This Workflow
Use this workflow whenever you start a SQL analytics project with a flat CSV dataset.
If the data already comes from a normalized database, skip Step 3 (Normalization).

---

## Step 0 — Project Setup

- Create project folder structure on your computer:
  ```
  Project_Folder/
  ├── data/        ← raw CSV files go here
  ├── sql/         ← all .sql scripts go here
  └── report/      ← final findings and reports go here
  ```
- Create a new database in MySQL Workbench:
  ```sql
  CREATE DATABASE your_project_name;
  ```
- Import CSV into MySQL using Table Data Import Wizard:
  - Right-click Tables → Table Data Import Wizard
  - Name the staging table: raw_* (e.g. raw_healthcare)
  - Save as UTF-8 CSV format before importing to avoid encoding issues

---

## Step 1 — Data Profiling (Explore Before Cleaning)

Always explore the data before touching it. Answer these questions:

- How many rows does the dataset have?
- What are the column names and data types?
- Are there any NULL or empty values?
- How many unique values exist in key columns?
- Are there formatting issues (mixed casing, trailing characters)?
- Are dates stored as text instead of DATE type?

**Key queries to run:**
```sql
-- Row count
SELECT COUNT(*) FROM raw_table;

-- Unique values in categorical columns
SELECT COUNT(DISTINCT column_name) FROM raw_table;

-- Check for NULLs
SELECT SUM(CASE WHEN column_name IS NULL THEN 1 ELSE 0 END) AS nulls
FROM raw_table;

-- Preview data
SELECT * FROM raw_table LIMIT 10;
```

---

## Step 2 — Data Cleaning

**Golden Rule: Never modify the raw table. Always create a new cleaned_* table.**

Common cleaning tasks:
- Fix data types — convert text dates to proper DATE using STR_TO_DATE()
- Fix formatting — TRIM() removes extra spaces, fix trailing commas
- Fix casing — mixed case names (note: proper title-case fix is better done in Python)
- Round numbers — ROUND(billing_amount, 2)
- Add calculated columns — e.g. los_days using DATEDIFF()

**Template:**
```sql
DROP TABLE IF EXISTS cleaned_table;

CREATE TABLE cleaned_table AS
SELECT
    TRIM(Name)                                     AS name,
    STR_TO_DATE(`Date of Admission`, '%m/%d/%y')   AS admit_date,
    STR_TO_DATE(`Discharge Date`, '%m/%d/%y')      AS discharge_date,
    DATEDIFF(
        STR_TO_DATE(`Discharge Date`, '%m/%d/%y'),
        STR_TO_DATE(`Date of Admission`, '%m/%d/%y')
    )                                              AS los_days,
    ROUND(`Billing Amount`, 2)                     AS billing_amount,
    TRIM(TRAILING ',' FROM TRIM(Hospital))         AS hospital
FROM raw_table;
```

**Verify after cleaning:**
```sql
SELECT COUNT(*) FROM cleaned_table;         -- should match raw row count
SELECT * FROM cleaned_table LIMIT 5;        -- spot-check values
SELECT MIN(date_col), MAX(date_col) FROM cleaned_table;  -- check date range
```

---

## Step 3 — Normalization (Only for Flat File Sources)

Split the single flat table into multiple related tables.

**When to normalize:**
| Source Type              | Normalize? |
|--------------------------|------------|
| Flat CSV (single table)  | Yes        |
| Already normalized DB    | No — skip  |
| Multiple related CSVs    | Sometimes  |

**Design the schema first:**
```
patient      hospital      doctor
    └────────────┴─────────────┘
                 │
             encounter
             │   │   │
          billing  diagnosis  treatment
```

**Steps:**
1. Create each table with proper data types and primary keys
2. Populate using INSERT INTO ... SELECT DISTINCT FROM cleaned_table
3. Add foreign keys linking tables
4. Verify row counts in each table

---

## Step 4 — Analysis (All 4 Analytics Types)

### Descriptive Analytics — What happened?
- Patient counts, admissions by condition, billing totals
- Distribution of age, gender, insurance type
- Average LOS, average billing amount

### Diagnostic Analytics — Why did it happen?
- Which conditions lead to longer stays?
- Which insurance types have higher billing?
- Which admission types (Urgent/Emergency/Elective) cost more?

### Predictive Analytics — What will happen?
- Identify high-risk patient profiles
- Flag patients likely to have high billing
- Score patients based on multiple risk factors

### Prescriptive Analytics — What should we do?
- Recommend resource allocation
- Identify cost-saving opportunities
- Suggest process improvements based on data patterns

---

## Step 5 — Report

Write an executive summary covering:
- Dataset overview (source, size, date range)
- Key findings from each analytics type
- Patterns and anomalies discovered
- Recommendations for the business/hospital

Save the report in the `report/` folder.

---

## Tools Used in This Project

| Tool | Purpose |
|------|---------|
| MySQL Workbench | Run SQL scripts, browse tables visually |
| Claude Code | AI-assisted querying, direct DB connection, script generation |
| Kaggle | Source of the dataset |
| Finder / project folder | Organized file storage |

---

## Notes

- Claude Code connects directly to MySQL — no copy-pasting queries needed
- Claude Code is READ-ONLY on the database — write/modify queries must be run in MySQL Workbench
- Always save SQL scripts as numbered files: 01_data_cleaning.sql, 02_normalization.sql, etc.
- Raw data is sacred — never UPDATE or DELETE from raw_* tables
