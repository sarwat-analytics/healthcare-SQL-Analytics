# Healthcare SQL Analytics Project
### AI-Assisted Data Analytics | MySQL + Claude Code

---

## Project Overview

An end-to-end SQL analytics project analyzing **55,500 hospital admission records** from a real-world Kaggle dataset. This project demonstrates how a healthcare data analyst uses SQL and AI tools to answer business questions, identify data quality issues, and generate actionable recommendations.

**Key highlight:** Claude Code (AI) connects directly to MySQL — no copy-pasting queries. This reflects modern AI-assisted analytics workflows used in healthcare organizations today.

---

## Tools & Technologies

| Tool | Purpose |
|------|---------|
| MySQL | Database, data cleaning, analysis queries |
| MySQL Workbench | SQL script execution, table management |
| Claude Code | AI co-pilot — direct MySQL connection, query generation, result interpretation |
| VS Code | Script editing, report viewing |

---

## Dataset

- **Source:** Kaggle — Healthcare Dataset (Prasad Patil)
- **Size:** 55,500 rows × 15 columns
- **Period:** May 2019 – May 2024
- **Columns:** Patient name, age, gender, blood type, medical condition, admission/discharge dates, hospital, doctor, insurance provider, billing amount, room number, admission type, medication, test results

> The CSV file is not included in this repo. Download it from Kaggle by searching **"healthcare dataset prasad patil"** and place it in the `data/` folder.

---

## Project Structure

```
Healthcare_project_1/
├── README.md
├── project_workflow.md          ← Standard SQL analytics project workflow guide
├── data/                        ← Place downloaded CSV here
├── sql/
│   ├── 01_data_cleaning.sql    ← Import, clean, fix dates, calculate LOS
│   ├── 02_rename_column.sql    ← Rename auto-generated column to admission_id
│   └── 03_analysis.sql         ← All 10 business questions with descriptions
└── report/
    └── executive_summary.md    ← Full findings and recommendations report
```

---

## Data Cleaning Steps

The raw CSV was imported as a staging table (`raw_healthcare`) and cleaned into `cleaned_healthcare`:

- Converted date columns from text `M/D/YY` → proper `DATE` format using `STR_TO_DATE()`
- Calculated `los_days` (Length of Stay) using `DATEDIFF()`
- Applied `TRIM()` to remove extra whitespace
- Removed trailing commas from hospital names
- Rounded billing amounts to 2 decimal places
- Identified negative billing values as a data quality flag

---

## Business Questions Answered

### Descriptive Analytics — What Happened?
1. How many admissions occurred per medical condition?
2. What is the distribution of admission types (Urgent / Emergency / Elective)?
3. What is the average length of stay per medical condition?
4. What is the average billing amount per insurance provider?

### Diagnostic Analytics — Why Did It Happen?
5. Which medical conditions have the highest billing amounts?
6. Do patients with abnormal test results stay longer in hospital?
7. Which age group has the most hospital admissions?

### Predictive Analytics — What Might Happen?
8. Which condition + admission type combination leads to the highest billing?
9. Which patients were admitted more than once? (Readmission risk profile)

### Prescriptive Analytics — What Should We Do?
10. Which insurance provider + condition combination costs the most? Where should cost reduction be focused?

---

## Key Findings

- **Obesity** is the #1 cost driver across multiple insurers (Blue Cross + Obesity = $49.4M total)
- **65+ age group** leads hospital admissions — consistent with real-world patterns
- **Diabetes + Elective** admission is the highest billing combination ($25,983 avg)
- **Hypertension** has the most high-cost admissions (>$40K) — driven by expensive complications
- **No correlation** found between test result severity and LOS — flagged as data quality concern
- **Negative billing values** found across all insurance providers — requires finance team investigation

---

## Data Quality Issues Identified

| Issue | Recommended Action |
|-------|-------------------|
| Negative billing amounts | Investigate and filter before financial reporting |
| Duplicate admission records (same date) | De-duplication pass required |
| Mixed-case patient names ("Bobby JacksOn") | Title-case fix in Python (Phase 2) |
| Gender inconsistencies | Manual review |
| No patient ID in source data | Request MRN from data source |

---

## SQL Concepts Used

- `SELECT`, `WHERE`, `GROUP BY`, `ORDER BY`, `HAVING`
- `JOIN` (INNER, LEFT)
- Subqueries (in FROM clause)
- `CASE WHEN` — age grouping, conditional counting
- `STR_TO_DATE()` — date conversion
- `DATEDIFF()` — length of stay calculation
- `COUNT()`, `SUM()`, `AVG()`, `MIN()`, `MAX()`, `ROUND()`
- `TRIM()`, `GROUP_CONCAT()`

---

## How to Reproduce

1. Download the dataset from Kaggle ("healthcare dataset prasad patil") and save as CSV
2. Create database in MySQL: `CREATE DATABASE healthcare_project1;`
3. Import CSV using MySQL Workbench Table Data Import Wizard → table name: `raw_healthcare`
4. Run scripts in order:
   - `sql/01_data_cleaning.sql`
   - `sql/02_rename_column.sql`
   - `sql/03_analysis.sql` (run each query individually using Cmd+Shift+Enter)

---

## Learning Context

This project is part of a personalized **10-Week Healthcare Data Analytics** learning path combining two ELVTR courses by Jesse Andrist (Director of Data & Analytics, Mayo Clinic Rochester).

**Phase completed:** Week 2 — Healthcare Data Structures + SQL

**Next phases:** Advanced SQL (CTEs, Window Functions, BigQuery) → Statistics → Python + ML → Visualization → Capstone

---

*Built with Claude Code — AI-assisted SQL analytics*
