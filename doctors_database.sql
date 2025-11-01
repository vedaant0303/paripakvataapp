-- ============================================
-- DOCTORS DATABASE SETUP FOR PARIPAKVATA
-- ============================================
-- This creates the doctors table with predefined credentials
-- and sets up the relationship between doctors and patients

-- 1. Create doctors table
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

-- 2. Create doctor_patients junction table (links doctors to their patients)
CREATE TABLE IF NOT EXISTS doctor_patients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    added_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    UNIQUE(doctor_id, patient_id)
);

-- 3. Add patient_unique_id column to users table (via user_profiles or custom table)
-- First, check if we need to alter the existing profiles table
ALTER TABLE user_profiles 
ADD COLUMN IF NOT EXISTS patient_unique_id VARCHAR(20) UNIQUE;

-- 4. Create function to generate unique patient ID (alphanumeric 8 characters)
CREATE OR REPLACE FUNCTION generate_patient_unique_id()
RETURNS VARCHAR(20) AS $$
DECLARE
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    result VARCHAR(20) := 'PT';
    i INTEGER;
BEGIN
    -- Generate PT + 8 random characters
    FOR i IN 1..8 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::integer, 1);
    END LOOP;
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- 5. Create trigger to auto-generate patient unique ID on profile creation
CREATE OR REPLACE FUNCTION set_patient_unique_id()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.patient_unique_id IS NULL THEN
        NEW.patient_unique_id := generate_patient_unique_id();
        -- Ensure uniqueness
        WHILE EXISTS (SELECT 1 FROM user_profiles WHERE patient_unique_id = NEW.patient_unique_id) LOOP
            NEW.patient_unique_id := generate_patient_unique_id();
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_set_patient_unique_id ON user_profiles;
CREATE TRIGGER trigger_set_patient_unique_id
BEFORE INSERT ON user_profiles
FOR EACH ROW
EXECUTE FUNCTION set_patient_unique_id();

-- 6. Insert predefined doctor credentials
-- NOTE: In production, passwords should be hashed properly. 
-- For now, we'll store plain passwords (you should hash them in production)
INSERT INTO doctors (doctor_id, password_hash, full_name, specialization, phone, email) VALUES
('DR001', 'Doctor@123', 'Dr. Priya Sharma', 'Gynecologist & Obstetrician', '+91-9876543210', 'priya.sharma@paripakvata.com'),
('DR002', 'Doctor@456', 'Dr. Anjali Desai', 'Prenatal Care Specialist', '+91-9876543211', 'anjali.desai@paripakvata.com'),
('DR003', 'Doctor@789', 'Dr. Meera Patel', 'Maternal-Fetal Medicine', '+91-9876543212', 'meera.patel@paripakvata.com'),
('DR004', 'Doctor@321', 'Dr. Kavita Reddy', 'Women\'s Health Expert', '+91-9876543213', 'kavita.reddy@paripakvata.com')
ON CONFLICT (doctor_id) DO NOTHING;

-- 7. Enable Row Level Security (RLS) for doctors table
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;

-- 8. RLS Policies for doctors table
-- Doctors can read their own profile
CREATE POLICY "Doctors can view their own profile"
ON doctors FOR SELECT
USING (doctor_id = current_setting('app.current_doctor_id', TRUE));

-- Anyone can authenticate (read for login)
CREATE POLICY "Anyone can authenticate doctors"
ON doctors FOR SELECT
USING (true);

-- 9. RLS for doctor_patients table
ALTER TABLE doctor_patients ENABLE ROW LEVEL SECURITY;

-- Doctors can view their own patients
CREATE POLICY "Doctors can view their patients"
ON doctor_patients FOR SELECT
USING (
    doctor_id IN (
        SELECT id FROM doctors 
        WHERE doctor_id = current_setting('app.current_doctor_id', TRUE)
    )
);

-- Doctors can add patients
CREATE POLICY "Doctors can add patients"
ON doctor_patients FOR INSERT
WITH CHECK (
    doctor_id IN (
        SELECT id FROM doctors 
        WHERE doctor_id = current_setting('app.current_doctor_id', TRUE)
    )
);

-- Doctors can remove patients
CREATE POLICY "Doctors can remove patients"
ON doctor_patients FOR DELETE
USING (
    doctor_id IN (
        SELECT id FROM doctors 
        WHERE doctor_id = current_setting('app.current_doctor_id', TRUE)
    )
);

-- 10. Create view for doctor's patient details (reports + diet plans only)
CREATE OR REPLACE VIEW doctor_patient_access AS
SELECT 
    dp.doctor_id,
    dp.patient_id,
    up.full_name as patient_name,
    up.patient_unique_id,
    up.phone as patient_phone,
    up.email as patient_email,
    up.pregnancy_week,
    up.due_date,
    dp.added_at,
    dp.notes
FROM doctor_patients dp
JOIN user_profiles up ON dp.patient_id = up.user_id;

-- 11. Grant permissions
GRANT SELECT ON doctor_patient_access TO authenticated;
GRANT SELECT, INSERT ON doctor_patients TO authenticated;
GRANT SELECT ON doctors TO authenticated;

-- ============================================
-- PREDEFINED DOCTOR CREDENTIALS
-- ============================================
-- Doctor ID: DR001, Password: Doctor@123
-- Doctor ID: DR002, Password: Doctor@456
-- Doctor ID: DR003, Password: Doctor@789
-- Doctor ID: DR004, Password: Doctor@321
-- ============================================

-- Query to verify setup
SELECT doctor_id, full_name, specialization, email, is_active 
FROM doctors 
ORDER BY doctor_id;
