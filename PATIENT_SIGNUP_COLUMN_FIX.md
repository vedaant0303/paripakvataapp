# ✅ FIXED: Patient Signup Column Names

## 🐛 The Problem:
Patient signup was using wrong column names (`id` instead of `user_id`, `name` instead of `full_name`), so profiles weren't being saved!

## ✅ The Fix:
Updated `lib/main.dart` patient signup to use:
- `'user_id'` instead of `'id'`
- `'full_name'` instead of `'name'`  
- `'pregnancy_week'` instead of `'pregnancy_months'`

## 🧪 Test Now:

### **Create New Test Patient:**
1. Logout from doctor
2. Role Selection → "Sign in as Patient"
3. Create account with:
   - Email: `testpatient999@gmail.com`
   - Name: Test Patient
   - Password: Test@123
   - Age: 28, pregnant, 5 months
4. Complete signup
5. ✅ Profile should be saved now!

### **Add Patient from Doctor:**
1. Login as doctor
2. Add Patient → Enter: `testpatient999@gmail.com`
3. ✅ Should work now!

---

**Status:** ✅ FIXED - Restart app and create new test patient to verify!
