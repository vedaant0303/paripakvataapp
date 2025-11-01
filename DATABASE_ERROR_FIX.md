# 🔧 FIX: "relation user_profiles does not exist" Error

## ❌ Problem
When running `doctors_database.sql`, you get:
```
ERROR: 42P01: relation "user_profiles" does not exist
```

This means the `user_profiles` table doesn't exist in your Supabase database yet.

---

## ✅ Solution Options

### Option 1: Use Complete SQL (RECOMMENDED)
**File**: `doctors_database_complete.sql`

This file creates EVERYTHING from scratch including the `user_profiles` table.

**Steps**:
1. Open Supabase Dashboard
2. Go to **SQL Editor**
3. Copy ALL contents from `doctors_database_complete.sql`
4. Click **Run**
5. ✅ Done!

**What it does**:
- ✅ Creates `user_profiles` table (if not exists)
- ✅ Creates `doctors` table
- ✅ Creates `doctor_patients` junction table
- ✅ Adds `patient_unique_id` column
- ✅ Creates auto-generation function and trigger
- ✅ Inserts 4 predefined doctors
- ✅ Sets up RLS policies
- ✅ Grants permissions

---

### Option 2: Quick Fix (If you have user_profiles)
**File**: `doctors_database_quick_fix.sql`

Use this if you already have a `user_profiles` table and just need to add the patient ID functionality.

**Steps**:
1. Open Supabase Dashboard
2. Go to **SQL Editor**
3. Copy ALL contents from `doctors_database_quick_fix.sql`
4. Click **Run**
5. ✅ Done!

---

## 🔍 How to Check What Tables You Have

Before running any SQL, check what tables exist:

**Run this query in Supabase SQL Editor**:
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```

**If you see**:
- ❌ No `user_profiles` → Use `doctors_database_complete.sql`
- ✅ Has `user_profiles` → Use `doctors_database_quick_fix.sql`

---

## 📋 What Each File Does

### `doctors_database_complete.sql` (Full Setup)
```
├── Creates user_profiles table (patient info)
├── Creates doctors table (doctor credentials)
├── Creates doctor_patients table (relationships)
├── Creates generate_patient_unique_id() function
├── Creates auto-trigger for patient IDs
├── Inserts 4 doctors (DR001-DR004)
├── Sets up RLS policies
└── Grants permissions
```

### `doctors_database_quick_fix.sql` (Minimal Setup)
```
├── Adds patient_unique_id to existing user_profiles
├── Creates doctors table
├── Creates doctor_patients table
├── Creates generation function and trigger
├── Inserts 4 doctors
└── Sets up basic permissions
```

### `doctors_database.sql` (Original - SKIP THIS)
```
❌ Assumes user_profiles already exists
❌ Will fail with the error you got
✅ Use one of the above files instead
```

---

## 🧪 Testing After Running SQL

### Test 1: Check Tables Created
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('user_profiles', 'doctors', 'doctor_patients');
```

**Expected output**:
```
user_profiles
doctors
doctor_patients
```

### Test 2: Check Doctors Added
```sql
SELECT doctor_id, full_name, specialization 
FROM doctors;
```

**Expected output**:
```
DR001 | Dr. Priya Sharma | Gynecologist & Obstetrician
DR002 | Dr. Anjali Desai | Prenatal Care Specialist
DR003 | Dr. Meera Patel | Maternal-Fetal Medicine
DR004 | Dr. Kavita Reddy | Women's Health Expert
```

### Test 3: Test Patient ID Generation
```sql
SELECT generate_patient_unique_id();
```

**Expected output**: Something like `PT5K7M9A2W`

---

## 🎯 Recommended Steps

**For most users (fresh setup)**:

1. ✅ Use `doctors_database_complete.sql`
2. Run in Supabase SQL Editor
3. Verify tables created (Test 1)
4. Verify doctors added (Test 2)
5. Test ID generation (Test 3)
6. ✅ Continue with app setup

---

## 🔄 If You Get Other Errors

### Error: "function uuid_generate_v4() does not exist"
**Fix**: Run this first:
```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
```

### Error: "permission denied"
**Fix**: Make sure you're using the Supabase SQL Editor (not psql) and logged in as owner.

### Error: "constraint violation" when inserting doctors
**Fix**: Doctors already exist! This is fine. The `ON CONFLICT DO NOTHING` handles this.

### Error: "relation auth.users does not exist"
**Fix**: This shouldn't happen in Supabase. Check you're in the correct project.

---

## 📝 Summary

**Quick Decision Tree**:

```
Do you have user_profiles table?
│
├─ NO  → Use doctors_database_complete.sql ✅
│        (Creates everything from scratch)
│
└─ YES → Use doctors_database_quick_fix.sql ✅
         (Just adds doctor functionality)

NEVER use doctors_database.sql directly!
(It's the old version that caused the error)
```

---

## 🚀 After SQL Runs Successfully

1. ✅ SQL setup complete
2. ✅ Tables created
3. ✅ Doctors added
4. ✅ Ready to test app

**Next steps**:
- Configure Gmail SMTP in `email_service.dart`
- Add routes to `main.dart`
- Run the app: `flutter run`
- Test doctor login: DR001 / Doctor@123

---

**Status**: Ready to fix the error! Use `doctors_database_complete.sql` 🚀
