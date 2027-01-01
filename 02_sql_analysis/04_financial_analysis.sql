-- File: 04_financial_analysis.sql
-- Transactions by payment status, paid amount by payer type, insurance transaction summary

-- 1. Total transaction amount by payment status
SELECT
    payment_status,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_billed
FROM transactions
GROUP BY payment_status
ORDER BY total_billed DESC;


-- 2. Amount collected by payer type
SELECT
    payer_type,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_collected
FROM transactions
WHERE payment_status = 'Paid'
GROUP BY payer_type
ORDER BY total_collected DESC;


-- 3. Insurance transaction summary
SELECT
    ip.insurance_name,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_billed,
    SUM(t.amount) FILTER (
        WHERE t.payment_status = 'Paid'
    ) AS amount_collected
FROM insurance_providers ip
LEFT JOIN transactions t
    ON ip.insurance_id = t.insurance_id
GROUP BY
    ip.insurance_id,
    ip.insurance_name
ORDER BY total_billed DESC;


-- 4. Monthly collections
SELECT
    DATE_TRUNC('month', payment_date)::DATE AS payment_month,
    SUM(amount) AS total_collected
FROM transactions
WHERE payment_status = 'Paid'
GROUP BY payment_month
ORDER BY payment_month;


-- 5. Outstanding balances by payer type
SELECT
    payer_type,
    COUNT(*) AS outstanding_transactions,
    SUM(amount) AS outstanding_amount
FROM transactions
WHERE payment_status = 'Pending'
GROUP BY payer_type
ORDER BY outstanding_amount DESC;


-- 6. Revenue by appointment type
SELECT
    a.appointment_type,
    COUNT(DISTINCT a.appointment_id) AS completed_appointments,
    SUM(t.amount) AS total_billed,
    SUM(t.amount) FILTER (
        WHERE t.payment_status = 'Paid'
    ) AS amount_collected
FROM appointments a
INNER JOIN transactions t
    ON a.appointment_id = t.appointment_id
WHERE a.appointment_status = 'Completed'
GROUP BY a.appointment_type
ORDER BY amount_collected DESC;