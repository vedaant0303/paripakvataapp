-- ============================================
-- FIX DOCTOR RLS POLICIES
-- ============================================
-- This SQL fixes Row Level Security policies for doctors table and patient data access

-- 1. Drop ALL existing policies on doctors table
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'doctors') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON doctors';
    END LOOP;
END $$;

-- 2. Create policy to allow doctor account creation
CREATE POLICY "Allow doctor signup"
ON doctors
FOR INSERT
TO authenticated, anon
WITH CHECK (true);

-- 3. Allow doctors to read their own profile
CREATE POLICY "Doctors can read own profile"
ON doctors
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

-- 4. Allow doctors to update their own profile
CREATE POLICY "Doctors can update own profile"
ON doctors
FOR UPDATE
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- 5. Drop and recreate scan_reports policies
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'scan_reports') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON scan_reports';
    END LOOP;
END $$;

CREATE POLICY "Doctors can read their patients' scan reports"
ON scan_reports
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM doctor_patients dp
    INNER JOIN doctors d ON dp.doctor_id = d.id
    WHERE d.user_id = auth.uid()
    AND dp.patient_id = scan_reports.user_id
  )
);

CREATE POLICY "Users can read own scan reports"
ON scan_reports
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Users can insert own scan reports"
ON scan_reports
FOR INSERT
TO authenticated
WITH CHECK (user_id = auth.uid());

-- 6. Drop and recreate womens_diet_plans policies
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'womens_diet_plans') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON womens_diet_plans';
    END LOOP;
END $$;

CREATE POLICY "Doctors can read their patients' diet plans"
ON womens_diet_plans
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM doctor_patients dp
    INNER JOIN doctors d ON dp.doctor_id = d.id
    WHERE d.user_id = auth.uid()
    AND dp.patient_id = womens_diet_plans.user_id
  )
);

CREATE POLICY "Users can read own diet plans"
ON womens_diet_plans
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Users can insert own diet plans"
ON womens_diet_plans
FOR INSERT
TO authenticated
WITH CHECK (user_id = auth.uid());

-- 7. Drop and recreate doctor_patients table policies
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'doctor_patients') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON doctor_patients';
    END LOOP;
END $$;

CREATE POLICY "Doctors can read their patients"
ON doctor_patients
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM doctors
    WHERE doctors.id = doctor_patients.doctor_id
    AND doctors.user_id = auth.uid()
  )
);

CREATE POLICY "Doctors can add patients"
ON doctor_patients
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1 FROM doctors
    WHERE doctors.id = doctor_patients.doctor_id
    AND doctors.user_id = auth.uid()
  )
);

-- ============================================
-- VERIFICATION
-- ============================================

-- Check all policies on doctors table
SELECT 'doctors' as table_name, policyname, cmd
FROM pg_policies
WHERE tablename = 'doctors'
ORDER BY policyname;

-- Check all policies on scan_reports table
SELECT 'scan_reports' as table_name, policyname, cmd
FROM pg_policies
WHERE tablename = 'scan_reports'
ORDER BY policyname;

-- Check all policies on womens_diet_plans table
SELECT 'womens_diet_plans' as table_name, policyname, cmd
FROM pg_policies
WHERE tablename = 'womens_diet_plans'
ORDER BY policyname;

-- Check all policies on doctor_patients table
SELECT 'doctor_patients' as table_name, policyname, cmd
FROM pg_policies
WHERE tablename = 'doctor_patients'
ORDER BY policyname;

-- Summary
SELECT 
    'doctors' as table_name, 
    COUNT(*) as policy_count
FROM pg_policies 
WHERE tablename = 'doctors'
UNION ALL
SELECT 
    'scan_reports' as table_name, 
    COUNT(*) as policy_count
FROM pg_policies 
WHERE tablename = 'scan_reports'
UNION ALL
SELECT 
    'womens_diet_plans' as table_name, 
    COUNT(*) as policy_count
FROM pg_policies 
WHERE tablename = 'womens_diet_plans'
UNION ALL
SELECT 
    'doctor_patients' as table_name, 
    COUNT(*) as policy_count
FROM pg_policies 
WHERE tablename = 'doctor_patients';
