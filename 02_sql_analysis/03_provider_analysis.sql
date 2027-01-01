-- File: 03_provider_analysis.sql
-- Completed appointments by provider

-- 1. Total providers
SELECT
    COUNT(*) AS total_providers
FROM providers;


-- 2. Provider distribution by specialty
SELECT
    specialty,
    COUNT(*) AS provider_count
FROM providers
GROUP BY specialty
ORDER BY provider_count DESC;


-- 3. Completed appointments by provider
SELECT
    p.provider_id,
    p.first_name,
    p.last_name,
    p.specialty,
    COUNT(a.appointment_id) AS completed_appointments
FROM providers p
LEFT JOIN appointments a
    ON p.provider_id = a.provider_id
    AND a.appointment_status = 'Completed'
GROUP BY
    p.provider_id,
    p.first_name,
    p.last_name,
    p.specialty
ORDER BY completed_appointments DESC;


-- 4. Appointment status by provider
SELECT
    p.provider_id,
    p.first_name,
    p.last_name,
    a.appointment_status,
    COUNT(*) AS total_appointments
FROM providers p
INNER JOIN appointments a
    ON p.provider_id = a.provider_id
GROUP BY
    p.provider_id,
    p.first_name,
    p.last_name,
    a.appointment_status
ORDER BY p.provider_id, total_appointments DESC;


-- 5. Average appointment duration by provider
SELECT
    p.provider_id,
    p.first_name,
    p.last_name,
    ROUND(AVG(a.appointment_duration), 2) AS avg_duration_minutes
FROM providers p
INNER JOIN appointments a
    ON p.provider_id = a.provider_id
WHERE a.appointment_status = 'Completed'
GROUP BY
    p.provider_id,
    p.first_name,
    p.last_name
ORDER BY avg_duration_minutes DESC;