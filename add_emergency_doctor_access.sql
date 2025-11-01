-- =========================================
-- ADD EMERGENCY DOCTOR ACCESS SYSTEM
-- =========================================
-- This SQL adds emergency login capability for doctors
-- Emergency Doctor IDs are provided by Paripakvata company
-- Date: October 19, 2025
-- =========================================

-- Step 1: Add emergency access columns to doctors table
ALTER TABLE doctors
ADD COLUMN IF NOT EXISTS emergency_doctor_id VARCHAR(50) UNIQUE,
ADD COLUMN IF NOT EXISTS is_emergency_access BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS emergency_access_granted_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS emergency_access_granted_by VARCHAR(255);

-- Step 2: Add comment to columns
COMMENT ON COLUMN doctors.emergency_doctor_id IS 'Unique emergency Doctor ID provided by Paripakvata company (e.g., DR-EMG-12345)';
COMMENT ON COLUMN doctors.is_emergency_access IS 'Flag indicating if this doctor has emergency access privileges';
COMMENT ON COLUMN doctors.emergency_access_granted_at IS 'Timestamp when emergency access was granted';
COMMENT ON COLUMN doctors.emergency_access_granted_by IS 'Admin who granted emergency access';

-- Step 3: Create index for faster emergency ID lookups
CREATE INDEX IF NOT EXISTS idx_doctors_emergency_id 
ON doctors(emergency_doctor_id) 
WHERE emergency_doctor_id IS NOT NULL;

-- Step 4: Insert sample emergency doctor credentials (FOR TESTING ONLY)
-- In production, these should be securely generated and provided by admins

-- Example Emergency Doctor 1
INSERT INTO doctors (
    name,
    email,
    specialty,
    phone,
    license_number,
    emergency_doctor_id,
    is_emergency_access,
    emergency_access_granted_at,
    emergency_access_granted_by,
    is_active
) VALUES (
    'Dr. Emergency Response',
    'emergency1@paripakvata.com',
    'Emergency Medicine',
    '+91-9999999991',
    'EMG-001',
    'DR-EMG-12345',
    true,
    NOW(),
    'Paripakvata Admin',
    true
) ON CONFLICT (email) DO NOTHING;

-- Example Emergency Doctor 2
INSERT INTO doctors (
    name,
    email,
    specialty,
    phone,
    license_number,
    emergency_doctor_id,
    is_emergency_access,
    emergency_access_granted_at,
    emergency_access_granted_by,
    is_active
) VALUES (
    'Dr. Urgent Care',
    'emergency2@paripakvata.com',
    'Obstetrics & Gynecology',
    '+91-9999999992',
    'EMG-002',
    'DR-EMG-67890',
    true,
    NOW(),
    'Paripakvata Admin',
    true
) ON CONFLICT (email) DO NOTHING;

-- Step 5: Create function to generate unique emergency doctor IDs
CREATE OR REPLACE FUNCTION generate_emergency_doctor_id()
RETURNS VARCHAR(50) AS $$
DECLARE
    new_id VARCHAR(50);
    id_exists BOOLEAN;
BEGIN
    LOOP
        -- Generate ID in format: DR-EMG-XXXXX (5 random digits)
        new_id := 'DR-EMG-' || LPAD(FLOOR(RANDOM() * 99999)::TEXT, 5, '0');
        
        -- Check if ID already exists
        SELECT EXISTS(
            SELECT 1 FROM doctors WHERE emergency_doctor_id = new_id
        ) INTO id_exists;
        
        -- Exit loop if ID is unique
        EXIT WHEN NOT id_exists;
    END LOOP;
    
    RETURN new_id;
END;
$$ LANGUAGE plpgsql;

-- Step 6: Create admin function to grant emergency access to existing doctors
CREATE OR REPLACE FUNCTION grant_emergency_access(
    doctor_email VARCHAR(255),
    granted_by VARCHAR(255)
)
RETURNS TABLE(
    success BOOLEAN,
    emergency_id VARCHAR(50),
    message TEXT
) AS $$
DECLARE
    v_doctor_id UUID;
    v_emergency_id VARCHAR(50);
    v_emergency_password VARCHAR(255);
BEGIN
    -- Check if doctor exists
    SELECT id INTO v_doctor_id
    FROM doctors
    WHERE email = doctor_email;
    
    IF v_doctor_id IS NULL THEN
        RETURN QUERY SELECT false, NULL::VARCHAR(50), 'Doctor not found'::TEXT;
        RETURN;
    END IF;
    
    -- Check if already has emergency access
    SELECT emergency_doctor_id INTO v_emergency_id
    FROM doctors
    WHERE id = v_doctor_id AND emergency_doctor_id IS NOT NULL;
    
    IF v_emergency_id IS NOT NULL THEN
        RETURN QUERY SELECT false, v_emergency_id, 'Doctor already has emergency access'::TEXT;
        RETURN;
    END IF;
    
    -- Generate new emergency ID
    v_emergency_id := generate_emergency_doctor_id();
    
    -- Update doctor record
    UPDATE doctors
    SET 
        emergency_doctor_id = v_emergency_id,
        is_emergency_access = true,
        emergency_access_granted_at = NOW(),
        emergency_access_granted_by = granted_by
    WHERE id = v_doctor_id;
    
    RETURN QUERY SELECT 
        true, 
        v_emergency_id, 
        ('Emergency access granted. Doctor ID: ' || v_emergency_id)::TEXT;
END;
$$ LANGUAGE plpgsql;

-- Step 7: Create function to revoke emergency access
CREATE OR REPLACE FUNCTION revoke_emergency_access(doctor_email VARCHAR(255))
RETURNS BOOLEAN AS $$
DECLARE
    v_doctor_id UUID;
BEGIN
    SELECT id INTO v_doctor_id
    FROM doctors
    WHERE email = doctor_email;
    
    IF v_doctor_id IS NULL THEN
        RETURN false;
    END IF;
    
    UPDATE doctors
    SET 
        emergency_doctor_id = NULL,
        is_emergency_access = false
    WHERE id = v_doctor_id;
    
    RETURN true;
END;
$$ LANGUAGE plpgsql;

-- Step 8: Create view for emergency access audit
CREATE OR REPLACE VIEW emergency_access_audit AS
SELECT 
    id,
    name,
    email,
    specialty,
    emergency_doctor_id,
    is_emergency_access,
    emergency_access_granted_at,
    emergency_access_granted_by,
    is_active
FROM doctors
WHERE is_emergency_access = true
ORDER BY emergency_access_granted_at DESC;

-- Step 9: Grant permissions
GRANT SELECT ON emergency_access_audit TO authenticated;

-- =========================================
-- VERIFICATION QUERIES
-- =========================================

-- Check emergency doctors
SELECT 
    name,
    email,
    emergency_doctor_id,
    is_emergency_access,
    emergency_access_granted_at
FROM doctors
WHERE is_emergency_access = true;

-- =========================================
-- SUCCESS MESSAGE
-- =========================================
DO $$
BEGIN
    RAISE NOTICE '✅ Emergency Doctor Access System Setup Complete!';
    RAISE NOTICE '';
    RAISE NOTICE '🚨 EMERGENCY DOCTOR IDs (FOR TESTING):';
    RAISE NOTICE '   Doctor ID: DR-EMG-12345 (Dr. Emergency Response)';
    RAISE NOTICE '   Doctor ID: DR-EMG-67890 (Dr. Urgent Care)';
    RAISE NOTICE '';
    RAISE NOTICE '⚠️  No password required - just enter the Doctor ID to login!';
    RAISE NOTICE '';
    RAISE NOTICE '📝 To grant emergency access to existing doctor:';
    RAISE NOTICE '   SELECT * FROM grant_emergency_access(''doctor@email.com'', ''Admin Name'');';
    RAISE NOTICE '';
    RAISE NOTICE '🔒 Security: Emergency IDs should be:';
    RAISE NOTICE '   - Provided only to authorized personnel';
    RAISE NOTICE '   - Tracked and audited regularly';
    RAISE NOTICE '   - Revoked when no longer needed';
END $$;
