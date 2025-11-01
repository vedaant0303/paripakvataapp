# 🚀 COPY-PASTE THIS SQL INTO SUPABASE

## ⚡ Quick Fix - Just Copy & Run This:

```sql
-- ========================================
-- EMERGENCY DOCTOR SETUP - COPY ALL THIS
-- ========================================

-- Step 1: Add emergency columns to doctors table
ALTER TABLE doctors
ADD COLUMN IF NOT EXISTS emergency_doctor_id VARCHAR(50) UNIQUE,
ADD COLUMN IF NOT EXISTS is_emergency_access BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS emergency_access_granted_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS emergency_access_granted_by VARCHAR(255);

-- Step 2: Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_doctors_emergency_id 
ON doctors(emergency_doctor_id) 
WHERE emergency_doctor_id IS NOT NULL;

-- Step 3: Create Emergency Doctor 1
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

-- Step 4: Create Emergency Doctor 2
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

-- Step 5: Verify it worked
SELECT 
    name,
    email,
    emergency_doctor_id,
    is_emergency_access,
    emergency_access_granted_at
FROM doctors
WHERE is_emergency_access = true;

-- ========================================
-- DONE! You should see 2 doctors above
-- ========================================
```

---

## 📋 Instructions:

1. **Select ALL the SQL above** (from line 5 to end)
2. **Copy it** (Ctrl+C)
3. **Go to Supabase** → SQL Editor
4. **Paste it** (Ctrl+V)
5. **Click RUN** (or press F5)
6. **Check results** - should show 2 doctors at the bottom

---

## ✅ Success Looks Like:

At the bottom of Supabase SQL Editor, you should see:

```
name                    | email                      | emergency_doctor_id | is_emergency_access
Dr. Emergency Response  | emergency1@paripakvata.com | DR-EMG-12345       | true
Dr. Urgent Care         | emergency2@paripakvata.com | DR-EMG-67890       | true
```

---

## 🧪 Then Test in App:

```
Emergency Doctor ID: DR-EMG-12345
or
Emergency Doctor ID: DR-EMG-67890
```

Both should work! ✅

---

**That's it! Just copy, paste, run, and test!** 🎉
