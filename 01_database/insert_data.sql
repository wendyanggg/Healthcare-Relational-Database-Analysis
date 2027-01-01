-- File: insert_data.sql
-- Purpose: Populate tables with synthetic data

-- 1. ADD INSURANCE PROVIDERS 

INSERT INTO insurance_providers (insurance_name)
VALUES
    ('VSP'),
    ('EyeMed'),
    ('Davis Vision'),
    ('Spectera');

-- 2. INSERT PROVIDER INFO
INSERT INTO providers (
    first_name,
    last_name,
    specialty,
    hire_date,
    employment_status
)
VALUES
    ('Sarah', 'Mitchell', 'Optometrist', '2018-03-12', 'Active'),
    ('James', 'Carter', 'Optometrist', '2019-06-15', 'Active'),
    ('Emily', 'Robinson', 'Optometrist', '2020-01-20', 'Active'),
    ('Daniel', 'Thompson', 'Optometrist', '2017-09-10', 'Active'),
    ('Olivia', 'Martinez', 'Ophthalmologist', '2021-04-05', 'Active'),
    ('William', 'Anderson', 'Ophthalmologist', '2022-02-14', 'Active'),
    ('Sophia', 'Wilson', 'Optometrist', '2023-07-18', 'Active'),
    ('Michael', 'Davis', 'Optometrist', '2024-01-08', 'Active');

-- 3. GENERATE PATIENTS 
INSERT INTO patients (
    first_name,
    last_name,
    date_of_birth,
    gender,
    registration_date
)
SELECT
    (ARRAY['James','Mary','John','Patricia','Robert','Jennifer',
           'Michael','Linda','William','Elizabeth','David','Barbara'])
           [FLOOR(RANDOM() * 12 + 1)::INTEGER],

    (ARRAY['Smith','Johnson','Williams','Brown','Jones','Garcia',
           'Miller','Davis','Rodriguez','Martinez','Wilson','Anderson'])
           [FLOOR(RANDOM() * 12 + 1)::INTEGER],

    DATE '1940-01-01' + FLOOR(RANDOM() * 25000)::INTEGER,

    CASE
        WHEN RANDOM() < 0.506 THEN 'Female'
        ELSE 'Male'
    END,

    DATE '2020-01-01' + FLOOR(RANDOM() * 2192)::INTEGER

FROM GENERATE_SERIES(1, 2000);

-- 4. GENERATE APPOINTMENTS
INSERT INTO appointments (
    patient_id,
    provider_id,
    appointment_date,
    appointment_type,
    appointment_status,
    appointment_duration
)
SELECT
    FLOOR(RANDOM() * 2000 + 1)::INTEGER,
    FLOOR(RANDOM() * 8 + 1)::INTEGER,
    TIMESTAMP '2025-01-01'
        + RANDOM() * INTERVAL '728 days',
    CASE
        WHEN rn <= 1500 THEN 'Comprehensive Exam'
        WHEN rn <= 2600 THEN 'Routine Eye Exam'
        WHEN rn <= 3600 THEN 'Contact Lens Fitting'
        WHEN rn <= 4500 THEN 'Follow-up'
        ELSE 'Emergency'
    END,
    CASE
        WHEN RANDOM() < 0.6588 THEN 'Completed'
        WHEN RANDOM() < 0.90 THEN 'Cancelled'
        WHEN RANDOM() < 0.97 THEN 'No-show'
        ELSE 'Scheduled'
    END,
    CASE
        WHEN rn <= 1500 THEN 30
        WHEN rn <= 2600 THEN 20
        WHEN rn <= 3600 THEN 30
        WHEN rn <= 4500 THEN 15
        ELSE 20
    END
FROM (
    SELECT ROW_NUMBER() OVER (ORDER BY RANDOM()) AS rn
    FROM GENERATE_SERIES(1, 5000)
) AS generated;

-- 5. GENERATE TRANSACTIONS
WITH completed_appointments AS (
    SELECT
        appointment_id,
        appointment_type,
        ROW_NUMBER() OVER (ORDER BY appointment_id) AS rn
    FROM appointments
    WHERE appointment_status = 'Completed'
),

appointment_charges AS (
    SELECT
        appointment_id,
        CASE
            WHEN appointment_type = 'Comprehensive Exam' THEN 150.00
            WHEN appointment_type = 'Routine Eye Exam' THEN 100.00
            WHEN appointment_type = 'Contact Lens Fitting' THEN 125.00
            WHEN appointment_type = 'Follow-up' THEN 50.00
            WHEN appointment_type = 'Emergency' THEN 175.00
        END AS total_charge,
        CASE
            WHEN rn % 10 < 6 THEN 'Insurance'
            ELSE 'Patient'
        END AS payer_type
    FROM completed_appointments
)

INSERT INTO transactions (
    appointment_id,
    amount,
    payment_date,
    payment_method,
    payment_status,
    payer_type,
    insurance_id
)
SELECT
    ac.appointment_id,
    CASE
        WHEN ac.payer_type = 'Insurance' THEN ac.total_charge * 0.80
        ELSE ac.total_charge
    END,
    CURRENT_DATE,
    CASE
        WHEN ac.payer_type = 'Insurance' THEN 'Electronic'
        ELSE 'Credit Card'
    END,
    'Paid',
    ac.payer_type,
    CASE
        WHEN ac.payer_type = 'Insurance' THEN 1
        ELSE NULL
    END
FROM appointment_charges ac;