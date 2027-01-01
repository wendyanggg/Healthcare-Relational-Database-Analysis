-- 1. Patient table
CREATE TABLE patients (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10),
    registration_date DATE DEFAULT CURRENT_DATE
);


-- 2. Provider table
CREATE TABLE providers (
    provider_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    specialty VARCHAR(20) NOT NULL,
    hire_date DATE NOT NULL,
    employment_status VARCHAR(10) DEFAULT 'Active'
);


-- 3. Appointment table
CREATE TABLE appointments (
    appointment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    provider_id INTEGER NOT NULL,
    appointment_date TIMESTAMP NOT NULL,
	-- appointment type: comprehensive, routine, contact lens, emergency, follow-up
    appointment_type VARCHAR(20) NOT NULL,
	-- appointment status: completed, canceled, no-show, scheduled
    appointment_status VARCHAR(20) NOT NULL,
    appointment_duration INTEGER,

    CONSTRAINT fk_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),

    CONSTRAINT fk_provider
        FOREIGN KEY (provider_id)
        REFERENCES providers(provider_id)
);


-- 4. Transaction table 
CREATE TABLE transactions (
    transaction_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id INTEGER NOT NULL,
	-- amount: amount assigned to this individual payment transaction
    amount NUMERIC(10,2) NOT NULL,
    payment_date DATE NOT NULL, 
    payment_method VARCHAR(20),
		CHECK (payment_method IN ('Credit Card','Debit Card','Cash','Electronic','Check')),
    payment_status VARCHAR(20) NOT NULL
		CHECK (payment_status IN ('Paid', 'Pending', 'Denied')),
	insurance_id INTEGER,
    payer_type VARCHAR(20) NOT NULL
        CHECK (payer_type IN ('Patient', 'Insurance')),
	

    CONSTRAINT fk_appointment
        FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id)
	CONSTRAINT fk_insurance_provider
    	FOREIGN KEY (insurance_id)
    	REFERENCES insurance_providers(insurance_id)
);

-- 5. Insurance provider 
CREATE TABLE insurance_providers (
    insurance_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    insurance_name VARCHAR(50) NOT NULL UNIQUE,
    CHECK (insurance_name IN ('VSP', 'EyeMed', 'Davis Vision', 'Spectera'))
);
