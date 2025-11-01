# 🔧 Fix: Allow Doctors to Search Patients by Email

## 🐛 The Problem:

When you try to add a patient by email, you see:
> **"❌ Patient not found with this email"**

Even though the patient exists in your Supabase (you can see `dinesh1302it@gmail.com` in auth.users)!

## 🔍 Root Cause:

**Row Level Security (RLS)** on the `user_profiles` table has this policy:
```sql
"Users can view own profile"
USING (auth.uid() = user_id)
```

This means:
- ✅ Patients can see their own profile
- ❌ Doctors **CANNOT** see patient profiles
- ❌ Doctors **CANNOT** search for patients by email

When the doctor tries to find a patient:
```dart
await _supabase.from('user_profiles')
  .select('user_id, full_name, email, patient_unique_id')
  .eq('email', patientEmail)
  .maybeSingle();
```

Supabase blocks it because the RLS policy doesn't allow doctors to read `user_profiles`!

## ✅ The Solution:

**Update the RLS policy** to allow doctors to read patient profiles.

### **Step 1: Run This SQL**

1. Open **Supabase Dashboard** → **SQL Editor**
2. Copy and paste this SQL:

```sql
-- Drop the old restrictive policy
DROP POLICY IF EXISTS "Users can view own profile" ON user_profiles;

-- Add new policy that allows doctors to view all patient profiles
CREATE POLICY "Doctors can view all patient profiles"
ON user_profiles FOR SELECT
USING (
    -- Allow if user is viewing their own profile
    auth.uid() = user_id
    OR
    -- Allow if user is a doctor (exists in doctors table)
    EXISTS (
        SELECT 1 FROM doctors
        WHERE doctors.user_id = auth.uid()
    )
);
```

3. Click **Run**
4. ✅ You should see "Success. No rows returned"

### **What This Does:**

**OLD Policy:**
- Only patients can see their own profile
- Doctors blocked from seeing any patient data

**NEW Policy:**
- ✅ Patients can still see their own profile
- ✅ Doctors can see ALL patient profiles (needed to search/add patients)
- ✅ Secure: Only authenticated doctors (who exist in `doctors` table)

## 🧪 Test After Running SQL:

### **Step 1: Restart Your App**

```powershell
# In VS Code terminal, stop the app (Ctrl+C if running)
flutter run
```

### **Step 2: Login as Doctor**

1. Role Selection → "Sign in as Doctor"
2. Login with your doctor account:
   - Email: vedaantambolkar24@gmail.com
   - Password: (your password)

### **Step 3: Add Patient by Email**

1. Doctor Dashboard → Click **"Add Patient"**
2. Enter patient email: **`dinesh1302it@gmail.com`**
3. Click **"Add Patient"**
4. ✅ Should now see: **"✅ Dinesh (PT...) added successfully!"**

### **Step 4: Verify Patient Appears**

1. ✅ Patient card should appear in "My Patients" list
2. ✅ Shows patient name, ID, phone, pregnancy week
3. ✅ Can click on patient to view details

## 📊 Visual Guide:

### **Before Fix:**
```
Doctor Login → Dashboard → Add Patient
         ↓
Enter: dinesh1302it@gmail.com
         ↓
Query user_profiles by email
         ↓
❌ RLS BLOCKS (doctor not allowed to read)
         ↓
"Patient not found" (even though they exist!)
```

### **After Fix:**
```
Doctor Login → Dashboard → Add Patient
         ↓
Enter: dinesh1302it@gmail.com
         ↓
Query user_profiles by email
         ↓
✅ RLS ALLOWS (doctor authenticated + exists in doctors table)
         ↓
✅ Patient found! → Add to doctor_patients
         ↓
"✅ Dinesh (PT8A4B2C1D) added successfully!"
```

## 🔐 Security Notes:

**This is secure because:**
- ✅ Only authenticated users can query (anonymous users blocked)
- ✅ Only users who exist in `doctors` table can see patient profiles
- ✅ Patients can still only see their own profile
- ✅ Doctors can only ADD patients, not modify patient data
- ✅ Each doctor-patient link is tracked in `doctor_patients` table

**This does NOT allow:**
- ❌ Anonymous users to see patient data
- ❌ Patients to see other patients' data
- ❌ Doctors to modify patient profiles
- ❌ Unauthenticated access

## 📋 Complete Flow After Fix:

### **1. Patient Registration:**
```
Patient Signs Up → Creates auth.users entry
     ↓
Patient completes profile → Creates user_profiles entry
     ↓
Patient gets unique ID (e.g., PT8A4B2C1D)
```

### **2. Doctor Registration:**
```
Doctor Signs Up → Creates auth.users entry
     ↓
Doctor profile created → Saved to doctors table
     ↓
Doctor can login
```

### **3. Doctor Adds Patient:**
```
Doctor enters patient email → Searches user_profiles
     ↓
✅ RLS allows (doctor in doctors table)
     ↓
Patient found → Get user_id, name, patient_unique_id
     ↓
Insert into doctor_patients table (doctor_id + patient_id)
     ↓
✅ Success! Patient appears in doctor's dashboard
```

### **4. Doctor Views Patient:**
```
Doctor dashboard → Loads patients
     ↓
Joins doctor_patients with user_profiles
     ↓
✅ RLS allows (doctor viewing their own patients)
     ↓
Shows patient cards with name, ID, phone, etc.
```

## 🎯 Alternative: Simplify RLS (Less Secure)

If you want a simpler policy (less secure, for testing only):

```sql
-- TESTING ONLY - Allow all authenticated users to read user_profiles
DROP POLICY IF EXISTS "Users can view own profile" ON user_profiles;
DROP POLICY IF EXISTS "Doctors can view all patient profiles" ON user_profiles;

CREATE POLICY "Authenticated users can view profiles"
ON user_profiles FOR SELECT
USING (auth.role() = 'authenticated');
```

⚠️ **Not recommended for production** - this allows any authenticated user (even patients) to see all patient profiles.

## ✅ Files Created:

I've created a SQL file for you:
- **`allow_doctors_read_patients.sql`** - Ready to run in Supabase SQL Editor

## 🚀 Next Steps:

1. **Run the SQL** in Supabase SQL Editor (from `allow_doctors_read_patients.sql`)
2. **Restart your app**: `flutter run`
3. **Test adding patient** by email: `dinesh1302it@gmail.com`
4. **Verify success** - patient should appear in doctor dashboard

---

**Status:** ⚠️ Waiting for you to run SQL
**Once SQL is run:** ✅ Doctors can search and add patients by email!

**Let me know when you've run the SQL and I'll help you test!** 🎉
