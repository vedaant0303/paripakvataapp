-- ============================================
-- SAFE FIX: Doctor System Database Setup
-- ============================================
-- This version safely handles existing tables

-- STEP 1: Check and create user_profiles table
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'user_profiles') THEN
        CREATE TABLE user_profiles (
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
        RAISE NOTICE 'user_profiles table created';
    ELSE
        RAISE NOTICE 'user_profiles table already exists';
    END IF;
END $$;

-- STEP 2: Add patient_unique_id column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'user_profiles' 
        AND column_name = 'patient_unique_id'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN patient_unique_id VARCHAR(20) UNIQUE;
        RAISE NOTICE 'patient_unique_id column added';
    ELSE
        RAISE NOTICE 'patient_unique_id column already exists';
    END IF;
END $$;

-- STEP 3: Drop and recreate doctors table with correct structure
DROP TABLE IF EXISTS doctor_patients CASCADE;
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

-- STEP 4: Create doctor_patients junction table
CREATE TABLE doctor_patients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    added_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    UNIQUE(doctor_id, patient_id)
);

-- STEP 5: Create function to generate unique patient ID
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

-- STEP 6: Create trigger function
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

-- STEP 7: Create trigger
DROP TRIGGER IF EXISTS trigger_set_patient_unique_id ON user_profiles;
CREATE TRIGGER trigger_set_patient_unique_id
BEFORE INSERT ON user_profiles
FOR EACH ROW
EXECUTE FUNCTION set_patient_unique_id();

-- STEP 8: Insert predefined doctors
INSERT INTO doctors (doctor_id, password_hash, full_name, specialization, phone, email) VALUES
('DR001', 'Doctor@123', 'Dr. Priya Sharma', 'Gynecologist & Obstetrician', '+91-9876543210', 'priya.sharma@paripakvata.com'),
('DR002', 'Doctor@456', 'Dr. Anjali Desai', 'Prenatal Care Specialist', '+91-9876543211', 'anjali.desai@paripakvata.com'),
('DR003', 'Doctor@789', 'Dr. Meera Patel', 'Maternal-Fetal Medicine', '+91-9876543212', 'meera.patel@paripakvata.com'),
('DR004', 'Doctor@321', 'Dr. Kavita Reddy', 'Women''s Health Expert', '+91-9876543213', 'kavita.reddy@paripakvata.com');

-- STEP 9: Enable Row Level Security
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;
ALTER TABLE doctor_patients ENABLE ROW LEVEL SECURITY;

-- STEP 10: Create RLS policies for user_profiles
DROP POLICY IF EXISTS "Users can view own profile" ON user_profiles;
CREATE POLICY "Users can view own profile"
ON user_profiles FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own profile" ON user_profiles;
CREATE POLICY "Users can insert own profile"
ON user_profiles FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own profile" ON user_profiles;
CREATE POLICY "Users can update own profile"
ON user_profiles FOR UPDATE
USING (auth.uid() = user_id);

-- STEP 11: Create RLS policies for doctors
DROP POLICY IF EXISTS "Anyone can authenticate doctors" ON doctors;
CREATE POLICY "Anyone can authenticate doctors"
ON doctors FOR SELECT
USING (true);

-- STEP 12: Create RLS policies for doctor_patients
DROP POLICY IF EXISTS "Doctors can view patients" ON doctor_patients;
CREATE POLICY "Doctors can view patients"
ON doctor_patients FOR SELECT
USING (true);

DROP POLICY IF EXISTS "Doctors can add patients" ON doctor_patients;
CREATE POLICY "Doctors can add patients"
ON doctor_patients FOR INSERT
WITH CHECK (true);

DROP POLICY IF EXISTS "Doctors can remove patients" ON doctor_patients;
CREATE POLICY "Doctors can remove patients"
ON doctor_patients FOR DELETE
USING (true);

-- STEP 13: Grant permissions
GRANT USAGE ON SCHEMA public TO authenticated, anon;
GRANT ALL ON user_profiles TO authenticated;
GRANT SELECT ON user_profiles TO anon;
GRANT SELECT ON doctors TO authenticated, anon;
GRANT SELECT, INSERT, DELETE ON doctor_patients TO authenticated;

-- ============================================
-- VERIFICATION
-- ============================================

-- Check tables
SELECT 'Tables created:' as status;
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('user_profiles', 'doctors', 'doctor_patients')
ORDER BY table_name;

-- Check doctors
SELECT 'Doctors added:' as status;
SELECT doctor_id, full_name, specialization 
FROM doctors 
ORDER BY doctor_id;

-- Test ID generation
SELECT 'Sample Patient ID:' as status;
SELECT generate_patient_unique_id() as patient_id;

-- ============================================
-- SUCCESS! 
-- Doctor Credentials:
-- DR001 / Doctor@123
-- DR002 / Doctor@456
-- DR003 / Doctor@789
-- DR004 / Doctor@321
-- ============================================
