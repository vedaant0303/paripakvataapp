# 🚨 Emergency Doctor Login - Quick Reference

## 📱 How to Use Emergency Access

### **Step 1: Open Doctor Login**
- Launch Paripakvata app
- Tap "Sign in as Doctor"

### **Step 2: Toggle to Emergency Mode**
- Look for the toggle switch at the top
- Switch from 🔐 "Regular Login" (blue) to 🚨 "Emergency Access" (red)

### **Step 3: Enter Emergency Credentials**
```
Doctor ID: DR-EMG-12345
Password: Emergency@123
```
OR
```
Doctor ID: DR-EMG-67890
Password: Emergency@456
```

### **Step 4: Login**
- Tap "🚨 Emergency Login" button
- Access granted immediately!

---

## 🔐 Regular vs Emergency Login

### **🔐 Regular Login (Blue)**
**When to use:**
- Daily routine access
- Have email account
- Normal situations

**What you need:**
- ✉️ Email address
- 🔑 Password

**Example:**
```
Email: doctor@hospital.com
Password: MySecurePassword123
```

---

### **🚨 Emergency Login (Red)**
**When to use:**
- Emergency situations
- Quick access needed
- Don't have email account yet
- Company-provided credentials

**What you need:**
- 🆔 Emergency Doctor ID
- 🔐 Emergency Password

**Example:**
```
Doctor ID: DR-EMG-12345
Password: Emergency@123
```

---

## 🎯 Visual Guide

### **Login Screen Layout:**

```
┌─────────────────────────────────────┐
│   🏥 Paripakvata Logo              │
│                                     │
│   🩺 Doctor Login                   │
│   Access patient records...         │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 🔐/🚨 [Toggle Switch]       │   │ ← Switch here
│  │ Regular / Emergency         │   │
│  └─────────────────────────────┘   │
│                                     │
│  IF REGULAR (Blue):                 │
│  ┌─────────────────────────────┐   │
│  │ 📧 Email Address            │   │
│  │ doctor@example.com          │   │
│  └─────────────────────────────┘   │
│  ┌─────────────────────────────┐   │
│  │ 🔒 Password                 │   │
│  │ ••••••••••                  │   │
│  └─────────────────────────────┘   │
│  [  Login as Doctor  ]              │
│                                     │
│  IF EMERGENCY (Red):                │
│  ⚠️  Emergency access for          │
│     authorized personnel only       │
│  ┌─────────────────────────────┐   │
│  │ 🆔 Doctor ID                │   │
│  │ DR-EMG-12345                │   │
│  └─────────────────────────────┘   │
│  ┌─────────────────────────────┐   │
│  │ 🔐 Emergency Password       │   │
│  │ ••••••••••                  │   │
│  └─────────────────────────────┘   │
│  [  🚨 Emergency Login  ]           │
│                                     │
│  Don't have an account?             │
│  Create Doctor Account              │
│                                     │
│  ← Back to Patient Login            │
└─────────────────────────────────────┘
```

---

## 🎨 Color Coding

### **Regular Mode:**
- Background: 🔵 Light Blue
- Icon: 🔐 Lock
- Text: "Regular Login"
- Button: "Login as Doctor"

### **Emergency Mode:**
- Background: 🔴 Light Red
- Icon: 🚨 Emergency
- Text: "Emergency Access"
- Button: "🚨 Emergency Login"
- Warning Box: Red with info icon

---

## 📋 Emergency Credentials List

### **For Testing:**

| Doctor Name | Doctor ID | Password | Specialty |
|-------------|-----------|----------|-----------|
| Dr. Emergency Response | DR-EMG-12345 | Emergency@123 | Emergency Medicine |
| Dr. Urgent Care | DR-EMG-67890 | Emergency@456 | Obstetrics & Gynecology |

---

## ⚠️ Security Notes

### **For Doctors:**
- Keep emergency credentials secure
- Don't share with unauthorized persons
- Report lost credentials immediately
- Use regular login when possible

### **For Admins:**
- Grant emergency access only when needed
- Rotate credentials regularly
- Monitor emergency login usage
- Revoke access when not needed

---

## 🆘 Emergency Scenario Example

### **Situation:**
```
Night shift emergency - Patient needs immediate attention
Regular doctor not available
New doctor needs quick access to patient records
```

### **Solution:**
```
1. 🚨 Admin grants emergency access:
   - Doctor receives: DR-EMG-98765
   - Password: Emergency@789

2. 📱 Doctor opens app:
   - Taps "Sign in as Doctor"
   - Toggles to "Emergency Access" (red)
   - Enters Doctor ID: DR-EMG-98765
   - Enters Password: Emergency@789
   - Taps "🚨 Emergency Login"

3. ✅ Immediate Access:
   - Dashboard loads
   - Can view patient records
   - Can check scan reports
   - Can review diet plans
   - Can manage patients

4. 🔄 After Emergency:
   - Admin can revoke emergency access
   - Doctor can create regular account
   - Or continue with email/password
```

---

## 💡 Tips

### **For Quick Access:**
1. Save emergency credentials securely
2. Know the toggle switch location
3. Practice login once when calm
4. Keep contact with admin for new credentials

### **For Better Security:**
1. Use regular login for daily work
2. Use emergency only when needed
3. Log out after emergency use
4. Report any suspicious activity

---

## 🔧 Admin Functions

### **Grant Emergency Access:**
```sql
-- In Supabase SQL Editor
SELECT * FROM grant_emergency_access(
    'newdoctor@email.com',
    'Admin Name'
);
```

### **Revoke Emergency Access:**
```sql
SELECT revoke_emergency_access('doctor@email.com');
```

### **Check Emergency Doctors:**
```sql
SELECT * FROM emergency_access_audit;
```

---

## 📞 Support

### **Issues with Emergency Login?**

**Problem:** Can't toggle to emergency mode
- **Solution:** Make sure you're on doctor login screen

**Problem:** Invalid Doctor ID
- **Solution:** Check caps, dashes (DR-EMG-12345)
- Contact admin for verification

**Problem:** Wrong password
- **Solution:** Emergency password ≠ regular password
- Request password reset from admin

**Problem:** Access denied
- **Solution:** Verify credentials with admin
- Check if emergency access was granted

---

## ✅ Quick Checklist

Before Using Emergency Access:
- [ ] Have valid Doctor ID (format: DR-EMG-XXXXX)
- [ ] Have emergency password
- [ ] Know how to toggle switch
- [ ] Tested once when not in emergency
- [ ] Know who to contact for issues

During Emergency:
- [ ] Open Paripakvata app
- [ ] Go to Doctor Login
- [ ] Toggle to Emergency Access (red)
- [ ] Enter Doctor ID
- [ ] Enter emergency password
- [ ] Tap Emergency Login
- [ ] Access granted!

After Emergency:
- [ ] Complete urgent tasks
- [ ] Save any important notes
- [ ] Log out properly
- [ ] Report usage to admin (if required)

---

## 🎊 That's It!

Emergency access is now available whenever you need it!

**Remember:**
- 🔐 Regular login for daily use
- 🚨 Emergency login for urgent situations
- 🔄 Both work independently
- 📞 Contact admin for new credentials

---

**Quick Access:** Toggle switch → Red mode → Enter credentials → Login! ⚡

**Status:** ✅ Ready to Use
**Updated:** October 19, 2025
