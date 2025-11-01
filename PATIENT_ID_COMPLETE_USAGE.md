# 🔑 Patient ID System - Complete Usage Guide

## 📊 What is the Patient ID?

The Patient ID (format: `PTABC12345`) is a **unique identifier** for each patient in your Paripakvata app. It's automatically generated when a patient signs up.

---

## 🎯 Where is Patient ID Used? (Complete List)

### 1. **Doctor-Patient Connection** 🩺 (PRIMARY USE)

**Purpose:** Allows doctors to add patients to their dashboard

**How it works:**
```
Patient → Gets PT ID (e.g., PT12345ABC)
         ↓
Patient → Shares ID with doctor (verbally/message/email)
         ↓
Doctor → Opens doctor dashboard
       → Clicks "Add Patient" button
       → Enters: PT12345ABC
       → Patient added to doctor's patient list!
```

**Code Location:**
- `lib/screens/doctor_dashboard_screen.dart` (line 155-230)
- Doctor can search by patient ID
- Links patient to doctor's account
- Allows doctor to view patient's records

**User Flow:**
1. Patient signs up → Gets `PTABC12345`
2. Patient visits real doctor
3. Patient tells doctor: "My Patient ID is PTABC12345"
4. Doctor opens app → Add Patient → Enters PTABC12345
5. Now doctor can see this patient's:
   - Medical reports
   - Scan reports
   - Diet plans
   - Health profile

---

### 2. **Patient Dashboard Display** 📱

**Purpose:** Shows patient their unique ID for reference

**Location:** Patient Home Dashboard (top card)

**Code Location:**
- `lib/main.dart` (lines 1073-1154)

**Features:**
- Displayed in a prominent blue card
- Shows: "📋 Your Patient ID"
- Large, easy-to-read format
- Copy button to clipboard
- Message: "Share this ID with your doctor"

**User Experience:**
```
┌─────────────────────────────────────┐
│ 🏥 Your Patient ID                  │
│                                     │
│    PTABC12345                      │
│                                     │
│ Share this ID with your doctor  📋 │
└─────────────────────────────────────┘
```

---

### 3. **Welcome Email** 📧

**Purpose:** Sends patient their ID via email after signup

**Code Location:**
- `lib/services/email_service.dart` (lines 10-240)
- `lib/main.dart` (lines 631-638)

**Email Contents:**
- Beautiful HTML email
- Patient's name
- Large Patient ID in highlighted box
- Instructions on how to use it
- Important security notice

**Email Template Features:**
- Subject: "🎉 Welcome to Paripakvata"
- Highlighted Patient ID box
- Warning: "Share only with trusted doctors"
- List of app features

---

### 4. **Patient Detail Screen** 👤

**Purpose:** Shows patient ID when doctor views patient's profile

**Code Location:**
- `lib/screens/patient_detail_screen.dart` (line 215)

**What Doctor Sees:**
```
Patient: Jane Doe
Age: 28 | Pregnancy: 6 months
ID: PTABC12345 ← Shows here
───────────────────────────
Scan Reports: 3
Diet Plans: Active
```

---

### 5. **Signup Success Message** ✅

**Purpose:** Immediately shows patient their ID after account creation

**Code Location:**
- `lib/main.dart` (line 645)

**Message:**
```
✅ Account created! 
Your Patient ID: PTABC12345
Check your email for details.
```

---

### 6. **Database Relationships** 🗄️

**Tables Using Patient ID:**

1. **`user_profiles` table**
   - Stores the `patient_unique_id` column
   - Auto-generated on INSERT via trigger
   - Unique constraint ensures no duplicates

2. **`doctor_patients` table**
   - Links doctor to patient
   - Uses `patient_id` (user_id from auth)
   - Searched by `patient_unique_id` to find match

**Database Flow:**
```sql
-- Doctor searches for patient
SELECT user_id FROM user_profiles 
WHERE patient_unique_id = 'PTABC12345';

-- Doctor adds patient
INSERT INTO doctor_patients (doctor_id, patient_id)
VALUES (123, 'user-uuid-from-above');

-- Now doctor can access patient data
SELECT * FROM scan_reports 
WHERE user_id IN (
  SELECT patient_id FROM doctor_patients 
  WHERE doctor_id = 123
);
```

---

## 🔄 Complete Patient ID Lifecycle

### Stage 1: Generation (Automatic)
```
Patient Signup
     ↓
user_profiles INSERT
     ↓
Database Trigger: set_patient_unique_id()
     ↓
Generated: PT + 8 random chars
     ↓
Example: PTABC12345
```

### Stage 2: Distribution (Automatic)
```
Patient ID Generated
     ↓
App fetches ID from database
     ↓
Displays in signup success message
     ↓
Sends email with ID
     ↓
Shows in patient dashboard
```

### Stage 3: Usage (Manual by Patient)
```
Patient notes down ID
     ↓
Patient visits doctor (real clinic)
     ↓
Patient shares ID with doctor
     ↓
Doctor enters ID in app
     ↓
Doctor gets access to patient records
```

---

## 🎯 Real-World Example

### Scenario: Prenatal Care

**Patient Side:**
1. **Day 1:** Priya signs up in Paripakvata app
   - Gets Patient ID: `PT12AB5678`
   - Receives email with ID
   - Sees ID on dashboard

2. **Day 5:** Priya uploads ultrasound scan
   - Scan stored with her user_id
   - Linked to her profile

3. **Day 10:** Priya visits real doctor (Dr. Sharma)
   - Priya tells Dr. Sharma: "My Patient ID is PT12AB5678"

**Doctor Side:**
1. **Day 10:** Dr. Sharma opens Paripakvata app
   - Goes to Doctor Dashboard
   - Clicks "Add Patient"
   - Enters: `PT12AB5678`
   - System finds Priya's profile

2. **Now Dr. Sharma can:**
   - View Priya's ultrasound scan
   - See her pregnancy progress
   - Check her diet plan
   - Review health history
   - Provide personalized advice

---

## 🔐 Security Features

### 1. **Unique & Random**
- Format: `PT` + 8 random alphanumeric chars
- Example: `PTABC12345`, `PT8X2K9Q1V`
- 36^8 = 2,821,109,907,456 possible combinations
- Virtually impossible to guess

### 2. **Not Exposed Publicly**
- Only patient knows their own ID
- Only shown in authenticated sessions
- Not displayed in URLs
- Not in API responses to unauthorized users

### 3. **Access Control**
- Doctor must enter exact ID to add patient
- RLS policies prevent unauthorized access
- Patient can see their own data
- Doctor can only see added patients' data

### 4. **Revocable Access**
- Doctor can remove patient from list
- Patient data remains private
- No permanent link unless patient shares ID

---

## 📊 Database Schema

### user_profiles Table
```sql
CREATE TABLE user_profiles (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  email TEXT,
  name TEXT,
  patient_unique_id VARCHAR(20) UNIQUE,  ← THE PATIENT ID
  created_at TIMESTAMP,
  ...
);
```

### doctor_patients Table
```sql
CREATE TABLE doctor_patients (
  id BIGSERIAL PRIMARY KEY,
  doctor_id BIGINT REFERENCES doctors(id),
  patient_id UUID,  ← Links to user_profiles.user_id
  created_at TIMESTAMP
);
```

### Trigger Function
```sql
CREATE FUNCTION set_patient_unique_id()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.patient_unique_id IS NULL THEN
    NEW.patient_unique_id := generate_patient_unique_id();
    -- Loop until unique ID found
    WHILE EXISTS (
      SELECT 1 FROM user_profiles 
      WHERE patient_unique_id = NEW.patient_unique_id
    ) LOOP
      NEW.patient_unique_id := generate_patient_unique_id();
    END LOOP;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

---

## 🧪 Testing Patient ID System

### Test 1: Signup & ID Generation
```
1. Create new patient account
2. Check success message → Should show PT ID
3. Check email → Should receive email with PT ID
4. Login as patient → Should see PT ID on dashboard
5. Check database:
   SELECT patient_unique_id FROM user_profiles 
   WHERE email = 'test@example.com';
   → Should return PTXXXXXXXX
```

### Test 2: Doctor Adding Patient
```
1. Login as doctor
2. Click "Add Patient"
3. Enter valid PT ID (from test patient above)
4. Should show success message
5. Patient should appear in doctor's patient list
6. Doctor can now view patient's reports
```

### Test 3: Copy to Clipboard
```
1. Login as patient
2. Go to dashboard
3. Click copy icon on Patient ID card
4. Should show: "Patient ID PTXXXXXX copied!"
5. Paste somewhere → Should paste the PT ID
```

---

## 🎨 UI/UX Design Decisions

### Why This System?

1. **Easy to Share**
   - Simple format: PT + 8 chars
   - Easy to say over phone
   - Easy to type in app
   - No confusion with email addresses

2. **Professional**
   - Looks like medical record number
   - Similar to hospital patient IDs
   - Builds trust and credibility

3. **Memorable**
   - Shorter than UUID
   - Pronounceable
   - Can be written on paper

4. **User-Friendly**
   - Displayed prominently
   - Copy button for convenience
   - Emailed for reference
   - Shown in multiple places

---

## 🔧 Maintenance & Support

### Adding New Patient ID Features

**Example: QR Code Generation**
```dart
// Could add QR code of patient ID
import 'package:qr_flutter/qr_flutter.dart';

QrImageView(
  data: _patientId!,
  version: QrVersions.auto,
  size: 200.0,
);
```

**Example: Patient ID History**
```sql
-- Track when doctor adds patient
CREATE TABLE patient_access_log (
  id BIGSERIAL PRIMARY KEY,
  doctor_id BIGINT,
  patient_id UUID,
  patient_unique_id VARCHAR(20),
  accessed_at TIMESTAMP DEFAULT NOW()
);
```

---

## 📝 Summary

### **Primary Purpose:**
🎯 **Enable doctor-patient connection in the app**

### **How It Works:**
1. Patient gets unique ID on signup
2. Patient shares ID with real-world doctor
3. Doctor enters ID in app
4. Doctor gains access to patient's health records

### **Benefits:**
- ✅ Privacy-preserving (not email-based)
- ✅ Easy to communicate
- ✅ Secure and unique
- ✅ Professional appearance
- ✅ Simple for users

### **Key Locations in Code:**
1. Generation: `doctors_database_complete.sql` (trigger)
2. Email: `lib/services/email_service.dart`
3. Dashboard: `lib/main.dart` (patient home)
4. Doctor Search: `lib/screens/doctor_dashboard_screen.dart`
5. Profile Display: `lib/screens/patient_detail_screen.dart`

---

**The Patient ID is the bridge between the digital app and real-world healthcare!** 🏥💻
