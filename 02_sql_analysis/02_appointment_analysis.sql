-- File: 02_appointment_analysis.sql
-- Appointment volume by type, appointment status, monthly appointment volume

-- 1. Total appointments
SELECT
    COUNT(*) AS total_appointments
FROM appointments;


-- 2. Appointment volume by type
SELECT appointment_type,
    COUNT(*) AS total_appointments,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM appointments),2) AS percentage
FROM appointments
GROUP BY appointment_type
ORDER BY total_appointments DESC;


-- 3. Appointment status distribution
SELECT
    appointment_status,
    COUNT(*) AS total_appointments,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM appointments),
        2
    ) AS percentage
FROM appointments
GROUP BY appointment_status
ORDER BY total_appointments DESC;


-- 4. Monthly appointment volume
SELECT
    DATE_TRUNC('month', appointment_date)::DATE AS appointment_month,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY appointment_month
ORDER BY appointment_month;


-- 5. Appointment completion rate
SELECT
    COUNT(*) AS total_appointments,
    COUNT(*) FILTER (
        WHERE appointment_status = 'Completed'
    ) AS completed_appointments,
    ROUND(
        COUNT(*) FILTER (WHERE appointment_status = 'Completed') * 100.0 / NULLIF(COUNT(*), 0), 2) AS completion_rate
FROM appointments;
