-- Women's Diet Planner Database Schema
-- Run this in Supabase SQL Editor

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Women's Health Profiles Table
CREATE TABLE IF NOT EXISTS womens_health_profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  name TEXT NOT NULL,
  age INT NOT NULL CHECK (age >= 10 AND age <= 100),
  height_cm DECIMAL(5,2) NOT NULL CHECK (height_cm >= 100 AND height_cm <= 250),
  weight_kg DECIMAL(5,2) NOT NULL CHECK (weight_kg >= 30 AND weight_kg <= 200),
  bmi DECIMAL(5,2) NOT NULL,
  menstrual_cycle_status TEXT DEFAULT 'regular' CHECK (menstrual_cycle_status IN ('regular', 'irregular')),
  is_pregnant BOOLEAN DEFAULT false,
  is_breastfeeding BOOLEAN DEFAULT false,
  hormonal_disorders TEXT[] DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  profile_expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '15 days')
);

-- Women's Diet Plans Table
CREATE TABLE IF NOT EXISTS womens_diet_plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  profile_id UUID REFERENCES womens_health_profiles(id) NOT NULL,
  plan_name TEXT NOT NULL,
  description TEXT,
  duration_days INT DEFAULT 15,
  total_calories INT NOT NULL,
  protein_g INT NOT NULL,
  carbs_g INT NOT NULL,
  fats_g INT NOT NULL,
  special_nutrients JSONB,
  daily_meals JSONB NOT NULL DEFAULT '{}',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_health_profiles_user_id ON womens_health_profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_health_profiles_expires ON womens_health_profiles(profile_expires_at);
CREATE INDEX IF NOT EXISTS idx_diet_plans_user_id ON womens_diet_plans(user_id);
CREATE INDEX IF NOT EXISTS idx_diet_plans_profile_id ON womens_diet_plans(profile_id);
CREATE INDEX IF NOT EXISTS idx_diet_plans_active ON womens_diet_plans(is_active);

-- Enable Row Level Security
ALTER TABLE womens_health_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE womens_diet_plans ENABLE ROW LEVEL SECURITY;

-- RLS Policies for womens_health_profiles
DROP POLICY IF EXISTS "Users can view their own health profiles" ON womens_health_profiles;
CREATE POLICY "Users can view their own health profiles" 
  ON womens_health_profiles FOR SELECT 
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can create their own health profiles" ON womens_health_profiles;
CREATE POLICY "Users can create their own health profiles" 
  ON womens_health_profiles FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own health profiles" ON womens_health_profiles;
CREATE POLICY "Users can update their own health profiles" 
  ON womens_health_profiles FOR UPDATE 
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own health profiles" ON womens_health_profiles;
CREATE POLICY "Users can delete their own health profiles" 
  ON womens_health_profiles FOR DELETE 
  USING (auth.uid() = user_id);

-- RLS Policies for womens_diet_plans
DROP POLICY IF EXISTS "Users can view their own diet plans" ON womens_diet_plans;
CREATE POLICY "Users can view their own diet plans" 
  ON womens_diet_plans FOR SELECT 
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can create their own diet plans" ON womens_diet_plans;
CREATE POLICY "Users can create their own diet plans" 
  ON womens_diet_plans FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own diet plans" ON womens_diet_plans;
CREATE POLICY "Users can update their own diet plans" 
  ON womens_diet_plans FOR UPDATE 
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own diet plans" ON womens_diet_plans;
CREATE POLICY "Users can delete their own diet plans" 
  ON womens_diet_plans FOR DELETE 
  USING (auth.uid() = user_id);

-- Function to auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for auto-updating updated_at
DROP TRIGGER IF EXISTS update_health_profiles_updated_at ON womens_health_profiles;
CREATE TRIGGER update_health_profiles_updated_at
  BEFORE UPDATE ON womens_health_profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_diet_plans_updated_at ON womens_diet_plans;
CREATE TRIGGER update_diet_plans_updated_at
  BEFORE UPDATE ON womens_diet_plans
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Insert sample data (OPTIONAL - for testing)
-- You can delete this section after testing

/*
-- Sample Health Profile
INSERT INTO womens_health_profiles (
  user_id,
  name,
  age,
  height_cm,
  weight_kg,
  bmi,
  menstrual_cycle_status,
  is_pregnant,
  is_breastfeeding,
  hormonal_disorders
) VALUES (
  auth.uid(), -- This will use the current logged-in user
  'Sample User',
  28,
  165,
  60,
  22.04,
  'regular',
  false,
  false,
  ARRAY['PCOS']
);

-- Sample Diet Plan
INSERT INTO womens_diet_plans (
  user_id,
  profile_id,
  plan_name,
  description,
  duration_days,
  total_calories,
  protein_g,
  carbs_g,
  fats_g,
  special_nutrients,
  daily_meals
) VALUES (
  auth.uid(),
  (SELECT id FROM womens_health_profiles WHERE user_id = auth.uid() ORDER BY created_at DESC LIMIT 1),
  '15-Day PCOS Management Diet Plan',
  'A balanced diet plan designed for PCOS management with focus on low GI foods',
  15,
  1800,
  70,
  200,
  70,
  '{"iron": "18mg", "calcium": "1000mg", "vitamin_d": "600IU", "folic_acid": "400mcg"}',
  '{
    "day_1": {
      "breakfast": [
        {
          "food": "Oats with Berries",
          "quantity": "1 bowl (200g)",
          "calories": 350,
          "protein": 12,
          "carbs": 55,
          "fats": 8
        }
      ],
      "mid_morning": [
        {
          "food": "Apple with Almonds",
          "quantity": "1 medium apple + 10 almonds",
          "calories": 200,
          "protein": 5,
          "carbs": 30,
          "fats": 8
        }
      ],
      "lunch": [
        {
          "food": "Grilled Chicken Salad",
          "quantity": "1 plate (300g)",
          "calories": 400,
          "protein": 35,
          "carbs": 20,
          "fats": 18
        }
      ],
      "evening_snack": [
        {
          "food": "Greek Yogurt",
          "quantity": "1 cup (150g)",
          "calories": 160,
          "protein": 15,
          "carbs": 12,
          "fats": 5
        }
      ],
      "dinner": [
        {
          "food": "Baked Salmon with Vegetables",
          "quantity": "1 serving (250g)",
          "calories": 540,
          "protein": 40,
          "carbs": 30,
          "fats": 28
        }
      ]
    }
  }'
);
*/

-- Verify tables created successfully
SELECT 'womens_health_profiles' AS table_name, COUNT(*) AS row_count FROM womens_health_profiles
UNION ALL
SELECT 'womens_diet_plans', COUNT(*) FROM womens_diet_plans;

-- Show RLS policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename IN ('womens_health_profiles', 'womens_diet_plans')
ORDER BY tablename, policyname;
