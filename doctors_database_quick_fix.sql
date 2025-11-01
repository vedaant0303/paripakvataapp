-- ============================================
-- QUICK FIX: Add patient_unique_id to existing setup
-- ============================================
-- Use this if you already have user_profiles table
-- Otherwise use doctors_database_complete.sql

-- Check if patient_unique_id column exists, if not add it
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'user_profiles' 
        AND column_name = 'patient_unique_id'
    ) THEN
        ALTER TABLE user_profiles 
        ADD COLUMN patient_unique_id VARCHAR(20) UNIQUE;
    END IF;
END $$;

-- Create function to generate unique patient ID
CREATE OR REPLACE FUNCTION generate_patient_unique_id()
RETURNS VARCHAR(20) AS $$
DECLARE
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    result VARCHAR(20) := 'PT';
    i INTEGER;
BEGIN
    FOR i IN 1..8 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::integer, 1);
    END LOOP;
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Create trigger function
CREATE OR REPLACE FUNCTION set_patient_unique_id()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.patient_unique_id IS NULL THEN
        NEW.patient_unique_id := generate_patient_unique_id();
        WHILE EXISTS (SELECT 1 FROM user_profiles WHERE patient_unique_id = NEW.patient_unique_id) LOOP
            NEW.patient_unique_id := generate_patient_unique_id();
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger
DROP TRIGGER IF EXISTS trigger_set_patient_unique_id ON user_profiles;
CREATE TRIGGER trigger_set_patient_unique_id
BEFORE INSERT ON user_profiles
FOR EACH ROW
EXECUTE FUNCTION set_patient_unique_id();

-- Create doctors table
CREATE TABLE IF NOT EXISTS doctors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    specialization VARCHAR(255),
    phone VARCHAR(20),
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create doctor_patients table
CREATE TABLE IF NOT EXISTS doctor_patients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    added_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    UNIQUE(doctor_id, patient_id)
);

-- Insert doctors
INSERT INTO doctors (doctor_id, password_hash, full_name, specialization, phone, email) VALUES
('DR001', 'Doctor@123', 'Dr. Priya Sharma', 'Gynecologist & Obstetrician', '+91-9876543210', 'priya.sharma@paripakvata.com'),
('DR002', 'Doctor@456', 'Dr. Anjali Desai', 'Prenatal Care Specialist', '+91-9876543211', 'anjali.desai@paripakvata.com'),
('DR003', 'Doctor@789', 'Dr. Meera Patel', 'Maternal-Fetal Medicine', '+91-9876543212', 'meera.patel@paripakvata.com'),
('DR004', 'Doctor@321', 'Dr. Kavita Reddy', 'Women''s Health Expert', '+91-9876543213', 'kavita.reddy@paripakvata.com')
ON CONFLICT (doctor_id) DO NOTHING;

-- Enable RLS
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;
ALTER TABLE doctor_patients ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Anyone can authenticate doctors" ON doctors;
CREATE POLICY "Anyone can authenticate doctors" ON doctors FOR SELECT USING (true);

DROP POLICY IF EXISTS "Doctors can view patients" ON doctor_patients;
CREATE POLICY "Doctors can view patients" ON doctor_patients FOR SELECT USING (true);

DROP POLICY IF EXISTS "Doctors can add patients" ON doctor_patients;
CREATE POLICY "Doctors can add patients" ON doctor_patients FOR INSERT WITH CHECK (true);

-- Grant permissions
GRANT SELECT ON doctors TO authenticated, anon;
GRANT SELECT, INSERT, DELETE ON doctor_patients TO authenticated;

-- Test
SELECT doctor_id, full_name FROM doctors;
