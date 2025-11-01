# 🔴 CRITICAL FIX: RLS Policy Blocking Doctor Signup & Data Access

## Problem 1: Doctor Signup Fails
**Error:** "new row violates row-level security policy for table 'doctors'"

**Root Cause:** The `doctors` table has RLS (Row Level Security) enabled but no policy allows inserting new doctor records.

## Problem 2: Doctor Can't See Patient Data
**Root Cause:** RLS policies on `scan_reports` and `womens_diet_plans` don't allow doctors to read their patients' data.

---

## ✅ SOLUTION: Run SQL to Fix RLS Policies

### Step 1: Run the SQL File
1. Open **Supabase SQL Editor**
2. Copy all content from `allow_doctors_read_patients.sql`
3. Click **RUN**

### What This SQL Does:

#### 1. Fixes Doctor Signup (Table: `doctors`)
- Creates policy: "Allow doctor signup" - Allows both authenticated and anonymous users to INSERT
- Creates policy: "Doctors can read own profile" - Allows reading own profile
- Creates policy: "Doctors can update own profile" - Allows updating own profile

#### 2. Fixes Doctor Reading Patient Scan Reports (Table: `scan_reports`)
- Creates policy: "Doctors can read their patients' scan reports"
- Logic: If doctor is linked to patient via `doctor_patients` table, allow reading
- Creates policy: "Users can read own scan reports" - Patients can read own data

#### 3. Fixes Doctor Reading Patient Diet Plans (Table: `womens_diet_plans`)
- Creates policy: "Doctors can read their patients' diet plans"
- Logic: If doctor is linked to patient via `doctor_patients` table, allow reading
- Creates policy: "Users can read own diet plans" - Patients can read own data

#### 4. Fixes Doctor-Patient Relationship (Table: `doctor_patients`)
- Creates policy: "Doctors can read their patients" - Allows reading patient list
- Creates policy: "Doctors can add patients" - Allows adding new patients

---

## 🧪 Testing After Running SQL

### Test 1: Doctor Signup ✅
1. Create new doctor account with test data
2. Should succeed without RLS error
3. Should show: "✅ Doctor account created! You can now login."

### Test 2: Doctor Login ✅
1. Login with doctor email/password
2. Should navigate to doctor dashboard

### Test 3: Add Patient ✅
1. Click "Add Patient"
2. Enter: `PT12B5AA6A` or `PT64D3982B`
3. Should add successfully

### Test 4: View Patient Data ✅
1. Click on patient card
2. **Check terminal for debug output:**
   ```
   🔍 Loading reports for user_id: 097bbb40-4b96-4453-a0cf-14487d6d2cd7
   ✅ Reports loaded: 2 reports found
   📋 Reports data: [...]
   ```
3. **Reports tab** should show scan reports
4. **Diet Plan tab** should show diet plan

---

## 🔍 Debug Checklist

After running SQL and testing, check these:

### ✅ Terminal Output Should Show:
```
🔍 Loading reports for user_id: <UUID>
✅ Reports loaded: X reports found
📋 Reports data: [...]
🔍 Loading diet plan for user_id: <UUID>
✅ Diet plan loaded: Found/Not found
📋 Diet plan data: {...}
```

### ❌ If You See Error:
```
❌ Error loading reports: PostgrestException(message: ...)
```
Then RLS policies are still blocking. Re-run the SQL.

### ❌ If You See:
```
✅ Reports loaded: 0 reports found
```
Then either:
- No data exists for that patient (normal if patient hasn't created reports)
- Wrong user_id being passed (check the UUID in the log)

---

## 📊 Expected Results After Fix

### For Patient PT12B5AA6A:
- **Scan Reports:** 2 reports
- **Diet Plans:** 1 plan

### For Patient PT64D3982B:
- **Scan Reports:** 8 reports
- **Diet Plans:** 2 plans

### For Patient PTC434E4D8:
- **Scan Reports:** 1 report
- **Diet Plans:** 0 plans

### For Patient PT55C0C3F1:
- **Scan Reports:** 1 report
- **Diet Plans:** 0 plans

---

## 🚨 If Still Not Working

### Scenario A: Doctor Signup Still Fails
Check if RLS is enabled on doctors table:
```sql
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'doctors';
```
If `rowsecurity = true`, the SQL should have fixed it.

### Scenario B: Can't See Patient Data
1. **Check terminal output** - Look for the debug prints
2. **Verify user_id** - The UUID in the log should match the patient's user_id
3. **Check RLS policies:**
```sql
SELECT policyname, cmd, qual 
FROM pg_policies 
WHERE tablename IN ('scan_reports', 'womens_diet_plans');
```

### Scenario C: Wrong Data Showing
Run this to verify patient has data:
```sql
-- Check PT12B5AA6A's data
SELECT 
    'scan_reports' as table_name,
    COUNT(*) as count
FROM scan_reports
WHERE user_id = (
    SELECT user_id FROM user_profiles 
    WHERE patient_unique_id = 'PT12B5AA6A'
)
UNION ALL
SELECT 
    'womens_diet_plans' as table_name,
    COUNT(*) as count
FROM womens_diet_plans
WHERE user_id = (
    SELECT user_id FROM user_profiles 
    WHERE patient_unique_id = 'PT12B5AA6A'
);
```

---

## 🎯 Action Steps RIGHT NOW

1. **Stop the Flutter app** (if running)

2. **Open Supabase SQL Editor**

3. **Run `allow_doctors_read_patients.sql`** - Copy all content and execute

4. **Wait for success message** - Should show policies created

5. **Restart Flutter app:**
   ```powershell
   flutter run
   ```

6. **Try doctor signup again** - Should work now

7. **Login as doctor**

8. **Add patient** using PT12B5AA6A

9. **Click patient card**

10. **WATCH THE TERMINAL** - Look for the debug output:
    ```
    🔍 Loading reports for user_id: ...
    ✅ Reports loaded: 2 reports found
    ```

11. **Check the UI** - Reports tab should show 2 scan reports

---

## ✨ Success Indicators

- [x] Doctor signup succeeds without RLS error
- [x] Doctor can login
- [x] Doctor can add patient by PT ID
- [x] Patient card appears in dashboard
- [x] Clicking patient shows debug logs in terminal
- [x] Terminal shows: "✅ Reports loaded: X reports found"
- [x] Reports tab shows actual report cards
- [x] Diet Plan tab shows diet plan (if patient has one)

---

**CRITICAL:** You MUST run the SQL first before testing! The RLS policies are blocking everything right now. 🚨
