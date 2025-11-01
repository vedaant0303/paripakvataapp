# 🚨 IMPORTANT: Run This SQL First!

## ❌ Error You're Seeing:
```
Login failed: Exception: Invalid Doctor ID. Please check your emergency credentials.
```

## ✅ Solution: Run SQL in Supabase

### **Quick Fix Steps:**

#### **Step 1: Open Supabase**
```
1. Go to: https://supabase.com
2. Login to your account
3. Select your Paripakvata project
```

#### **Step 2: Open SQL Editor**
```
1. Click "SQL Editor" in left sidebar
2. Click "New query"
```

#### **Step 3: Copy & Paste SQL**
```
1. Open file: add_emergency_doctor_access.sql
2. Select ALL content (Ctrl+A)
3. Copy (Ctrl+C)
4. Paste in Supabase SQL Editor
```

#### **Step 4: Run SQL**
```
1. Click "RUN" button (or press F5)
2. Wait for completion
3. Check for success messages
```

#### **Step 5: Verify**
```sql
-- Run this query to verify:
SELECT 
    name,
    email,
    emergency_doctor_id,
    is_emergency_access
FROM doctors
WHERE is_emergency_access = true;

-- You should see:
-- DR-EMG-12345 | Dr. Emergency Response
-- DR-EMG-67890 | Dr. Urgent Care
```

---

## 📋 Alternative: Copy-Paste Ready SQL

If you want to run it quickly, here's the essential SQL:

```sql
-- Add emergency access columns
ALTER TABLE doctors
ADD COLUMN IF NOT EXISTS emergency_doctor_id VARCHAR(50) UNIQUE,
ADD COLUMN IF NOT EXISTS is_emergency_access BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS emergency_access_granted_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS emergency_access_granted_by VARCHAR(255);

-- Create index
CREATE INDEX IF NOT EXISTS idx_doctors_emergency_id 
ON doctors(emergency_doctor_id) 
WHERE emergency_doctor_id IS NOT NULL;

-- Insert test emergency doctor 1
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

-- Insert test emergency doctor 2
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

-- Verify
SELECT 
    name,
    email,
    emergency_doctor_id,
    is_emergency_access
FROM doctors
WHERE is_emergency_access = true;
```

---

## 🧪 After Running SQL, Test Again:

### **Test Emergency Login:**
```
1. Open app
2. Go to "Sign in as Doctor"
3. Toggle to "Emergency Access" (red)
4. Enter: DR-EMG-12345
5. Tap "🚨 Emergency Login"
6. ✅ Should work now!
```

---

## 🔍 Troubleshooting

### **Problem: SQL Error "column does not exist"**
**Solution:** 
```sql
-- Check what columns exist in doctors table:
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'doctors';

-- If emergency columns missing, add them manually
```

### **Problem: Still getting "Invalid Doctor ID"**
**Solution:**
```sql
-- Check if records were created:
SELECT * FROM doctors WHERE emergency_doctor_id LIKE 'DR-EMG%';

-- If empty, try inserting again without ON CONFLICT clause
```

### **Problem: "RLS policy" error**
**Solution:**
```sql
-- Temporarily disable RLS for testing:
ALTER TABLE doctors DISABLE ROW LEVEL SECURITY;

-- Insert records
-- Then re-enable:
ALTER TABLE doctors ENABLE ROW LEVEL SECURITY;
```

---

## 📝 Checklist

Before testing emergency login:
- [ ] SQL file run in Supabase
- [ ] No errors in SQL execution
- [ ] Verified records exist with query
- [ ] Saw 2 emergency doctors (DR-EMG-12345 and DR-EMG-67890)
- [ ] App restarted (close and reopen)
- [ ] Internet connection active

---

## 🎯 Expected Result

After running SQL successfully:

### **In Supabase:**
✅ `emergency_doctor_id` column exists in `doctors` table
✅ 2 emergency doctors created
✅ Can query and see the records

### **In App:**
✅ Enter DR-EMG-12345
✅ Login succeeds
✅ Doctor dashboard appears
✅ Can view patient records

---

## 🚀 Quick Commands

### **Check if SQL ran:**
```sql
SELECT COUNT(*) FROM doctors WHERE is_emergency_access = true;
-- Should return: 2
```

### **Get Doctor IDs:**
```sql
SELECT emergency_doctor_id FROM doctors WHERE is_emergency_access = true;
-- Should return: DR-EMG-12345, DR-EMG-67890
```

### **Test specific ID:**
```sql
SELECT * FROM doctors WHERE emergency_doctor_id = 'DR-EMG-12345';
-- Should return: Dr. Emergency Response details
```

---

## 💡 Why This Happens

The error occurs because:
1. ❌ App tries to find doctor with ID: DR-EMG-12345
2. ❌ Database doesn't have this record yet
3. ❌ SQL file hasn't been run in Supabase
4. ❌ Emergency doctors don't exist in database

**Solution:** Run the SQL file first! Then test the app.

---

## 📞 Need Help?

If SQL still doesn't work:
1. Check Supabase connection is active
2. Verify you're in correct project
3. Check table name is exactly "doctors"
4. Try running SQL line by line
5. Check Supabase logs for errors

---

**Status:** ⚠️ Database Setup Required
**Action Needed:** Run `add_emergency_doctor_access.sql` in Supabase
**Then:** Test emergency login again

**The app code is correct - just needs the database records!** 🎯
