-- =========================================
-- DOCTOR CONSULTATION SYSTEM - DATABASE SETUP
-- =========================================
-- This creates the complete doctor consultation feature
-- with sample doctors for testing
-- =========================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =========================================
-- 1. UPDATE EXISTING DOCTORS TABLE
-- =========================================

-- Add missing columns to doctors table (if they don't exist)
ALTER TABLE doctors 
ADD COLUMN IF NOT EXISTS name TEXT,
ADD COLUMN IF NOT EXISTS specialty TEXT,
ADD COLUMN IF NOT EXISTS license_number TEXT,
ADD COLUMN IF NOT EXISTS years_of_experience INT DEFAULT 5,
ADD COLUMN IF NOT EXISTS consultation_fee DECIMAL(10,2) DEFAULT 500,
ADD COLUMN IF NOT EXISTS rating DECIMAL(3,2) DEFAULT 4.5,
ADD COLUMN IF NOT EXISTS total_reviews INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS profile_image TEXT,
ADD COLUMN IF NOT EXISTS bio TEXT,
ADD COLUMN IF NOT EXISTS languages TEXT[] DEFAULT ARRAY['English', 'Hindi'],
ADD COLUMN IF NOT EXISTS education TEXT[] DEFAULT ARRAY['MBBS'],
ADD COLUMN IF NOT EXISTS hospital_affiliations TEXT[] DEFAULT ARRAY[]::TEXT[],
ADD COLUMN IF NOT EXISTS is_available BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT true;

-- =========================================
-- 2. INSERT SAMPLE DOCTORS
-- =========================================

-- Clear existing doctors (optional - comment out if you want to keep existing)
-- DELETE FROM doctors WHERE is_available IS NOT NULL;

-- Insert 10 sample doctors for consultation
INSERT INTO doctors (
    name, 
    email, 
    specialty, 
    license_number, 
    years_of_experience, 
    consultation_fee, 
    rating, 
    total_reviews,
    bio,
    languages,
    education,
    is_available,
    is_verified
) VALUES 
(
    'Dr. Priya Sharma',
    'priya.sharma@paripakvata.com',
    'Gynecologist & Obstetrician',
    'MCI-12345-OB/GYN',
    12,
    800,
    4.8,
    156,
    'Specialized in high-risk pregnancies and prenatal care. 12+ years experience in maternal health.',
    ARRAY['English', 'Hindi', 'Marathi'],
    ARRAY['MBBS', 'MD (Obstetrics & Gynecology)', 'Fellowship in Maternal-Fetal Medicine'],
    true,
    true
),
(
    'Dr. Anjali Desai',
    'anjali.desai@paripakvata.com',
    'Prenatal Care Specialist',
    'MCI-67890-PRE',
    10,
    700,
    4.7,
    132,
    'Expert in prenatal nutrition and fetal development monitoring.',
    ARRAY['English', 'Hindi', 'Gujarati'],
    ARRAY['MBBS', 'MD (Obstetrics)', 'Diploma in Fetal Medicine'],
    true,
    true
),
(
    'Dr. Meera Patel',
    'meera.patel@paripakvata.com',
    'Maternal-Fetal Medicine',
    'MCI-11223-MFM',
    15,
    1000,
    4.9,
    203,
    'Leading expert in maternal-fetal medicine with over 15 years of experience.',
    ARRAY['English', 'Hindi'],
    ARRAY['MBBS', 'MD', 'DNB (Obstetrics & Gynecology)', 'Fellowship in MFM'],
    true,
    true
),
(
    'Dr. Kavita Reddy',
    'kavita.reddy@paripakvata.com',
    'Women''s Health Expert',
    'MCI-33445-WHE',
    8,
    650,
    4.6,
    98,
    'Comprehensive women''s health care with focus on pregnancy and postpartum care.',
    ARRAY['English', 'Hindi', 'Telugu'],
    ARRAY['MBBS', 'MD (Obstetrics & Gynecology)'],
    true,
    true
),
(
    'Dr. Sunita Kumar',
    'sunita.kumar@paripakvata.com',
    'High-Risk Pregnancy Specialist',
    'MCI-55667-HRP',
    14,
    900,
    4.9,
    178,
    'Specialized in managing high-risk pregnancies and complicated deliveries.',
    ARRAY['English', 'Hindi', 'Tamil'],
    ARRAY['MBBS', 'MS (Obstetrics & Gynecology)', 'Fellowship in High-Risk Obstetrics'],
    true,
    true
),
(
    'Dr. Ritu Singh',
    'ritu.singh@paripakvata.com',
    'Gynecologist',
    'MCI-77889-GYN',
    9,
    600,
    4.5,
    87,
    'General gynecology and pregnancy care with holistic approach.',
    ARRAY['English', 'Hindi'],
    ARRAY['MBBS', 'MD (Obstetrics & Gynecology)'],
    true,
    true
),
(
    'Dr. Nisha Agarwal',
    'nisha.agarwal@paripakvata.com',
    'Ultrasound Specialist',
    'MCI-99001-USG',
    11,
    750,
    4.7,
    145,
    'Expert in fetal ultrasound and prenatal diagnostics.',
    ARRAY['English', 'Hindi', 'Bengali'],
    ARRAY['MBBS', 'MD (Radiology)', 'Diploma in Fetal Medicine'],
    true,
    true
),
(
    'Dr. Pooja Mehta',
    'pooja.mehta@paripakvata.com',
    'Lactation Consultant',
    'MCI-22334-LC',
    6,
    500,
    4.6,
    72,
    'Specialized in breastfeeding support and postpartum care.',
    ARRAY['English', 'Hindi', 'Punjabi'],
    ARRAY['MBBS', 'MD (Pediatrics)', 'IBCLC Certification'],
    true,
    true
),
(
    'Dr. Divya Iyer',
    'divya.iyer@paripakvata.com',
    'Fertility Specialist',
    'MCI-44556-FER',
    13,
    850,
    4.8,
    167,
    'Expert in fertility treatments and assisted reproductive technology.',
    ARRAY['English', 'Hindi', 'Malayalam'],
    ARRAY['MBBS', 'MD (Obstetrics & Gynecology)', 'Fellowship in Reproductive Medicine'],
    true,
    true
),
(
    'Dr. Rekha Nair',
    'rekha.nair@paripakvata.com',
    'Perinatal Psychologist',
    'MCI-66778-PSY',
    7,
    550,
    4.7,
    91,
    'Mental health support during pregnancy and postpartum period.',
    ARRAY['English', 'Hindi', 'Malayalam'],
    ARRAY['MBBS', 'MD (Psychiatry)', 'Certification in Perinatal Mental Health'],
    true,
    true
)
ON CONFLICT (email) DO UPDATE SET
    name = EXCLUDED.name,
    specialty = EXCLUDED.specialty,
    license_number = EXCLUDED.license_number,
    years_of_experience = EXCLUDED.years_of_experience,
    consultation_fee = EXCLUDED.consultation_fee,
    rating = EXCLUDED.rating,
    total_reviews = EXCLUDED.total_reviews,
    bio = EXCLUDED.bio,
    languages = EXCLUDED.languages,
    education = EXCLUDED.education,
    is_available = EXCLUDED.is_available,
    is_verified = EXCLUDED.is_verified;

-- =========================================
-- 3. CREATE CONSULTATIONS TABLE
-- =========================================

CREATE TABLE IF NOT EXISTS consultations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id BIGINT REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    appointment_date DATE NOT NULL,
    time_slot TEXT NOT NULL,
    status TEXT DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'in_progress', 'completed', 'cancelled')),
    consultation_type TEXT DEFAULT 'video' CHECK (consultation_type IN ('video', 'audio', 'chat')),
    consultation_fee DECIMAL(10,2) NOT NULL,
    payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'refunded')),
    payment_id TEXT,
    duration_minutes INT DEFAULT 30,
    patient_notes TEXT,
    symptoms TEXT,
    meeting_link TEXT,
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =========================================
-- 4. CREATE DOCTOR TIME SLOTS TABLE
-- =========================================

CREATE TABLE IF NOT EXISTS doctor_time_slots (
    id BIGSERIAL PRIMARY KEY,
    doctor_id BIGINT REFERENCES doctors(id) ON DELETE CASCADE,
    day_of_week INT CHECK (day_of_week BETWEEN 0 AND 6), -- 0=Sunday, 6=Saturday
    start_time TEXT NOT NULL, -- Format: HH:MM
    end_time TEXT NOT NULL,   -- Format: HH:MM
    slot_duration INT DEFAULT 30, -- in minutes
    is_available BOOLEAN DEFAULT true,
    UNIQUE(doctor_id, day_of_week)
);

-- =========================================
-- 5. CREATE DOCTOR REVIEWS TABLE
-- =========================================

CREATE TABLE IF NOT EXISTS doctor_reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    doctor_id BIGINT REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    consultation_id UUID REFERENCES consultations(id) ON DELETE CASCADE,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    is_verified BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(consultation_id, patient_id)
);

-- =========================================
-- 6. CREATE PRESCRIPTIONS TABLE
-- =========================================

CREATE TABLE IF NOT EXISTS prescriptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    consultation_id UUID REFERENCES consultations(id) ON DELETE CASCADE,
    doctor_id BIGINT REFERENCES doctors(id) ON DELETE CASCADE,
    patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    medications JSONB NOT NULL,
    instructions TEXT,
    follow_up_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(consultation_id)
);

-- =========================================
-- 7. CREATE INDEXES
-- =========================================

CREATE INDEX IF NOT EXISTS idx_consultations_doctor ON consultations(doctor_id);
CREATE INDEX IF NOT EXISTS idx_consultations_patient ON consultations(patient_id);
CREATE INDEX IF NOT EXISTS idx_consultations_date ON consultations(appointment_date);
CREATE INDEX IF NOT EXISTS idx_consultations_status ON consultations(status);
CREATE INDEX IF NOT EXISTS idx_doctor_reviews_doctor ON doctor_reviews(doctor_id);
CREATE INDEX IF NOT EXISTS idx_prescriptions_patient ON prescriptions(patient_id);
CREATE INDEX IF NOT EXISTS idx_doctors_specialty ON doctors(specialty);
CREATE INDEX IF NOT EXISTS idx_doctors_available ON doctors(is_available);

-- =========================================
-- 8. ENABLE RLS ON NEW TABLES
-- =========================================

ALTER TABLE consultations ENABLE ROW LEVEL SECURITY;
ALTER TABLE doctor_time_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE doctor_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE prescriptions ENABLE ROW LEVEL SECURITY;

-- =========================================
-- 9. CREATE RLS POLICIES
-- =========================================

-- Consultations policies
DROP POLICY IF EXISTS "Users can view own consultations" ON consultations;
CREATE POLICY "Users can view own consultations"
ON consultations FOR SELECT
USING (auth.uid() = patient_id);

DROP POLICY IF EXISTS "Users can create consultations" ON consultations;
CREATE POLICY "Users can create consultations"
ON consultations FOR INSERT
WITH CHECK (auth.uid() = patient_id);

DROP POLICY IF EXISTS "Users can update own consultations" ON consultations;
CREATE POLICY "Users can update own consultations"
ON consultations FOR UPDATE
USING (auth.uid() = patient_id);

-- Doctor reviews policies
DROP POLICY IF EXISTS "Anyone can view reviews" ON doctor_reviews;
CREATE POLICY "Anyone can view reviews"
ON doctor_reviews FOR SELECT
TO authenticated, anon
USING (true);

DROP POLICY IF EXISTS "Users can create reviews" ON doctor_reviews;
CREATE POLICY "Users can create reviews"
ON doctor_reviews FOR INSERT
WITH CHECK (auth.uid() = patient_id);

-- Prescriptions policies
DROP POLICY IF EXISTS "Users can view own prescriptions" ON prescriptions;
CREATE POLICY "Users can view own prescriptions"
ON prescriptions FOR SELECT
USING (auth.uid() = patient_id);

-- Doctor time slots (public read)
DROP POLICY IF EXISTS "Anyone can view time slots" ON doctor_time_slots;
CREATE POLICY "Anyone can view time slots"
ON doctor_time_slots FOR SELECT
TO authenticated, anon
USING (true);

-- =========================================
-- 10. VERIFICATION
-- =========================================

-- Check doctors
SELECT 
    id,
    name,
    specialty,
    consultation_fee,
    rating,
    total_reviews,
    is_available
FROM doctors
WHERE is_available = true
ORDER BY rating DESC;

-- Success message
DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '✅✅✅ DOCTOR CONSULTATION SYSTEM SETUP COMPLETE! ✅✅✅';
    RAISE NOTICE '';
    RAISE NOTICE '📊 Summary:';
    RAISE NOTICE '   - %s doctors added', (SELECT COUNT(*) FROM doctors WHERE is_available = true);
    RAISE NOTICE '   - Consultations table created';
    RAISE NOTICE '   - Reviews system ready';
    RAISE NOTICE '   - Time slots system ready';
    RAISE NOTICE '   - Prescriptions table created';
    RAISE NOTICE '';
    RAISE NOTICE '🎯 Next Steps:';
    RAISE NOTICE '   1. Restart your Flutter app';
    RAISE NOTICE '   2. Go to "Find a Doctor" screen';
    RAISE NOTICE '   3. You should see 10 doctors!';
    RAISE NOTICE '';
    RAISE NOTICE '💰 Consultation Fees: ₹500 - ₹1000';
    RAISE NOTICE '⭐ Ratings: 4.5 - 4.9 stars';
    RAISE NOTICE '';
END $$;
