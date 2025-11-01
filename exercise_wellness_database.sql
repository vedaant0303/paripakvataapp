-- ============================================
-- EXERCISE & WELLNESS TRACKER DATABASE SETUP
-- Run this entire script in Supabase SQL Editor
-- ============================================

-- 1. WORKOUT SESSIONS TABLE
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


-- 2. HYDRATION LOGS TABLE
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


-- 3. WELLNESS GOALS TABLE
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


-- 4. EXERCISE RECOMMENDATIONS TABLE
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
-- You should now have 4 tables created:
-- 1. workout_sessions
-- 2. hydration_logs
-- 3. wellness_goals
-- 4. exercise_recommendations (with sample data)
--
-- All tables have RLS enabled and are ready to use!
-- ============================================
