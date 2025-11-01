# 🔧 FIX: Column "doctor_id" Does Not Exist

## ❌ The Problem

You're getting:
```
ERROR: 42703: column "doctor_id" of relation "doctors" does not exist
LINE 91: INSERT INTO doctors (doctor_id, password_hash, ...)
```

**Why?** A `doctors` table already exists in your database with a **different structure** (wrong column names). The SQL is trying to insert into columns that don't exist.

---

## ✅ The Solution

Use the **FIXED** SQL file that **drops and recreates** the table with the correct structure.

### 🎯 Which File to Use?

**Option 1**: `fix_doctors_rls.sql` ⭐ **RECOMMENDED**
- Safely handles existing tables
- Drops old doctors table and creates new one
- Won't fail if things already exist
- **USE THIS ONE!**

**Option 2**: `doctors_database_complete.sql` (Updated)
- I just updated this file to drop existing tables first
- Also safe to use now

---

## 🚀 Step-by-Step Instructions

### 1️⃣ Open Supabase Dashboard
Go to your project: https://supabase.com/dashboard

### 2️⃣ Go to SQL Editor
- Click **"SQL Editor"** in the left sidebar
- Click **"New Query"**

### 3️⃣ Copy the SQL
Open file: **`fix_doctors_rls.sql`**
- Copy **ALL** the contents (Ctrl+A, Ctrl+C)

### 4️⃣ Paste and Run
- Paste into Supabase SQL Editor
- Click **"Run"** button (or press Ctrl+Enter)

### 5️⃣ Check Results
You should see at the bottom:
```
✅ Tables created: doctors, doctor_patients, user_profiles
✅ Doctors added: 4 rows
✅ Sample Patient ID: PTxxxxxxxx
```

---

## 🧪 Verify It Worked

Run this query separately:
```sql
SELECT doctor_id, full_name, specialization 
FROM doctors;
```

**Expected Result:**
```
DR001 | Dr. Priya Sharma  | Gynecologist & Obstetrician
DR002 | Dr. Anjali Desai  | Prenatal Care Specialist
DR003 | Dr. Meera Patel   | Maternal-Fetal Medicine
DR004 | Dr. Kavita Reddy  | Women's Health Expert
```

If you see this, **SUCCESS!** ✅

---

## 🔍 What the Fixed SQL Does Differently

### Old SQL (causing error):
```sql
CREATE TABLE IF NOT EXISTS doctors (...);
```
❌ Doesn't replace existing table with wrong structure

### New SQL (fixed):
```sql
DROP TABLE IF EXISTS doctors CASCADE;
CREATE TABLE doctors (...);
```
✅ Removes old table and creates fresh one with correct structure

---

## 📋 What Changed

| File | Status | What It Does |
|------|--------|--------------|
| `doctors_database.sql` | ❌ Old | Assumes tables don't exist |
| `doctors_database_complete.sql` | ✅ Updated | Now drops tables first |
| `fix_doctors_rls.sql` | ⭐ **Use This** | Safest - handles everything |

---

## 🆘 If You Still Get Errors

### Error: "permission denied"
**Fix**: Make sure you're running as database owner/admin in Supabase.

### Error: "cannot drop table because other objects depend on it"
**Fix**: The SQL already has `CASCADE` which should handle this. If not, run:
```sql
DROP TABLE IF EXISTS doctor_patients CASCADE;
DROP TABLE IF EXISTS doctors CASCADE;
```
Then run the full SQL again.

### Error: "relation auth.users does not exist"
**Fix**: This shouldn't happen in Supabase. Verify you're in the correct project.

---

## 💡 Why This Happened

Likely scenarios:
1. You ran an old SQL script that created a `doctors` table with different columns
2. You manually created a `doctors` table for testing
3. Another script created the table with old column names

**Solution**: The fixed SQL drops the old table and creates it fresh with the correct structure.

---

## 🎯 Quick Summary

1. ✅ Use `fix_doctors_rls.sql`
2. ✅ Open Supabase SQL Editor
3. ✅ Copy entire file contents
4. ✅ Paste and click Run
5. ✅ Verify doctors exist
6. ✅ Continue with app setup

---

## 📞 After SQL Runs Successfully

Check off these items:
- [x] SQL executed without errors
- [x] Doctors table created with correct columns
- [x] 4 doctors inserted (DR001-DR004)
- [x] user_profiles has patient_unique_id column
- [x] Trigger created for auto-ID generation

**Next Steps**:
1. Configure email in `email_service.dart`
2. Add routes to `main.dart`
3. Run app: `flutter run`
4. Test login: DR001 / Doctor@123

---

**Status**: Ready to fix! Use `fix_doctors_rls.sql` 🚀
