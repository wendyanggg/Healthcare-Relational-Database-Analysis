-- File: data_quality_checks.sql
-- Make sure the data is consistent, accurate, and reliable
-- Expected: 0 rows returned

-- 1. Verify table record counts
SELECT 'patients' AS table_name, COUNT(*) AS total_records FROM patients
UNION ALL
SELECT 'providers', COUNT(*) FROM providers
UNION ALL
SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions

UNION ALL
SELECT 'insurance_providers', COUNT(*) FROM insurance_providers;


-- 2. Check for duplicate patient IDs
SELECT
    patient_id,
    COUNT(*) AS duplicate_count
FROM patients
GROUP BY patient_id
HAVING COUNT(*) > 1;


-- 3. Check for appointments with invalid patient references
SELECT a.*
FROM appointments a
LEFT JOIN patients p
    ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL;


-- 4. Check for appointments with invalid provider references
SELECT a.*
FROM appointments a
LEFT JOIN providers p
    ON a.provider_id = p.provider_id
WHERE p.provider_id IS NULL;


-- 5. Check for transactions with invalid appointment references
SELECT t.*
FROM transactions t
LEFT JOIN appointments a
    ON t.appointment_id = a.appointment_id
WHERE a.appointment_id IS NULL;


-- 6. Check insurance assignment consistency
SELECT *
FROM transactions
WHERE
    (payer_type = 'Insurance' AND insurance_id IS NULL)
    OR
    (payer_type = 'Patient' AND insurance_id IS NOT NULL);


-- 7. Check for invalid payment statuses
SELECT *
FROM transactions
WHERE payment_status NOT IN ('Paid', 'Pending', 'Denied');


-- 8. Check for invalid appointment statuses
SELECT *
FROM appointments
WHERE appointment_status NOT IN (
    'Completed',
    'Cancelled',
    'No-show',
    'Scheduled'
);


-- 9. Check for negative transaction amounts
SELECT *
FROM transactions
WHERE amount < 0;


-- 10. Check for missing patient birth dates
SELECT *
FROM patients
WHERE date_of_birth IS NULL;