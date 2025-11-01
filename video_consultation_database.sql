-- ============================================
-- VIDEO CONSULTATION FEATURE - DATABASE SETUP
-- Run this script in Supabase SQL Editor
-- ============================================

-- 1. DOCTORS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS doctors (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20),
  specialty VARCHAR(100) NOT NULL,
  qualification TEXT NOT NULL,
  experience_years INTEGER NOT NULL,
  consultation_fee DECIMAL(10,2) NOT NULL,
  profile_image TEXT,
  bio TEXT,
  languages TEXT[], -- Array of languages spoken
  hospital_affiliation TEXT,
  license_number VARCHAR(50),
  rating DECIMAL(3,2) DEFAULT 0.0,
  total_consultations INTEGER DEFAULT 0,
  total_reviews INTEGER DEFAULT 0,
  is_available BOOLEAN DEFAULT true,
  is_verified BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_doctors_specialty ON doctors(specialty);
CREATE INDEX IF NOT EXISTS idx_doctors_rating ON doctors(rating DESC);
CREATE INDEX IF NOT EXISTS idx_doctors_available ON doctors(is_available);

-- Enable RLS on doctors table
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;

-- Allow public read access to doctors (so users can browse and search)
CREATE POLICY IF NOT EXISTS "Anyone can view available doctors"
  ON doctors FOR SELECT
  USING (is_available = true);

-- Sample doctors data (Only insert if not exists)
INSERT INTO doctors (name, email, phone, specialty, qualification, experience_years, consultation_fee, bio, languages, rating, total_consultations, is_available, is_verified)
SELECT 'Dr. Priya Sharma', 'priya.sharma@hospital.com', '+91-9876543210', 'Gynecology', 'MBBS, MD (Obstetrics & Gynecology)', 12, 800.00, 'Specialized in high-risk pregnancies and women''s reproductive health. 12+ years of experience in maternal care.', ARRAY['English', 'Hindi', 'Marathi'], 4.8, 1250, true, true
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE email = 'priya.sharma@hospital.com');

INSERT INTO doctors (name, email, phone, specialty, qualification, experience_years, consultation_fee, bio, languages, rating, total_consultations, is_available, is_verified)
SELECT 'Dr. Anjali Mehta', 'anjali.mehta@clinic.com', '+91-9876543211', 'Pediatrics', 'MBBS, MD (Pediatrics)', 8, 600.00, 'Expert in newborn care, child development, and vaccination. Gentle approach with children.', ARRAY['English', 'Hindi', 'Gujarati'], 4.7, 980, true, true
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE email = 'anjali.mehta@clinic.com');

INSERT INTO doctors (name, email, phone, specialty, qualification, experience_years, consultation_fee, bio, languages, rating, total_consultations, is_available, is_verified)
SELECT 'Dr. Rajesh Kumar', 'rajesh.kumar@hospital.com', '+91-9876543212', 'General Medicine', 'MBBS, MD (General Medicine)', 15, 500.00, 'General physician with expertise in lifestyle diseases, preventive care, and women''s health.', ARRAY['English', 'Hindi'], 4.6, 2100, true, true
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE email = 'rajesh.kumar@hospital.com');

INSERT INTO doctors (name, email, phone, specialty, qualification, experience_years, consultation_fee, bio, languages, rating, total_consultations, is_available, is_verified)
SELECT 'Dr. Sneha Reddy', 'sneha.reddy@derma.com', '+91-9876543213', 'Dermatology', 'MBBS, MD (Dermatology)', 10, 700.00, 'Skin care specialist focusing on pregnancy-related skin issues, acne, and cosmetic dermatology.', ARRAY['English', 'Hindi', 'Telugu'], 4.9, 850, true, true
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE email = 'sneha.reddy@derma.com');

INSERT INTO doctors (name, email, phone, specialty, qualification, experience_years, consultation_fee, bio, languages, rating, total_consultations, is_available, is_verified)
SELECT 'Dr. Kavita Singh', 'kavita.singh@nutrition.com', '+91-9876543214', 'Nutrition', 'MSc Nutrition, PhD (Clinical Nutrition)', 7, 550.00, 'Certified nutritionist specializing in pregnancy nutrition, PCOS diet, and weight management.', ARRAY['English', 'Hindi', 'Punjabi'], 4.7, 640, true, true
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE email = 'kavita.singh@nutrition.com');

INSERT INTO doctors (name, email, phone, specialty, qualification, experience_years, consultation_fee, bio, languages, rating, total_consultations, is_available, is_verified)
SELECT 'Dr. Meera Patel', 'meera.patel@mentalhealth.com', '+91-9876543215', 'Mental Health', 'MBBS, MD (Psychiatry)', 9, 900.00, 'Psychiatrist specializing in postpartum depression, anxiety disorders, and pregnancy-related mental health.', ARRAY['English', 'Hindi', 'Gujarati'], 4.8, 720, true, true
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE email = 'meera.patel@mentalhealth.com');


-- 2. DOCTOR TIME SLOTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS doctor_time_slots (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE NOT NULL,
  day_of_week INTEGER NOT NULL CHECK (day_of_week BETWEEN 0 AND 6), -- 0=Sunday, 6=Saturday
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  slot_duration INTEGER DEFAULT 30, -- minutes per consultation
  is_available BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_time_slots_doctor ON doctor_time_slots(doctor_id);
CREATE INDEX IF NOT EXISTS idx_time_slots_day ON doctor_time_slots(day_of_week);

-- Sample time slots (Monday to Saturday, 9 AM to 5 PM)
-- Only insert if no time slots exist for doctors
INSERT INTO doctor_time_slots (doctor_id, day_of_week, start_time, end_time, slot_duration) 
SELECT d.id, day, '09:00', '17:00', 30
FROM doctors d, generate_series(1, 6) AS day
WHERE NOT EXISTS (
  SELECT 1 FROM doctor_time_slots ts 
  WHERE ts.doctor_id = d.id AND ts.day_of_week = day
);
-- Monday(1) to Saturday(6)


-- 3. CONSULTATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS consultations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE NOT NULL,
  patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  appointment_date DATE NOT NULL,
  time_slot TIME NOT NULL,
  status VARCHAR(20) DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'completed', 'cancelled', 'no_show', 'in_progress')),
  consultation_type VARCHAR(20) DEFAULT 'video' CHECK (consultation_type IN ('video', 'audio', 'chat')),
  consultation_fee DECIMAL(10,2) NOT NULL,
  payment_status VARCHAR(20) DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'refunded', 'failed')),
  payment_id TEXT,
  meeting_link TEXT,
  duration_minutes INTEGER DEFAULT 30,
  patient_notes TEXT,
  doctor_notes TEXT,
  symptoms TEXT,
  diagnosis TEXT,
  started_at TIMESTAMP WITH TIME ZONE,
  ended_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_consultations_doctor ON consultations(doctor_id);
CREATE INDEX IF NOT EXISTS idx_consultations_patient ON consultations(patient_id);
CREATE INDEX IF NOT EXISTS idx_consultations_date ON consultations(appointment_date DESC);
CREATE INDEX IF NOT EXISTS idx_consultations_status ON consultations(status);

ALTER TABLE consultations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own consultations"
  ON consultations FOR SELECT
  USING (auth.uid() = patient_id);

CREATE POLICY "Users can create their own consultations"
  ON consultations FOR INSERT
  WITH CHECK (auth.uid() = patient_id);

CREATE POLICY "Users can update their own consultations"
  ON consultations FOR UPDATE
  USING (auth.uid() = patient_id);


-- 4. PRESCRIPTIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS prescriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consultation_id UUID REFERENCES consultations(id) ON DELETE CASCADE NOT NULL,
  doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE NOT NULL,
  patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  medications JSONB, -- Array of {name, dosage, frequency, duration, instructions}
  diagnosis TEXT,
  additional_notes TEXT,
  follow_up_date DATE,
  file_url TEXT, -- PDF prescription
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_prescriptions_consultation ON prescriptions(consultation_id);
CREATE INDEX IF NOT EXISTS idx_prescriptions_patient ON prescriptions(patient_id);
CREATE INDEX IF NOT EXISTS idx_prescriptions_doctor ON prescriptions(doctor_id);

ALTER TABLE prescriptions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own prescriptions"
  ON prescriptions FOR SELECT
  USING (auth.uid() = patient_id);


-- 5. DOCTOR REVIEWS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS doctor_reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  doctor_id UUID REFERENCES doctors(id) ON DELETE CASCADE NOT NULL,
  patient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  consultation_id UUID REFERENCES consultations(id) ON DELETE CASCADE,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  helpful_count INTEGER DEFAULT 0,
  is_verified BOOLEAN DEFAULT false, -- Verified if patient actually had consultation
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reviews_doctor ON doctor_reviews(doctor_id);
CREATE INDEX IF NOT EXISTS idx_reviews_patient ON doctor_reviews(patient_id);
CREATE INDEX IF NOT EXISTS idx_reviews_rating ON doctor_reviews(rating DESC);

ALTER TABLE doctor_reviews ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view doctor reviews"
  ON doctor_reviews FOR SELECT
  USING (true);

CREATE POLICY "Users can create their own reviews"
  ON doctor_reviews FOR INSERT
  WITH CHECK (auth.uid() = patient_id);

CREATE POLICY "Users can update their own reviews"
  ON doctor_reviews FOR UPDATE
  USING (auth.uid() = patient_id);


-- 6. FUNCTION TO UPDATE DOCTOR RATING
-- ============================================
CREATE OR REPLACE FUNCTION update_doctor_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE doctors
  SET 
    rating = (
      SELECT ROUND(AVG(rating)::numeric, 2)
      FROM doctor_reviews
      WHERE doctor_id = NEW.doctor_id
    ),
    total_reviews = (
      SELECT COUNT(*)
      FROM doctor_reviews
      WHERE doctor_id = NEW.doctor_id
    ),
    updated_at = NOW()
  WHERE id = NEW.doctor_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_doctor_rating
AFTER INSERT OR UPDATE ON doctor_reviews
FOR EACH ROW
EXECUTE FUNCTION update_doctor_rating();


-- 7. FUNCTION TO UPDATE CONSULTATION COUNT
-- ============================================
CREATE OR REPLACE FUNCTION update_doctor_consultation_count()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status = 'completed' AND (OLD.status IS NULL OR OLD.status != 'completed') THEN
    UPDATE doctors
    SET 
      total_consultations = total_consultations + 1,
      updated_at = NOW()
    WHERE id = NEW.doctor_id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_consultation_count
AFTER INSERT OR UPDATE ON consultations
FOR EACH ROW
EXECUTE FUNCTION update_doctor_consultation_count();


-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- You should now have 5 tables created:
-- 1. doctors (6 sample doctors)
-- 2. doctor_time_slots (with availability)
-- 3. consultations
-- 4. prescriptions
-- 5. doctor_reviews
--
-- Plus 2 triggers for auto-updating ratings and counts
-- All tables have RLS enabled for patient data
-- ============================================
