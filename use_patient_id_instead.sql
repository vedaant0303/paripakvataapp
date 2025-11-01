-- ============================================
-- ALTERNATIVE APPROACH: Use Patient ID Instead of Email
-- ============================================
-- This approach avoids user_profiles entirely
-- Doctors add patients by Patient ID (PT12345678)
-- Patient data comes from scan_reports and diet_plans

-- 1. Recreate doctor_patients with patient_unique_id
DROP TABLE IF EXISTS doctor_patients CASCADE;

CREATE TABLE doctor_patients (
    id BIGSERIAL PRIMARY KEY,
    doctor_id BIGINT REFERENCES doctors(id) ON DELETE CASCADE,
    patient_unique_id VARCHAR(20) NOT NULL,  -- PT12345678
    patient_email TEXT,                       -- Optional
    patient_name TEXT,                        -- Optional
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(doctor_id, patient_unique_id)
);

-- 2. RLS for doctor_patients
ALTER TABLE doctor_patients ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Doctors can view their patients"
ON doctor_patients FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM doctors
        WHERE doctors.id = doctor_patients.doctor_id
        AND doctors.user_id = auth.uid()
    )
);

CREATE POLICY "Doctors can add patients"
ON doctor_patients FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1 FROM doctors
        WHERE doctors.id = doctor_patients.doctor_id
        AND doctors.user_id = auth.uid()
    )
);

CREATE POLICY "Doctors can remove patients"
ON doctor_patients FOR DELETE
USING (
    EXISTS (
        SELECT 1 FROM doctors
        WHERE doctors.id = doctor_patients.doctor_id
        AND doctors.user_id = auth.uid()
    )
);

-- 3. Allow doctors to read scan_reports
DROP POLICY IF EXISTS "Doctors can view their patients reports" ON scan_reports;

CREATE POLICY "Doctors can view their patients reports"
ON scan_reports FOR SELECT
USING (
    auth.uid() = user_id
    OR
    EXISTS (
        SELECT 1 FROM doctor_patients
        JOIN doctors ON doctors.id = doctor_patients.doctor_id
        WHERE doctors.user_id = auth.uid()
        AND doctor_patients.patient_unique_id = scan_reports.patient_id
    )
);

-- 4. Allow doctors to read diet_plans
DROP POLICY IF EXISTS "Doctors can view their patients diet plans" ON diet_plans;

CREATE POLICY "Doctors can view their patients diet plans"
ON diet_plans FOR SELECT
USING (
    auth.uid() = user_id
    OR
    EXISTS (
        SELECT 1 FROM doctor_patients
        JOIN doctors ON doctors.id = doctor_patients.doctor_id
        WHERE doctors.user_id = auth.uid()
        AND doctor_patients.patient_unique_id = diet_plans.patient_id
    )
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_doctor_patients_patient_id ON doctor_patients(patient_unique_id);
CREATE INDEX IF NOT EXISTS idx_scan_reports_patient_id ON scan_reports(patient_id);
CREATE INDEX IF NOT EXISTS idx_diet_plans_patient_id ON diet_plans(patient_id);
