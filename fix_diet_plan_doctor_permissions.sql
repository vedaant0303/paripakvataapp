-- Fix Diet Plan Doctor Permissions
-- This allows doctors to edit patient diet plans
-- Run this in Supabase SQL Editor

-- Step 1: Ensure updated_at column exists
ALTER TABLE womens_diet_plans 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- Step 2: Create function to check if user is a doctor
CREATE OR REPLACE FUNCTION is_doctor(check_user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM doctors WHERE user_id = check_user_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 3: Create function to check if doctor has access to patient
CREATE OR REPLACE FUNCTION doctor_has_patient_access(doctor_user_id UUID, patient_user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 
    FROM doctor_patients dp
    WHERE dp.doctor_id IN (SELECT id FROM doctors WHERE user_id = doctor_user_id)
    AND dp.patient_id = patient_user_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 4: Add doctor permissions to womens_diet_plans policies

-- Doctors can view their patients' diet plans
DROP POLICY IF EXISTS "Doctors can view patient diet plans" ON womens_diet_plans;
CREATE POLICY "Doctors can view patient diet plans"
  ON womens_diet_plans FOR SELECT
  USING (
    auth.uid() = user_id 
    OR 
    doctor_has_patient_access(auth.uid(), user_id)
  );

-- Doctors can update their patients' diet plans
DROP POLICY IF EXISTS "Doctors can update patient diet plans" ON womens_diet_plans;
CREATE POLICY "Doctors can update patient diet plans"
  ON womens_diet_plans FOR UPDATE
  USING (
    auth.uid() = user_id 
    OR 
    doctor_has_patient_access(auth.uid(), user_id)
  );

-- Doctors can insert diet plans for their patients
DROP POLICY IF EXISTS "Doctors can insert patient diet plans" ON womens_diet_plans;
CREATE POLICY "Doctors can insert patient diet plans"
  ON womens_diet_plans FOR INSERT
  WITH CHECK (
    auth.uid() = user_id 
    OR 
    doctor_has_patient_access(auth.uid(), user_id)
  );

-- Doctors can delete their patients' diet plans
DROP POLICY IF EXISTS "Doctors can delete patient diet plans" ON womens_diet_plans;
CREATE POLICY "Doctors can delete patient diet plans"
  ON womens_diet_plans FOR DELETE
  USING (
    auth.uid() = user_id 
    OR 
    doctor_has_patient_access(auth.uid(), user_id)
  );

-- Step 5: Ensure trigger exists for auto-updating updated_at
DROP TRIGGER IF EXISTS update_diet_plans_updated_at ON womens_diet_plans;
CREATE TRIGGER update_diet_plans_updated_at
  BEFORE UPDATE ON womens_diet_plans
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Step 6: Verify setup
DO $$
BEGIN
  RAISE NOTICE '✅ DIET PLAN DOCTOR PERMISSIONS FIXED!';
  RAISE NOTICE '';
  RAISE NOTICE 'What was fixed:';
  RAISE NOTICE '1. ✅ Added updated_at column (if missing)';
  RAISE NOTICE '2. ✅ Created doctor access check functions';
  RAISE NOTICE '3. ✅ Added SELECT policy for doctors';
  RAISE NOTICE '4. ✅ Added UPDATE policy for doctors';
  RAISE NOTICE '5. ✅ Added INSERT policy for doctors';
  RAISE NOTICE '6. ✅ Added DELETE policy for doctors';
  RAISE NOTICE '7. ✅ Created trigger for auto-updating timestamps';
  RAISE NOTICE '';
  RAISE NOTICE '🎯 Doctors can now:';
  RAISE NOTICE '   - View patient diet plans';
  RAISE NOTICE '   - Edit patient diet plans';
  RAISE NOTICE '   - Create diet plans for patients';
  RAISE NOTICE '   - Delete patient diet plans';
  RAISE NOTICE '';
  RAISE NOTICE '✅ Test the diet plan editor in the app now!';
END $$;

-- Show current policies
SELECT 
  tablename,
  policyname,
  cmd AS operation,
  CASE 
    WHEN policyname LIKE '%Doctor%' THEN '👨‍⚕️ Doctor Access'
    ELSE '👤 Patient Access'
  END AS access_type
FROM pg_policies 
WHERE tablename = 'womens_diet_plans'
ORDER BY policyname;
