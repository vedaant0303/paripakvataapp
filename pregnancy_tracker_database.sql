-- ============================================
-- PREGNANCY TRACKER DATABASE SETUP
-- Run this entire script in Supabase SQL Editor
-- ============================================

-- 1. PREGNANCY PROFILES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS pregnancy_profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  due_date DATE NOT NULL,
  last_menstrual_period DATE NOT NULL,
  conception_date DATE,
  pre_pregnancy_weight DECIMAL(5,2),
  pre_pregnancy_bmi DECIMAL(5,2),
  blood_type VARCHAR(10),
  complications TEXT,
  notes TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, is_active)
);

CREATE INDEX idx_pregnancy_profiles_user_id ON pregnancy_profiles(user_id);
CREATE INDEX idx_pregnancy_profiles_active ON pregnancy_profiles(is_active);

ALTER TABLE pregnancy_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own pregnancy profiles"
  ON pregnancy_profiles FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own pregnancy profiles"
  ON pregnancy_profiles FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own pregnancy profiles"
  ON pregnancy_profiles FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own pregnancy profiles"
  ON pregnancy_profiles FOR DELETE
  USING (auth.uid() = user_id);


-- 2. WEIGHT TRACKING TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS pregnancy_weight_tracking (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pregnancy_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  week_number INTEGER NOT NULL CHECK (week_number >= 1 AND week_number <= 42),
  weight DECIMAL(5,2) NOT NULL,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_weight_tracking_pregnancy_id ON pregnancy_weight_tracking(pregnancy_id);
CREATE INDEX idx_weight_tracking_user_id ON pregnancy_weight_tracking(user_id);

ALTER TABLE pregnancy_weight_tracking ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own weight tracking"
  ON pregnancy_weight_tracking FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own weight tracking"
  ON pregnancy_weight_tracking FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own weight tracking"
  ON pregnancy_weight_tracking FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own weight tracking"
  ON pregnancy_weight_tracking FOR DELETE
  USING (auth.uid() = user_id);


-- 3. CONTRACTIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS contractions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pregnancy_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  start_time TIMESTAMP WITH TIME ZONE NOT NULL,
  end_time TIMESTAMP WITH TIME ZONE,
  duration_seconds INTEGER,
  intensity VARCHAR(20) CHECK (intensity IN ('mild', 'moderate', 'strong')),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_contractions_pregnancy_id ON contractions(pregnancy_id);
CREATE INDEX idx_contractions_user_id ON contractions(user_id);
CREATE INDEX idx_contractions_start_time ON contractions(start_time DESC);

ALTER TABLE contractions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own contractions"
  ON contractions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own contractions"
  ON contractions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own contractions"
  ON contractions FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own contractions"
  ON contractions FOR DELETE
  USING (auth.uid() = user_id);


-- 4. KICK COUNTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS kick_counts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pregnancy_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  date DATE NOT NULL,
  kick_count INTEGER NOT NULL DEFAULT 0,
  time_to_ten_kicks_minutes INTEGER,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(pregnancy_id, date)
);

CREATE INDEX idx_kick_counts_pregnancy_id ON kick_counts(pregnancy_id);
CREATE INDEX idx_kick_counts_user_id ON kick_counts(user_id);
CREATE INDEX idx_kick_counts_date ON kick_counts(date DESC);

ALTER TABLE kick_counts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own kick counts"
  ON kick_counts FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own kick counts"
  ON kick_counts FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own kick counts"
  ON kick_counts FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own kick counts"
  ON kick_counts FOR DELETE
  USING (auth.uid() = user_id);


-- 5. PRENATAL APPOINTMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS prenatal_appointments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pregnancy_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  appointment_type VARCHAR(100) NOT NULL,
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  doctor_name VARCHAR(200),
  location TEXT,
  week_number INTEGER,
  tests_planned TEXT[],
  notes TEXT,
  completed BOOLEAN DEFAULT false,
  reminder_enabled BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_prenatal_appointments_pregnancy_id ON prenatal_appointments(pregnancy_id);
CREATE INDEX idx_prenatal_appointments_user_id ON prenatal_appointments(user_id);
CREATE INDEX idx_prenatal_appointments_date ON prenatal_appointments(appointment_date);

ALTER TABLE prenatal_appointments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own prenatal appointments"
  ON prenatal_appointments FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own prenatal appointments"
  ON prenatal_appointments FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own prenatal appointments"
  ON prenatal_appointments FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own prenatal appointments"
  ON prenatal_appointments FOR DELETE
  USING (auth.uid() = user_id);


-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- You should now have 5 tables created:
-- 1. pregnancy_profiles
-- 2. pregnancy_weight_tracking
-- 3. contractions
-- 4. kick_counts
-- 5. prenatal_appointments
--
-- All tables have RLS enabled and are ready to use!
-- ============================================
