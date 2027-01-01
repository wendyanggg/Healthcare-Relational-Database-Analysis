-- File: 01_patient_analysis.sql
-- who are the patients? What are their age and demographic patterns?

-- 1. Total patient population
SELECT
    COUNT(*) AS total_patients
FROM patients;

-- 2. Patient demographics
SELECT gender,
    COUNT(*) AS patient_count,
    ROUND(COUNT(*) * 100.0 /(SELECT COUNT(*) FROM patients), 2) AS percentage
FROM patients
GROUP BY gender
ORDER BY patient_count DESC;

-- 3. Patient age distribution
SELECT
    CASE
        WHEN age < 18 THEN 'Under 18'
        WHEN age BETWEEN 18 AND 34 THEN '18-34'
        WHEN age BETWEEN 35 AND 49 THEN '35-49'
        WHEN age BETWEEN 50 AND 64 THEN '50-64'
        ELSE '65+'
    END AS age_group,
    COUNT(*) AS patient_count
FROM (
    SELECT
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) AS age
    FROM patients
) AS patient_ages
GROUP BY
    CASE
        WHEN age < 18 THEN 'Under 18'
        WHEN age BETWEEN 18 AND 34 THEN '18-34'
        WHEN age BETWEEN 35 AND 49 THEN '35-49'
        WHEN age BETWEEN 50 AND 64 THEN '50-64'
        ELSE '65+'
    END
ORDER BY MIN(age);

