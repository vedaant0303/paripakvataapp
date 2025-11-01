# 🚀 HOW TO RUN THE SQL

## Step 1: Copy the SQL

The SQL is in the file: **`use_patient_id_instead.sql`**

Copy ALL the content (it's already open in your editor).

---

## Step 2: Open Supabase Dashboard

1. Go to: **https://supabase.com/dashboard**
2. Sign in to your account
3. Select your project: **paripakvata** (or whatever you named it)

---

## Step 3: Run SQL

1. In the left sidebar, click **"SQL Editor"** (icon looks like </> )
2. Click **"+ New Query"**
3. **Paste** all the SQL from `use_patient_id_instead.sql`
4. Click **"Run"** (or press Ctrl+Enter)
5. ✅ Wait for success message: "Success. No rows returned"

---

## Step 4: Verify Tables Created

1. In left sidebar, click **"Table Editor"**
2. You should see:
   - ✅ `doctors` table
   - ✅ `doctor_patients` table (updated structure)
   - ✅ `scan_reports` table
   - ✅ `diet_plans` table

---

## Step 5: Test the App

```powershell
# In your terminal (PowerShell)
cd C:\Users\hp\OneDrive\Desktop\paripakvata
flutter clean
flutter pub get
flutter run
```

---

## Step 6: Test Doctor Flow

### As Doctor:
1. **Sign up** → Create doctor account with email
2. **Login** → Use your email/password
3. **Add Patient** → Enter Patient ID: `PT12345678`
4. ✅ Should add successfully!
5. ✅ Should see patient's scan reports and diet plans

### As Patient (to get Patient ID):
1. **Sign up** as patient
2. **Check email** → You'll get your PT ID
3. Or check `scan_reports` table → Look for your `patient_id`
4. Give this PT ID to doctor

---

## ✅ What This SQL Does:

1. **Recreates `doctor_patients` table**
   - Stores `patient_unique_id` (PT12345678) instead of user_id
   - Links doctor to patient by ID

2. **Sets up RLS policies**
   - Doctors can only see their own patients
   - Doctors can view scan reports of their patients
   - Doctors can view diet plans of their patients

3. **Creates indexes**
   - Fast lookup by patient_id
   - Efficient queries

---

## 🐛 Troubleshooting:

### Error: "relation 'doctors' does not exist"
**Solution:** First run `doctors_email_auth_system.sql` to create doctors table

### Error: "relation 'scan_reports' does not exist"
**Solution:** Run your existing scan reports SQL first

### Error: "relation 'diet_plans' does not exist"
**Solution:** Run your existing diet planner SQL first

---

## 📊 Database Structure After Running:

```
doctors
├── id (BIGSERIAL)
├── user_id (UUID) → Links to auth.users
├── email
├── name
├── specialty
└── ...

doctor_patients
├── id (BIGSERIAL)
├── doctor_id → Links to doctors.id
├── patient_unique_id (VARCHAR) → PT12345678
└── notes

scan_reports
├── patient_id → PT12345678
├── report_data
└── ...

diet_plans
├── patient_id → PT12345678
├── diet_data
└── ...
```

---

## 🎯 Expected Result:

✅ Doctor can add patients by PT ID
✅ Doctor can see patient scan reports
✅ Doctor can see patient diet plans
✅ No need for user_profiles access!

---

**Now go run it in Supabase!** 🚀
