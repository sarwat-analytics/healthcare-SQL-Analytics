USE healthcare_project1;

ALTER TABLE cleaned_healthcare
RENAME COLUMN encounter_id TO admission_id;

-- Verify
SELECT admission_id, name, medical_condition FROM cleaned_healthcare LIMIT 3;
