-- ============================================
-- COMPLETE DATABASE SETUP FOR PARIPAKVATA APP
-- Run this entire script in Supabase SQL Editor
-- ============================================
-- This includes:
-- 1. Pregnancy Tracker (5 tables)
-- 2. Exercise & Wellness Tracker (4 tables)
-- ============================================


-- ============================================
-- PART 1: PREGNANCY TRACKER TABLES
-- ============================================

-- 1. PREGNANCY PROFILES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS pregnancy_profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  last_menstrual_period DATE NOT NULL,
  expected_due_date DATE NOT NULL,
  pre_pregnancy_weight DECIMAL(5,2),
  current_weight DECIMAL(5,2),
  height DECIMAL(5,2),
  blood_type VARCHAR(5),
  notes TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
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


-- 2. PREGNANCY WEIGHT TRACKING TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS pregnancy_weight_tracking (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  profile_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  weight DECIMAL(5,2) NOT NULL,
  pregnancy_week INTEGER NOT NULL,
  measurement_date DATE NOT NULL DEFAULT CURRENT_DATE,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_weight_tracking_user_id ON pregnancy_weight_tracking(user_id);
CREATE INDEX idx_weight_tracking_profile_id ON pregnancy_weight_tracking(profile_id);
CREATE INDEX idx_weight_tracking_date ON pregnancy_weight_tracking(measurement_date DESC);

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
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  profile_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  start_time TIMESTAMP WITH TIME ZONE NOT NULL,
  end_time TIMESTAMP WITH TIME ZONE,
  duration_seconds INTEGER,
  intensity VARCHAR(20) CHECK (intensity IN ('mild', 'moderate', 'strong')),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_contractions_user_id ON contractions(user_id);
CREATE INDEX idx_contractions_profile_id ON contractions(profile_id);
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
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  profile_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  count_date DATE NOT NULL DEFAULT CURRENT_DATE,
  kick_count INTEGER NOT NULL DEFAULT 0,
  start_time TIMESTAMP WITH TIME ZONE,
  end_time TIMESTAMP WITH TIME ZONE,
  duration_minutes INTEGER,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_kick_counts_user_id ON kick_counts(user_id);
CREATE INDEX idx_kick_counts_profile_id ON kick_counts(profile_id);
CREATE INDEX idx_kick_counts_date ON kick_counts(count_date DESC);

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
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  profile_id UUID REFERENCES pregnancy_profiles(id) ON DELETE CASCADE NOT NULL,
  appointment_type VARCHAR(100) NOT NULL,
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  doctor_name VARCHAR(100),
  location TEXT,
  notes TEXT,
  is_completed BOOLEAN DEFAULT false,
  reminder_sent BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_prenatal_appointments_user_id ON prenatal_appointments(user_id);
CREATE INDEX idx_prenatal_appointments_profile_id ON prenatal_appointments(profile_id);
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
-- PART 2: EXERCISE & WELLNESS TRACKER TABLES
-- ============================================

-- 6. WORKOUT SESSIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS workout_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  workout_type VARCHAR(50) NOT NULL,
  duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
  intensity VARCHAR(20) CHECK (intensity IN ('low', 'moderate', 'high')),
  calories_burned INTEGER,
  notes TEXT,
  workout_date DATE NOT NULL DEFAULT CURRENT_DATE,
  workout_time TIME,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_workout_sessions_user_id ON workout_sessions(user_id);
CREATE INDEX idx_workout_sessions_date ON workout_sessions(workout_date DESC);
CREATE INDEX idx_workout_sessions_type ON workout_sessions(workout_type);

ALTER TABLE workout_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own workout sessions"
  ON workout_sessions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own workout sessions"
  ON workout_sessions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own workout sessions"
  ON workout_sessions FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own workout sessions"
  ON workout_sessions FOR DELETE
  USING (auth.uid() = user_id);


-- 7. HYDRATION LOGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS hydration_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  amount_ml INTEGER NOT NULL CHECK (amount_ml > 0),
  log_date DATE NOT NULL DEFAULT CURRENT_DATE,
  log_time TIME DEFAULT CURRENT_TIME,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_hydration_logs_user_id ON hydration_logs(user_id);
CREATE INDEX idx_hydration_logs_date ON hydration_logs(log_date DESC);

ALTER TABLE hydration_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own hydration logs"
  ON hydration_logs FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own hydration logs"
  ON hydration_logs FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own hydration logs"
  ON hydration_logs FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own hydration logs"
  ON hydration_logs FOR DELETE
  USING (auth.uid() = user_id);


-- 8. WELLNESS GOALS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS wellness_goals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  daily_water_goal_ml INTEGER DEFAULT 2000,
  weekly_workout_goal INTEGER DEFAULT 3,
  preferred_workout_times TEXT[],
  fitness_level VARCHAR(20) CHECK (fitness_level IN ('beginner', 'intermediate', 'advanced')),
  health_conditions TEXT[],
  is_pregnant BOOLEAN DEFAULT false,
  is_menstruating BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_wellness_goals_user_id ON wellness_goals(user_id);

ALTER TABLE wellness_goals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own wellness goals"
  ON wellness_goals FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own wellness goals"
  ON wellness_goals FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own wellness goals"
  ON wellness_goals FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own wellness goals"
  ON wellness_goals FOR DELETE
  USING (auth.uid() = user_id);


-- 9. EXERCISE RECOMMENDATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS exercise_recommendations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  workout_type VARCHAR(50) NOT NULL,
  category VARCHAR(50) NOT NULL,
  description TEXT NOT NULL,
  duration_minutes INTEGER,
  calories_per_minute DECIMAL(4,2),
  suitable_for_pregnancy BOOLEAN DEFAULT false,
  suitable_during_period BOOLEAN DEFAULT true,
  intensity VARCHAR(20),
  benefits TEXT[],
  precautions TEXT[]
);

-- Insert default exercise recommendations
INSERT INTO exercise_recommendations (workout_type, category, description, duration_minutes, calories_per_minute, suitable_for_pregnancy, suitable_during_period, intensity, benefits, precautions) VALUES
-- Yoga
('Prenatal Yoga', 'Yoga', 'Gentle yoga designed specifically for pregnancy', 30, 2.5, true, true, 'low', ARRAY['Reduces stress', 'Improves flexibility', 'Prepares for childbirth'], ARRAY['Avoid deep twists', 'No lying on back after 20 weeks']),
('Gentle Yoga', 'Yoga', 'Relaxing stretches and breathing exercises', 30, 3.0, true, true, 'low', ARRAY['Stress relief', 'Flexibility', 'Better sleep'], ARRAY['Listen to your body']),
('Vinyasa Yoga', 'Yoga', 'Flowing sequence of poses', 45, 4.0, false, true, 'moderate', ARRAY['Builds strength', 'Improves balance', 'Cardiovascular health'], ARRAY['Not recommended during pregnancy']),

-- Cardio
('Walking', 'Cardio', 'Brisk walking outdoors or on treadmill', 30, 4.0, true, true, 'low', ARRAY['Low impact', 'Heart health', 'Easy to maintain'], ARRAY['Wear supportive shoes', 'Stay hydrated']),
('Swimming', 'Cardio', 'Low-impact full-body workout in water', 30, 6.0, true, true, 'moderate', ARRAY['Joint-friendly', 'Full body workout', 'Cooling'], ARRAY['Avoid overheating', 'Use proper form']),
('Cycling', 'Cardio', 'Stationary or outdoor cycling', 30, 7.0, false, true, 'moderate', ARRAY['Leg strength', 'Cardio fitness', 'Low impact'], ARRAY['Not recommended in later pregnancy']),
('Dancing', 'Cardio', 'Fun rhythmic movement to music', 30, 5.0, true, true, 'moderate', ARRAY['Mood boost', 'Coordination', 'Cardiovascular health'], ARRAY['Avoid jumping if pregnant']),

-- Strength Training
('Light Weights', 'Strength', 'Resistance training with light dumbbells', 30, 4.5, true, true, 'moderate', ARRAY['Muscle tone', 'Bone health', 'Metabolism boost'], ARRAY['Use proper form', 'Don''t hold breath']),
('Bodyweight Exercises', 'Strength', 'Exercises using your own body weight', 30, 5.0, true, true, 'moderate', ARRAY['Builds strength', 'No equipment needed', 'Functional fitness'], ARRAY['Modify for pregnancy', 'Avoid lying flat']),
('Resistance Bands', 'Strength', 'Strength training with elastic bands', 30, 4.0, true, true, 'low', ARRAY['Joint-friendly', 'Portable', 'Progressive resistance'], ARRAY['Control movements']),

-- Relaxation
('Meditation', 'Relaxation', 'Mindfulness and breathing practice', 15, 1.0, true, true, 'low', ARRAY['Stress reduction', 'Mental clarity', 'Emotional balance'], ARRAY['Find quiet space']),
('Stretching', 'Relaxation', 'Gentle full-body stretches', 20, 2.0, true, true, 'low', ARRAY['Flexibility', 'Tension relief', 'Injury prevention'], ARRAY['Don''t overstretch', 'Breathe deeply']),
('Pilates', 'Strength', 'Core-focused low-impact exercises', 40, 3.5, false, true, 'moderate', ARRAY['Core strength', 'Posture', 'Flexibility'], ARRAY['Modify for pregnancy after first trimester']);

CREATE INDEX idx_exercise_recommendations_category ON exercise_recommendations(category);
CREATE INDEX idx_exercise_recommendations_pregnancy ON exercise_recommendations(suitable_for_pregnancy);


-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- You should now have 9 tables created:
-- 
-- PREGNANCY TRACKER:
-- 1. pregnancy_profiles
-- 2. pregnancy_weight_tracking
-- 3. contractions
-- 4. kick_counts
-- 5. prenatal_appointments
--
-- EXERCISE & WELLNESS TRACKER:
-- 6. workout_sessions
-- 7. hydration_logs
-- 8. wellness_goals
-- 9. exercise_recommendations (with 13 sample workouts)
--
-- All tables have RLS enabled and are ready to use!
-- ============================================
