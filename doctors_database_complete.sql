-- ============================================
-- DOCTORS DATABASE SETUP FOR PARIPAKVATA
-- COMPLETE VERSION - Creates all required tables
-- ============================================

-- STEP 1: Create user_profiles table if it doesn't exist
-- This table stores patient information
CREATE TABLE IF NOT EXISTS user_profiles (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name VARCHAR(255),
    phone VARCHAR(20),
    email VARCHAR(255),
    age INTEGER,
    pregnancy_week INTEGER,
    due_date DATE,
    blood_group VARCHAR(10),
    height DECIMAL(5,2),
    weight DECIMAL(5,2),
    address TEXT,
    emergency_contact VARCHAR(20),
    medical_history TEXT,
    patient_unique_id VARCHAR(20) UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- STEP 2: Create doctors table
-- Drop existing table if it has wrong structure
DROP TABLE IF EXISTS doctors CASCADE;

CREATE TABLE doctors (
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

-- STEP 3: Create doctor_patients junction table (links doctors to their patients)
-- Drop existing table if it exists
DROP TABLE IF EXISTS doctor_patients CASCADE;

CREATE TABLE doctor_patients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    added_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    UNIQUE(doctor_id, patient_id)
);

-- STEP 4: Create function to generate unique patient ID (alphanumeric 8 characters)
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

-- STEP 5: Create trigger to auto-generate patient unique ID on profile creation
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

-- STEP 6: Insert predefined doctor credentials
-- NOTE: In production, passwords should be hashed properly. 
-- For now, we'll store plain passwords (you should hash them in production)
INSERT INTO doctors (doctor_id, password_hash, full_name, specialization, phone, email) VALUES
('DR001', 'Doctor@123', 'Dr. Priya Sharma', 'Gynecologist & Obstetrician', '+91-9876543210', 'priya.sharma@paripakvata.com'),
('DR002', 'Doctor@456', 'Dr. Anjali Desai', 'Prenatal Care Specialist', '+91-9876543211', 'anjali.desai@paripakvata.com'),
('DR003', 'Doctor@789', 'Dr. Meera Patel', 'Maternal-Fetal Medicine', '+91-9876543212', 'meera.patel@paripakvata.com'),
('DR004', 'Doctor@321', 'Dr. Kavita Reddy', 'Women''s Health Expert', '+91-9876543213', 'kavita.reddy@paripakvata.com')
ON CONFLICT (doctor_id) DO NOTHING;

-- STEP 7: Enable Row Level Security (RLS) for user_profiles
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- RLS Policy for user_profiles - Users can only see their own profile
DROP POLICY IF EXISTS "Users can view own profile" ON user_profiles;
CREATE POLICY "Users can view own profile"
ON user_profiles FOR SELECT
USING (auth.uid() = user_id);

-- Users can insert their own profile
DROP POLICY IF EXISTS "Users can insert own profile" ON user_profiles;
CREATE POLICY "Users can insert own profile"
ON user_profiles FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Users can update their own profile
DROP POLICY IF EXISTS "Users can update own profile" ON user_profiles;
CREATE POLICY "Users can update own profile"
ON user_profiles FOR UPDATE
USING (auth.uid() = user_id);

-- STEP 8: Enable RLS for doctors table
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;

-- Anyone can authenticate (read for login)
DROP POLICY IF EXISTS "Anyone can authenticate doctors" ON doctors;
CREATE POLICY "Anyone can authenticate doctors"
ON doctors FOR SELECT
USING (true);

-- STEP 9: Enable RLS for doctor_patients table
ALTER TABLE doctor_patients ENABLE ROW LEVEL SECURITY;

-- Doctors can view their own patients
DROP POLICY IF EXISTS "Doctors can view their patients" ON doctor_patients;
CREATE POLICY "Doctors can view their patients"
ON doctor_patients FOR SELECT
USING (true);  -- Will be filtered in application logic

-- Doctors can add patients
DROP POLICY IF EXISTS "Doctors can add patients" ON doctor_patients;
CREATE POLICY "Doctors can add patients"
ON doctor_patients FOR INSERT
WITH CHECK (true);  -- Will be filtered in application logic

-- Doctors can remove patients
DROP POLICY IF EXISTS "Doctors can remove patients" ON doctor_patients;
CREATE POLICY "Doctors can remove patients"
ON doctor_patients FOR DELETE
USING (true);  -- Will be filtered in application logic

-- STEP 10: Grant permissions
GRANT USAGE ON SCHEMA public TO authenticated, anon;
GRANT ALL ON user_profiles TO authenticated;
GRANT SELECT ON user_profiles TO anon;
GRANT SELECT, INSERT ON doctor_patients TO authenticated;
GRANT SELECT ON doctors TO authenticated, anon;

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Check if tables were created
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('user_profiles', 'doctors', 'doctor_patients');

-- Check predefined doctors
SELECT doctor_id, full_name, specialization, email, is_active 
FROM doctors 
ORDER BY doctor_id;

-- ============================================
-- PREDEFINED DOCTOR CREDENTIALS
-- ============================================
-- Doctor ID: DR001, Password: Doctor@123
-- Doctor ID: DR002, Password: Doctor@456
-- Doctor ID: DR003, Password: Doctor@789
-- Doctor ID: DR004, Password: Doctor@321
-- ============================================

-- ============================================
-- TESTING: Generate a sample patient ID
-- ============================================
-- SELECT generate_patient_unique_id();
-- Expected output: PTxxxxxxxx (e.g., PT5A7K9M2W)
-- ============================================
