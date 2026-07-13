-- ============================================================
-- Healthcare Analytics Project
-- Script 01: Data Cleaning
-- Database: healthcare_project1
-- Source table: raw_healthcare (55,500 rows, imported from CSV)
-- Output table: cleaned_healthcare
-- ============================================================
-- Strategy: Never modify raw data. Create a new cleaned table.
-- Known issue: Name/Doctor/Hospital mixed casing (e.g. "Bobby JacksOn")
--              Proper title-case fix requires Python (handled in Week 5).
--              This script applies TRIM() as a minimum fix.
-- ============================================================

USE healthcare_project1;

-- Drop cleaned table if re-running this script
DROP TABLE IF EXISTS cleaned_healthcare;

-- Create cleaned table with all fixes applied
CREATE TABLE cleaned_healthcare AS
SELECT
    -- Patient info: TRIM whitespace from text fields
    TRIM(Name)                                                      AS name,
    Age                                                             AS age,
    TRIM(Gender)                                                    AS gender,
    TRIM(`Blood Type`)                                              AS blood_type,
    TRIM(`Medical Condition`)                                       AS medical_condition,

    -- Dates: convert from text "M/D/YY" to proper DATE format
    STR_TO_DATE(`Date of Admission`, '%m/%d/%y')                   AS admit_date,
    STR_TO_DATE(`Discharge Date`, '%m/%d/%y')                      AS discharge_date,

    -- Calculate Length of Stay (LOS) in days
    DATEDIFF(
        STR_TO_DATE(`Discharge Date`, '%m/%d/%y'),
        STR_TO_DATE(`Date of Admission`, '%m/%d/%y')
    )                                                               AS los_days,

    -- Hospital: TRIM + remove trailing commas
    TRIM(TRAILING ',' FROM TRIM(Hospital))                         AS hospital,

    -- Doctor: TRIM whitespace
    TRIM(Doctor)                                                    AS doctor,

    -- Insurance & billing
    TRIM(`Insurance Provider`)                                      AS insurance_provider,
    ROUND(`Billing Amount`, 2)                                      AS billing_amount,

    -- Encounter details
    `Room Number`                                                   AS room_number,
    TRIM(`Admission Type`)                                          AS admission_type,
    TRIM(Medication)                                                AS medication,
    TRIM(`Test Results`)                                            AS test_results

FROM raw_healthcare;

-- ============================================================
-- Verify the cleaned table
-- ============================================================

-- Check row count (should be 55,500)
SELECT COUNT(*) AS total_rows FROM cleaned_healthcare;

-- Preview first 5 rows
SELECT * FROM cleaned_healthcare LIMIT 5;

-- Confirm dates are now proper DATE type (not text)
SELECT admit_date, discharge_date, los_days FROM cleaned_healthcare LIMIT 5;
