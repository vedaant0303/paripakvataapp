-- ============================================
-- MENTAL HEALTH & MOOD TRACKER - DATABASE SETUP
-- Run this script in Supabase SQL Editor
-- ============================================

-- 1. MOOD LOGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS mood_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  log_date DATE NOT NULL,
  mood VARCHAR(20) NOT NULL CHECK (mood IN ('happy', 'sad', 'anxious', 'stressed', 'calm', 'angry', 'depressed', 'excited', 'overwhelmed')),
  mood_intensity INTEGER CHECK (mood_intensity BETWEEN 1 AND 10), -- How intense is the mood
  energy_level VARCHAR(20) CHECK (energy_level IN ('low', 'medium', 'high')),
  sleep_quality VARCHAR(20) CHECK (sleep_quality IN ('poor', 'fair', 'good', 'excellent')),
  stress_level INTEGER CHECK (stress_level BETWEEN 1 AND 10),
  notes TEXT,
  triggers TEXT[], -- Array of trigger tags
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, log_date) -- One mood log per day
);

CREATE INDEX IF NOT EXISTS idx_mood_logs_user ON mood_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_mood_logs_date ON mood_logs(log_date DESC);
CREATE INDEX IF NOT EXISTS idx_mood_logs_mood ON mood_logs(mood);

ALTER TABLE mood_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own mood logs"
  ON mood_logs FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own mood logs"
  ON mood_logs FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own mood logs"
  ON mood_logs FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own mood logs"
  ON mood_logs FOR DELETE
  USING (auth.uid() = user_id);


-- 2. JOURNAL ENTRIES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS journal_entries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  entry_date DATE NOT NULL,
  title VARCHAR(200),
  content TEXT NOT NULL,
  mood VARCHAR(20), -- Associated mood
  triggers TEXT[], -- What triggered this feeling
  is_private BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_journal_user ON journal_entries(user_id);
CREATE INDEX IF NOT EXISTS idx_journal_date ON journal_entries(entry_date DESC);

ALTER TABLE journal_entries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own journal entries"
  ON journal_entries FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own journal entries"
  ON journal_entries FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own journal entries"
  ON journal_entries FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own journal entries"
  ON journal_entries FOR DELETE
  USING (auth.uid() = user_id);


-- 3. MEDITATION SESSIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS meditation_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  session_date DATE NOT NULL,
  session_type VARCHAR(50) NOT NULL, -- 'breathing', 'meditation', 'mindfulness'
  technique VARCHAR(50), -- '4-7-8', 'box breathing', 'body scan', etc.
  duration_minutes INTEGER NOT NULL,
  mood_before VARCHAR(20),
  mood_after VARCHAR(20),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_meditation_user ON meditation_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_meditation_date ON meditation_sessions(session_date DESC);

ALTER TABLE meditation_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own meditation sessions"
  ON meditation_sessions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own meditation sessions"
  ON meditation_sessions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own meditation sessions"
  ON meditation_sessions FOR DELETE
  USING (auth.uid() = user_id);


-- 4. MOOD TRIGGERS TABLE (Predefined)
-- ============================================
CREATE TABLE IF NOT EXISTS mood_triggers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  trigger_name VARCHAR(50) UNIQUE NOT NULL,
  category VARCHAR(30) NOT NULL, -- 'physical', 'emotional', 'social', 'hormonal'
  icon_emoji VARCHAR(10),
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert predefined triggers
INSERT INTO mood_triggers (trigger_name, category, icon_emoji, description) VALUES
('Period/PMS', 'hormonal', '🩸', 'Hormonal changes during menstrual cycle'),
('Pregnancy Hormones', 'hormonal', '🤰', 'Pregnancy-related hormonal fluctuations'),
('Sleep Deprivation', 'physical', '😴', 'Lack of quality sleep'),
('Work Stress', 'emotional', '💼', 'Job-related pressure and deadlines'),
('Relationship Issues', 'social', '💔', 'Conflicts with partner, family, or friends'),
('Health Concerns', 'physical', '🏥', 'Physical health worries or symptoms'),
('Financial Worry', 'emotional', '💰', 'Money-related stress and anxiety'),
('Social Isolation', 'social', '🏠', 'Feeling lonely or disconnected'),
('Diet/Nutrition', 'physical', '🥗', 'Poor eating habits or nutritional imbalance'),
('Exercise/Activity', 'physical', '💪', 'Too much or too little physical activity'),
('Weather/Seasons', 'physical', '🌦️', 'Seasonal changes affecting mood'),
('Medication', 'physical', '💊', 'Side effects from medications'),
('Caffeine/Sugar', 'physical', '☕', 'Consumption of stimulants'),
('Social Media', 'emotional', '📱', 'Negative impact from social platforms'),
('Body Image', 'emotional', '🪞', 'Concerns about physical appearance'),
('New Baby', 'hormonal', '👶', 'Postpartum hormonal changes'),
('Ovulation', 'hormonal', '🥚', 'Mid-cycle hormonal surge');

ALTER TABLE mood_triggers ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view mood triggers"
  ON mood_triggers FOR SELECT
  USING (true);


-- 5. MENTAL HEALTH RESOURCES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS mental_health_resources (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(200) NOT NULL,
  category VARCHAR(50) NOT NULL, -- 'article', 'video', 'helpline', 'tip', 'exercise'
  content TEXT NOT NULL,
  tags TEXT[], -- 'anxiety', 'depression', 'pms', 'postpartum', etc.
  resource_url TEXT,
  is_emergency BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert sample resources
INSERT INTO mental_health_resources (title, category, content, tags, is_emergency) VALUES
('National Mental Health Helpline', 'helpline', '24/7 Mental Health Support: 1-800-273-8255 (India: 9152987821)', ARRAY['emergency', 'crisis', 'support'], true),
('Postpartum Depression Support', 'helpline', 'Postpartum Support International: 1-800-944-4773', ARRAY['postpartum', 'pregnancy', 'support'], true),
('4-7-8 Breathing Technique', 'exercise', 'Inhale for 4 counts, hold for 7 counts, exhale for 8 counts. Repeat 4 times. Great for anxiety and sleep.', ARRAY['anxiety', 'breathing', 'calm'], false),
('PMS Mood Management', 'tip', 'Exercise regularly, maintain sleep schedule, reduce caffeine, practice self-care, and track your cycle to anticipate mood changes.', ARRAY['pms', 'period', 'hormones'], false),
('Recognizing Postpartum Depression', 'article', 'Symptoms include persistent sadness, loss of interest, changes in sleep/appetite, difficulty bonding with baby, thoughts of self-harm. Seek help immediately if experiencing these.', ARRAY['postpartum', 'pregnancy', 'depression'], false),
('Mindful Pregnancy', 'tip', 'Practice daily gratitude, gentle prenatal yoga, meditation, and connect with your baby through positive affirmations.', ARRAY['pregnancy', 'mindfulness', 'calm'], false),
('When to Seek Professional Help', 'article', 'If mood symptoms persist for more than 2 weeks, interfere with daily life, or include thoughts of self-harm, consult a mental health professional immediately.', ARRAY['depression', 'anxiety', 'support'], true);

CREATE INDEX IF NOT EXISTS idx_resources_category ON mental_health_resources(category);
CREATE INDEX IF NOT EXISTS idx_resources_emergency ON mental_health_resources(is_emergency);

ALTER TABLE mental_health_resources ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view mental health resources"
  ON mental_health_resources FOR SELECT
  USING (true);


-- 6. MOOD STATISTICS VIEW (for analytics)
-- ============================================
CREATE OR REPLACE VIEW mood_statistics AS
SELECT 
  user_id,
  DATE_TRUNC('week', log_date) as week,
  mood,
  COUNT(*) as mood_count,
  AVG(mood_intensity) as avg_intensity,
  AVG(stress_level) as avg_stress
FROM mood_logs
GROUP BY user_id, DATE_TRUNC('week', log_date), mood;


-- 7. FUNCTION TO GET MOOD TREND
-- ============================================
CREATE OR REPLACE FUNCTION get_mood_trend(
  p_user_id UUID,
  p_days INTEGER DEFAULT 30
)
RETURNS TABLE (
  log_date DATE,
  mood VARCHAR,
  mood_intensity INTEGER,
  stress_level INTEGER,
  sleep_quality VARCHAR
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    ml.log_date,
    ml.mood,
    ml.mood_intensity,
    ml.stress_level,
    ml.sleep_quality
  FROM mood_logs ml
  WHERE ml.user_id = p_user_id
    AND ml.log_date >= CURRENT_DATE - p_days
  ORDER BY ml.log_date DESC;
END;
$$ LANGUAGE plpgsql;


-- 8. FUNCTION TO DETECT PMS MOOD PATTERN
-- ============================================
-- This will check if mood drops occur regularly 3-7 days before period
CREATE OR REPLACE FUNCTION detect_pms_pattern(p_user_id UUID)
RETURNS TABLE (
  period_date DATE,
  days_before INTEGER,
  mood VARCHAR,
  stress_level INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    pt.period_date,
    (pt.period_date - ml.log_date)::INTEGER as days_before,
    ml.mood,
    ml.stress_level
  FROM mood_logs ml
  CROSS JOIN (
    SELECT start_date as period_date
    FROM period_tracker
    WHERE user_id = p_user_id
      AND start_date IS NOT NULL
      AND start_date >= CURRENT_DATE - 180 -- Last 6 months
  ) pt
  WHERE ml.user_id = p_user_id
    AND ml.log_date BETWEEN (pt.period_date - 7) AND (pt.period_date - 1)
    AND ml.mood IN ('sad', 'anxious', 'stressed', 'angry', 'depressed')
  ORDER BY pt.period_date DESC, days_before;
END;
$$ LANGUAGE plpgsql;


-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- You should now have 5 tables created:
-- 1. mood_logs (daily mood tracking)
-- 2. journal_entries (emotion journal)
-- 3. meditation_sessions (meditation/breathing tracking)
-- 4. mood_triggers (17 predefined triggers)
-- 5. mental_health_resources (7 sample resources)
--
-- Plus 1 view and 2 functions for analytics
-- All tables have RLS enabled for privacy
-- ============================================
