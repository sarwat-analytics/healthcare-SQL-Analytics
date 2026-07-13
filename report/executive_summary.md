# Healthcare Analytics — Executive Summary Report
## Hospital Admissions Dataset | SQL Analytics Practice Project
**Dataset:** Kaggle Healthcare Dataset (Prasad Patil) | 55,500 records | May 2019 – May 2024
**Tools:** MySQL + Claude Code (AI-assisted analytics)
**Analyst:** Sarwat Naz

---

## Project Overview

This project analyzed 55,500 hospital admission records across 6 medical conditions,
5 insurance providers, and 3 admission types spanning 5 years. All 4 types of analytics
were applied: Descriptive, Diagnostic, Predictive, and Prescriptive.

---

## Key Findings by Analytics Type

### Descriptive Analytics — What Happened?

**Q1 — Admissions by Medical Condition**
All 6 conditions share equal admission volume (~16.6% each, ~9,200 admissions):
Arthritis, Diabetes, Hypertension, Obesity, Cancer, Asthma.
No single condition dominates — resources are spread evenly across disease categories.

**Q2 — Admission Type Distribution**
- Elective: 18,655 (33.6%)
- Urgent: 18,576 (33.5%)
- Emergency: 18,269 (32.9%)

A 33% emergency admission rate would indicate significant operational pressure
in a real hospital setting. Elective scheduling should be reviewed to free
capacity for emergency cases.

**Q3 — Average Length of Stay by Condition**
Average LOS ranges from 15.4 to 15.7 days across all conditions — no meaningful
variation. In real hospitals, LOS varies significantly (Asthma: 2–4 days,
Cancer: 5–7 days). A 15-day average across all conditions signals potential
discharge planning inefficiencies.

**Q4 — Average Billing by Insurance Provider**
| Provider | Avg Billing |
|----------|-------------|
| Medicare | $25,616 |
| Blue Cross | $25,613 |
| Aetna | $25,553 |
| Cigna | $25,526 |
| UnitedHealthcare | $25,389 |

⚠️ Data Quality Flag: Negative billing amounts found across all insurers
(min up to -$2,008). These must be investigated before financial reporting.

---

### Diagnostic Analytics — Why Did It Happen?

**Q5 — Highest Billing Conditions**
- Obesity leads avg billing ($25,806)
- Cancer has the lowest avg billing ($25,162) — clinically unrealistic
- Hypertension has the most high-cost admissions (>$40K): 1,950 cases
  → Driven by expensive complications such as stroke or heart attack

**Q6 — Test Results vs Length of Stay**
No correlation found between test result severity and LOS or billing.
All three groups (Normal, Abnormal, Inconclusive) show identical metrics.
⚠️ This is a red flag — always sanity-check results against clinical logic.

**Q7 — Admissions by Age Group**
| Age Group | Admissions |
|-----------|-----------|
| 65+ | 17,087 ✅ |
| 18–34 | 13,605 ⚠️ |
| 50–64 | 12,411 |
| 35–49 | 12,281 |
| Under 18 | 116 |

65+ leading admissions is realistic. 18–34 being second is unrealistic —
young adults are typically the least hospitalized group.
Under 18 shows highest avg billing ($28,513) but with only 116 cases,
this finding should be treated with caution.

---

### Predictive Analytics — What Might Happen?

**Q8 — Highest Billing: Condition + Admission Type Combinations**
Top combinations to watch for high-cost cases:
1. Diabetes + Elective → $25,983 avg billing
2. Obesity + Urgent → $25,925
3. Asthma + Emergency → $25,878

These combinations should trigger early insurance pre-authorization,
case manager assignment, and optimised scheduling.

**Q9 — Readmission Risk Profile**
Repeat admission analysis revealed same-day duplicate records rather than
genuine readmissions. All repeat patients show identical first and last
admission dates — indicating data quality issues rather than clinical patterns.
⚠️ De-duplication and data lineage investigation required before readmission
reporting can be trusted.

---

### Prescriptive Analytics — What Should We Do?

**Q10 — Highest Cost: Insurance + Condition Combinations**
Obesity is the #1 cost driver across multiple insurers:
- Blue Cross + Obesity: $49.4M total
- Cigna + Obesity: $48.7M total
- Medicare + Obesity: $47.9M total

**Recommended Actions:**

| Priority | Action | Target |
|----------|--------|--------|
| 1 | Launch obesity management program | Cigna, Blue Cross, Medicare patients |
| 2 | Negotiate care protocol with Aetna | Hypertension & Asthma patients |
| 3 | Invest in outpatient asthma clinics | Reduce inpatient asthma admissions |
| 4 | Review discharge planning | Reduce avg LOS from 15.5 days |
| 5 | Investigate negative billing values | Finance team — all insurers |
| 6 | De-duplicate patient records | Data engineering team |

---

## Data Quality Summary

| Issue | Impact | Recommended Action |
|-------|--------|-------------------|
| Negative billing amounts | Incorrect financial reporting | Investigate and filter |
| Duplicate admission records | Inflated readmission count | De-duplication pass |
| Mixed-case patient names | Patient matching errors | Title-case fix in Python |
| Gender inconsistencies | Reporting errors | Manual review |
| No patient ID in source | Cannot track patient journeys | Request MRN from source |

---

## Limitations

- Dataset is synthetic — patterns do not fully reflect real hospital operations
- No patient ID in source data — patient identity approximated using
  name + age + gender + blood type (surrogate key assumption)
- Readmission analysis not reliable due to duplicate records
- Negative billing amounts not cleaned before analysis

---

## Tools & Workflow Used

| Step | Tool |
|------|------|
| Dataset source | Kaggle (Healthcare Dataset — Prasad Patil) |
| Data import | MySQL Workbench — Table Data Import Wizard |
| Data cleaning | MySQL (STR_TO_DATE, TRIM, DATEDIFF, ROUND) |
| Analysis queries | Claude Code — AI-assisted SQL (direct DB connection) |
| Report generation | Claude Code |
| Script storage | /Healthcare_project_1/sql/ |

---

*Report generated with Claude Code (AI-assisted analytics)*
*Project folder: Documents/Healthcare_project_1/*
