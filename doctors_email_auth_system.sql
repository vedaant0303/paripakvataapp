-- New Doctor System with Email Authentication
-- Run this SQL in Supabase SQL Editor

-- Drop old doctors table if exists
DROP TABLE IF EXISTS doctor_patients CASCADE;
DROP TABLE IF EXISTS doctors CASCADE;

-- Create new doctors table with email authentication
CREATE TABLE doctors (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    specialty TEXT,
    license_number TEXT,
    hospital TEXT,
    phone TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create doctor_patients junction table
CREATE TABLE doctor_patients (
    id BIGSERIAL PRIMARY KEY,
    doctor_id BIGINT REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID NOT NULL,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(doctor_id, patient_id)
);

-- Enable Row Level Security
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;
ALTER TABLE doctor_patients ENABLE ROW LEVEL SECURITY;

-- RLS Policies for doctors table
CREATE POLICY "Doctors can view their own profile"
    ON doctors FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Doctors can update their own profile"
    ON doctors FOR UPDATE
    USING (auth.uid() = user_id);

-- Allow doctor signup - more permissive to allow signup flow
-- Checks that the user_id exists in auth.users table
CREATE POLICY "Allow doctor signup"
    ON doctors FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE auth.users.id = user_id
        )
    );

-- RLS Policies for doctor_patients table
CREATE POLICY "Doctors can view their patients"
    ON doctor_patients FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM doctors
            WHERE doctors.id = doctor_patients.doctor_id
            AND doctors.user_id = auth.uid()
        )
    );

CREATE POLICY "Doctors can add patients"
    ON doctor_patients FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM doctors
            WHERE doctors.id = doctor_patients.doctor_id
            AND doctors.user_id = auth.uid()
        )
    );

CREATE POLICY "Doctors can remove patients"
    ON doctor_patients FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM doctors
            WHERE doctors.id = doctor_patients.doctor_id
            AND doctors.user_id = auth.uid()
        )
    );

-- Create indexes for better performance
CREATE INDEX idx_doctors_user_id ON doctors(user_id);
CREATE INDEX idx_doctors_email ON doctors(email);
CREATE INDEX idx_doctor_patients_doctor_id ON doctor_patients(doctor_id);
CREATE INDEX idx_doctor_patients_patient_id ON doctor_patients(patient_id);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger to auto-update updated_at
CREATE TRIGGER update_doctors_updated_at
    BEFORE UPDATE ON doctors
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE doctors IS 'Stores doctor profiles with email authentication';
COMMENT ON TABLE doctor_patients IS 'Links doctors to their patients';
