-- ============================================================
-- Healthcare Analytics Project
-- Script 03: Analysis Queries
-- Database: healthcare_project1 | Table: cleaned_healthcare
-- ============================================================

USE healthcare_project1;

-- ============================================================
-- Q1 — DESCRIPTIVE ANALYTICS
-- Business Question: How many admissions occurred per medical condition?
-- Purpose: Identify which diseases are driving the most hospital visits.
-- Insight: All 6 conditions are nearly equal (~16.6%), typical of
--          synthetic data. In real hospitals, chronic conditions like
--          hypertension and diabetes dominate admissions.
-- ============================================================

SELECT
    medical_condition,
    COUNT(*) AS total_admissions,
    ROUND(COUNT(*) * 100.0 / 55500, 1) AS percentage
FROM cleaned_healthcare
GROUP BY medical_condition
ORDER BY total_admissions DESC;

-- ============================================================
-- Q7 — DIAGNOSTIC ANALYTICS
-- Business Question: Which age group has the most hospital admissions?
-- Purpose: Identify life stages driving hospital usage —
--          critical for population health planning.
-- Uses CASE WHEN to create age groups from a continuous age column.
-- Insight: 65+ leads admissions (17,087) — realistic, elderly patients
--          have more chronic conditions and higher hospitalization rates.
--          Under 18 has highest avg billing ($28,513) but only 116 cases
--          — small sample, treat cautiously.
--          18-34 being second highest is unrealistic — young adults are
--          typically the least hospitalized group in real hospitals.
-- ============================================================

SELECT
    CASE
        WHEN age < 18  THEN 'Under 18'
        WHEN age < 35  THEN '18-34'
        WHEN age < 50  THEN '35-49'
        WHEN age < 65  THEN '50-64'
        ELSE                '65+'
    END                             AS age_group,
    COUNT(*)                        AS total_admissions,
    ROUND(AVG(billing_amount), 2)   AS avg_billing,
    ROUND(AVG(los_days), 1)         AS avg_los
FROM cleaned_healthcare
GROUP BY age_group
ORDER BY total_admissions DESC;

-- ============================================================
-- Q2 — DESCRIPTIVE ANALYTICS
-- Business Question: What is the distribution of admission types?
-- Purpose: Understand how patients arrive — planned vs crisis.
--          Hospitals use this to plan staffing and resources.
-- Insight: All 3 types are nearly equal (~33% each), typical of
--          synthetic data. In real hospitals, Elective ~50%,
--          Emergency ~35%, Urgent ~15%. A 33% emergency rate
--          would indicate serious operational pressure.
-- ============================================================

SELECT
    admission_type,
    COUNT(*) AS total_admissions,
    ROUND(COUNT(*) * 100.0 / 55500, 1) AS percentage
FROM cleaned_healthcare
GROUP BY admission_type
ORDER BY total_admissions DESC;

-- ============================================================
-- Q3 — DESCRIPTIVE ANALYTICS
-- Business Question: What is the average length of stay per medical condition?
-- Purpose: Identify which conditions require longer stays — impacts
--          bed availability, staffing, and cost planning.
-- MIN/MAX included to show the range around the average — an average
-- alone can be misleading without knowing the spread.
-- Insight: All conditions show nearly identical LOS (~15.5 days),
--          and same range (1-30 days) — synthetic data pattern.
--          In real hospitals, LOS varies significantly by condition:
--          Asthma ~2-4 days, Cancer ~5-7 days, Heart failure ~4-5 days.
-- ============================================================

SELECT
    medical_condition,
    ROUND(AVG(los_days), 1) AS avg_los_days,
    MIN(los_days)           AS min_los,
    MAX(los_days)           AS max_los
FROM cleaned_healthcare
GROUP BY medical_condition
ORDER BY avg_los_days DESC;

-- ============================================================
-- Q8 — PREDICTIVE ANALYTICS
-- Business Question: Which condition + admission type combination
--                    leads to the highest billing?
-- Purpose: Identify high-cost combinations to predict expensive cases
--          before they happen — enables proactive resource allocation.
-- Insight: Diabetes + Elective is the most expensive ($25,983).
--          Asthma + Emergency is #3 — clinically realistic as emergency
--          asthma attacks requiring ICU are genuinely expensive.
--          Real-world action: Pre-authorise insurance early, assign case
--          managers, and optimise scheduling for these combinations.
-- ============================================================

SELECT
    medical_condition,
    admission_type,
    COUNT(*)                        AS total_admissions,
    ROUND(AVG(billing_amount), 2)   AS avg_billing,
    ROUND(AVG(los_days), 1)         AS avg_los
FROM cleaned_healthcare
GROUP BY medical_condition, admission_type
ORDER BY avg_billing DESC
LIMIT 10;

-- ============================================================
-- Q9 — PREDICTIVE ANALYTICS
-- Business Question: Which patients were admitted more than once?
--                    Build a readmission risk profile.
-- Purpose: Repeat admissions are a major cost and quality indicator.
--          Hospitals are penalized by Medicare for high readmission rates.
-- Uses HAVING COUNT(*) > 1 to filter repeat patients.
-- Groups by name+age+gender+condition as proxy for patient identity
-- (no patient ID in dataset — surrogate key limitation).
-- Insight: first_admission = last_admission for all patients — same day!
--          These are duplicate records, not genuine readmissions.
--          Also found gender inconsistencies (e.g. "Nancy Glover" = Male).
--          Real-world action: Trigger de-duplication check, investigate
--          data lineage, clarify business rule for readmission (30-day standard).
-- ============================================================

SELECT
    name,
    age,
    gender,
    medical_condition,
    COUNT(*)                        AS total_admissions,
    MIN(admit_date)                 AS first_admission,
    MAX(admit_date)                 AS last_admission,
    ROUND(AVG(billing_amount), 2)   AS avg_billing
FROM cleaned_healthcare
GROUP BY name, age, gender, medical_condition
HAVING COUNT(*) > 1
ORDER BY total_admissions DESC
LIMIT 10;

-- ============================================================
-- Q10 — PRESCRIPTIVE ANALYTICS
-- Business Question: Which insurance provider + condition combination
--                    costs the most? Where should cost reduction be focused?
-- Purpose: Go beyond findings — recommend specific actions to reduce cost.
--          SUM(billing_amount) shows total financial exposure per combination.
-- Insight: Obesity is the #1 cost driver across multiple insurers:
--          Cigna+Obesity=$48.7M, Blue Cross+Obesity=$49.4M, Medicare+Obesity=$47.9M.
-- Recommended Actions:
--   1. Launch obesity management program (diet counseling, pre-surgical screening)
--   2. Negotiate care management protocol with Aetna for hypertension patients
--   3. Invest in outpatient asthma clinics to reduce expensive inpatient stays
--   4. Review discharge planning to reduce unnecessary LOS across all conditions
-- ============================================================

SELECT
    insurance_provider,
    medical_condition,
    COUNT(*)                        AS total_admissions,
    ROUND(AVG(billing_amount), 2)   AS avg_billing,
    ROUND(SUM(billing_amount), 2)   AS total_billing,
    ROUND(AVG(los_days), 1)         AS avg_los
FROM cleaned_healthcare
GROUP BY insurance_provider, medical_condition
ORDER BY avg_billing DESC
LIMIT 10;

-- ============================================================
-- Q6 — DIAGNOSTIC ANALYTICS
-- Business Question: Do patients with abnormal test results stay longer?
-- Purpose: Understand whether test result severity correlates with
--          length of stay and cost — impacts clinical resource planning.
-- Insight: All 3 test result groups show identical LOS (15.5 days)
--          and nearly identical billing — zero correlation found.
--          Real-world expectation: Abnormal → longer stays and higher cost,
--          Inconclusive → repeat tests and extended monitoring.
--          This result is a red flag — always sanity-check findings
--          against real-world clinical logic before presenting.
-- ============================================================

SELECT
    test_results,
    COUNT(*)                        AS total_admissions,
    ROUND(AVG(los_days), 1)         AS avg_los_days,
    ROUND(AVG(billing_amount), 2)   AS avg_billing
FROM cleaned_healthcare
GROUP BY test_results
ORDER BY avg_los_days DESC;

-- ============================================================
-- Q4 — DESCRIPTIVE ANALYTICS
-- Business Question: What is the average billing amount per insurance provider?
-- Purpose: Understand which insurers are associated with higher costs —
--          useful for finance teams and contract negotiations.
-- Data Quality Issue: Negative billing amounts found (e.g. -$2,008)
--          in all insurance providers — likely a synthetic data artifact.
--          In real healthcare, negatives can mean refunds/adjustments
--          but must be investigated before financial reporting.
-- Insight: All 5 insurers show nearly identical avg billing (~$25,400-$25,600).
--          In real hospitals, Medicare typically reimburses less than
--          private insurers — hospitals often lose money on Medicare patients.
-- ============================================================

SELECT
    insurance_provider,
    COUNT(*)                          AS total_admissions,
    ROUND(AVG(billing_amount), 2)     AS avg_billing,
    ROUND(MIN(billing_amount), 2)     AS min_billing,
    ROUND(MAX(billing_amount), 2)     AS max_billing
FROM cleaned_healthcare
GROUP BY insurance_provider
ORDER BY avg_billing DESC;

-- ============================================================
-- Q5 — DIAGNOSTIC ANALYTICS
-- Business Question: Which medical conditions have the highest billing amounts?
-- Purpose: Identify cost drivers beyond simple averages — includes
--          high-cost admission count (>$40K) per condition.
-- Uses CASE WHEN pattern to count admissions exceeding a threshold.
-- Insight: Cancer has the lowest avg billing ($25,162) — unrealistic
--          since cancer is among the most expensive in real hospitals.
--          Hypertension has the most high-cost admissions (1,950) —
--          driven by expensive complications like stroke or heart attack.
--          In a real project, investigate what drives hypertension >$40K.
-- ============================================================

SELECT
    medical_condition,
    ROUND(AVG(billing_amount), 2)                           AS avg_billing,
    ROUND(MAX(billing_amount), 2)                           AS max_billing,
    COUNT(CASE WHEN billing_amount > 40000 THEN 1 END)      AS high_cost_admissions
FROM cleaned_healthcare
GROUP BY medical_condition
ORDER BY avg_billing DESC;
