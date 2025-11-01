-- SQL Update: Add Diet Type and Cuisine Preference to Health Profiles
-- Run this in Supabase SQL Editor

-- Add new columns to womens_health_profiles table
ALTER TABLE womens_health_profiles 
ADD COLUMN IF NOT EXISTS diet_type TEXT DEFAULT 'vegetarian' 
  CHECK (diet_type IN ('vegetarian', 'non_vegetarian', 'vegan', 'eggetarian')),
ADD COLUMN IF NOT EXISTS cuisine_preference TEXT DEFAULT 'indian' 
  CHECK (cuisine_preference IN ('indian', 'italian', 'chinese', 'mexican', 'mediterranean', 'continental', 'asian', 'mixed'));

-- Add comment for documentation
COMMENT ON COLUMN womens_health_profiles.diet_type IS 'Dietary preference: vegetarian, non_vegetarian, vegan, eggetarian';
COMMENT ON COLUMN womens_health_profiles.cuisine_preference IS 'Preferred cuisine style for meal planning';

-- Check doctors table id type and add appropriate column
DO $$
DECLARE
    doctors_id_type TEXT;
BEGIN
    -- Get the data type of doctors.id column
    SELECT data_type INTO doctors_id_type
    FROM information_schema.columns
    WHERE table_name = 'doctors' AND column_name = 'id';
    
    -- Add doctor_edited flag and doctor_id to diet plans based on type
    IF doctors_id_type = 'uuid' THEN
        ALTER TABLE womens_diet_plans
        ADD COLUMN IF NOT EXISTS doctor_edited BOOLEAN DEFAULT false,
        ADD COLUMN IF NOT EXISTS edited_by_doctor_id UUID,
        ADD COLUMN IF NOT EXISTS last_edited_at TIMESTAMP WITH TIME ZONE;
        
        -- Add foreign key constraint for UUID
        IF NOT EXISTS (
            SELECT 1 FROM information_schema.table_constraints 
            WHERE constraint_name = 'womens_diet_plans_edited_by_doctor_id_fkey'
        ) THEN
            ALTER TABLE womens_diet_plans
            ADD CONSTRAINT womens_diet_plans_edited_by_doctor_id_fkey
            FOREIGN KEY (edited_by_doctor_id) REFERENCES doctors(id);
        END IF;
    ELSIF doctors_id_type = 'bigint' THEN
        ALTER TABLE womens_diet_plans
        ADD COLUMN IF NOT EXISTS doctor_edited BOOLEAN DEFAULT false,
        ADD COLUMN IF NOT EXISTS edited_by_doctor_id BIGINT,
        ADD COLUMN IF NOT EXISTS last_edited_at TIMESTAMP WITH TIME ZONE;
        
        -- Add foreign key constraint for BIGINT
        IF NOT EXISTS (
            SELECT 1 FROM information_schema.table_constraints 
            WHERE constraint_name = 'womens_diet_plans_edited_by_doctor_id_fkey'
        ) THEN
            ALTER TABLE womens_diet_plans
            ADD CONSTRAINT womens_diet_plans_edited_by_doctor_id_fkey
            FOREIGN KEY (edited_by_doctor_id) REFERENCES doctors(id);
        END IF;
    ELSE
        RAISE EXCEPTION 'Unsupported doctors.id type: %', doctors_id_type;
    END IF;
END $$;

-- Create index for doctor queries
CREATE INDEX IF NOT EXISTS idx_diet_plans_doctor_edited ON womens_diet_plans(doctor_edited);
CREATE INDEX IF NOT EXISTS idx_diet_plans_edited_by_doctor ON womens_diet_plans(edited_by_doctor_id);

-- Update RLS policies to allow doctors to view and edit their patients' diet plans
-- (Assuming doctors have access to their assigned patients)

-- Policy: Doctors can view diet plans of their patients
-- Note: Adjust this policy based on your patient-doctor relationship structure
DROP POLICY IF EXISTS "Doctors can view their patients diet plans" ON womens_diet_plans;
CREATE POLICY "Doctors can view their patients diet plans" 
  ON womens_diet_plans FOR SELECT 
  USING (
    auth.uid() = user_id -- Patients can see their own
    OR
    EXISTS (
      SELECT 1 FROM doctors 
      WHERE doctors.user_id = auth.uid()
      AND doctors.id = womens_diet_plans.edited_by_doctor_id
    )
    OR 
    EXISTS (
      SELECT 1 FROM doctor_patients
      WHERE doctor_patients.patient_id = womens_diet_plans.user_id
      AND doctor_patients.doctor_id IN (
        SELECT id FROM doctors WHERE user_id = auth.uid()
      )
    )
  );

-- Policy: Doctors can update diet plans
DROP POLICY IF EXISTS "Doctors can update diet plans" ON womens_diet_plans;
CREATE POLICY "Doctors can update diet plans" 
  ON womens_diet_plans FOR UPDATE 
  USING (
    auth.uid() = user_id -- Patients can update their own
    OR
    EXISTS (
      SELECT 1 FROM doctor_patients
      WHERE doctor_patients.patient_id = womens_diet_plans.user_id
      AND doctor_patients.doctor_id IN (
        SELECT id FROM doctors WHERE user_id = auth.uid()
      )
    )
  );

-- Policy: Doctors can view health profiles of their patients
DROP POLICY IF EXISTS "Doctors can view their patients health profiles" ON womens_health_profiles;
CREATE POLICY "Doctors can view their patients health profiles" 
  ON womens_health_profiles FOR SELECT 
  USING (
    auth.uid() = user_id -- Patients can see their own
    OR
    EXISTS (
      SELECT 1 FROM doctor_patients
      WHERE doctor_patients.patient_id = womens_health_profiles.user_id
      AND doctor_patients.doctor_id IN (
        SELECT id FROM doctors WHERE user_id = auth.uid()
      )
    )
  );

-- Create function to log diet plan edits
CREATE OR REPLACE FUNCTION log_diet_plan_edit()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.doctor_edited = true AND OLD.doctor_edited = false THEN
    NEW.last_edited_at = NOW();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for logging diet plan edits
DROP TRIGGER IF EXISTS trigger_log_diet_plan_edit ON womens_diet_plans;
CREATE TRIGGER trigger_log_diet_plan_edit
  BEFORE UPDATE ON womens_diet_plans
  FOR EACH ROW
  EXECUTE FUNCTION log_diet_plan_edit();

-- Verify changes
SELECT 
  column_name, 
  data_type, 
  column_default,
  is_nullable
FROM information_schema.columns
WHERE table_name = 'womens_health_profiles'
  AND column_name IN ('diet_type', 'cuisine_preference')
ORDER BY column_name;

SELECT 
  column_name, 
  data_type, 
  column_default,
  is_nullable
FROM information_schema.columns
WHERE table_name = 'womens_diet_plans'
  AND column_name IN ('doctor_edited', 'edited_by_doctor_id', 'last_edited_at')
ORDER BY column_name;

-- Display success message
SELECT 
  'Diet preferences and doctor editing features added successfully!' AS status,
  'Run this SQL in Supabase to enable the new features' AS instruction;
