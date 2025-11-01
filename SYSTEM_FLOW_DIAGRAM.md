# 📊 DOCTOR-PATIENT SYSTEM FLOW DIAGRAM

## 🎯 System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     PARIPAKVATA APP                         │
└─────────────────────────────────────────────────────────────┘
                              │
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                  USER REGISTRATION                          │
│  • Email + Password                                         │
│  • Email Verification                                       │
│  • Auto-generate Patient ID (PT + 8 chars)                 │
│  • Send Welcome Email with Patient ID                       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ↓
┌─────────────────────────────────────────────────────────────┐
│               ROLE SELECTION SCREEN                         │
│                                                             │
│   ┌─────────────────┐        ┌─────────────────┐          │
│   │  Sign in as     │        │  Sign in as     │          │
│   │    PATIENT      │        │    DOCTOR       │          │
│   │   (Pink/Purple) │        │  (Green/Dark)   │          │
│   └─────────────────┘        └─────────────────┘          │
│          │                            │                     │
└──────────┼────────────────────────────┼─────────────────────┘
           │                            │
           ↓                            ↓
┌──────────────────────┐   ┌───────────────────────────────┐
│  PATIENT DASHBOARD   │   │    DOCTOR LOGIN SCREEN        │
│                      │   │  • Enter Doctor ID (DR001)    │
│  • Bottom Nav Bar    │   │  • Enter Password             │
│  • Home              │   │  • Validate against DB        │
│  • Reports           │   │  • Check if active            │
│  • Chat              │   │  • Save session               │
│  • Appointments      │   │                               │
│  • Diet Planner      │   └───────────────────────────────┘
│  • Yoga              │                 │
│  • Music             │                 ↓
│  • Mental Health     │   ┌───────────────────────────────┐
│  • Books             │   │   DOCTOR DASHBOARD            │
└──────────────────────┘   │                               │
                           │  • NO Bottom Nav Bar          │
                           │  • Add Patient Button         │
                           │  • Patient List Cards         │
                           │  • Language Selector          │
                           │  • Logout Button              │
                           │                               │
                           └───────────────────────────────┘
                                         │
                                         ↓
                           ┌───────────────────────────────┐
                           │  ADD PATIENT DIALOG           │
                           │  • Enter Patient Unique ID    │
                           │  • Search in database         │
                           │  • Validate existence         │
                           │  • Check for duplicates       │
                           │  • Add to doctor_patients     │
                           └───────────────────────────────┘
                                         │
                                         ↓
                           ┌───────────────────────────────┐
                           │  PATIENT DETAIL SCREEN        │
                           │                               │
                           │  [Patient Info Card]          │
                           │   • Name, ID, Week, Phone     │
                           │                               │
                           │  [Tab 1: Reports]             │
                           │   • List of scan reports      │
                           │   • Report type, date         │
                           │   • Analysis preview          │
                           │   • Click to view details     │
                           │                               │
                           │  [Tab 2: Diet Plan]           │
                           │   • Current AI diet plan      │
                           │   • Breakfast                 │
                           │   • Mid-Morning Snack         │
                           │   • Lunch                     │
                           │   • Evening Snack             │
                           │   • Dinner                    │
                           │                               │
                           │  ⚠️ READ-ONLY ACCESS          │
                           └───────────────────────────────┘
```

---

## 🗄️ Database Schema

```
┌─────────────────────┐
│      doctors        │
├─────────────────────┤
│ id (UUID) PK        │
│ doctor_id (VARCHAR) │◄───┐
│ password_hash       │    │
│ full_name           │    │
│ specialization      │    │
│ phone               │    │
│ email               │    │
│ is_active           │    │
│ created_at          │    │
└─────────────────────┘    │
                           │
        ┌──────────────────┴────────────────┐
        │                                   │
┌───────▼──────────────┐       ┌───────────▼────────────┐
│  doctor_patients     │       │    user_profiles       │
├──────────────────────┤       ├────────────────────────┤
│ id (UUID) PK         │       │ user_id (UUID) PK      │
│ doctor_id (UUID) FK  │───────│ patient_unique_id ◄────┼─ Auto-generated
│ patient_id (UUID) FK │───────│ full_name              │  (PT + 8 chars)
│ added_at             │       │ phone                  │
│ notes                │       │ email                  │
└──────────────────────┘       │ pregnancy_week         │
                               │ due_date               │
                               └────────────────────────┘
                                       │
                       ┌───────────────┴───────────────┐
                       │                               │
              ┌────────▼──────────┐       ┌───────────▼──────────┐
              │  scan_reports     │       │  womens_diet_plans   │
              ├───────────────────┤       ├──────────────────────┤
              │ user_id FK        │       │ user_id FK           │
              │ report_type       │       │ breakfast            │
              │ analysis          │       │ mid_morning_snack    │
              │ created_at        │       │ lunch                │
              └───────────────────┘       │ evening_snack        │
                                          │ dinner               │
                                          │ created_at           │
                                          └──────────────────────┘
```

---

## 📧 Email Flow

```
┌──────────────────────────────────────────────────┐
│         USER REGISTERS (Patient)                 │
│  1. Enter email & password                       │
│  2. Click verification link in email             │
└──────────────────────────────────────────────────┘
                       │
                       ↓
┌──────────────────────────────────────────────────┐
│    DATABASE TRIGGER FIRES                        │
│  • Generates unique Patient ID                   │
│  • Format: PT + 8 random alphanumeric            │
│  • Example: PT12ABC789                           │
│  • Saves to user_profiles.patient_unique_id      │
└──────────────────────────────────────────────────┘
                       │
                       ↓
┌──────────────────────────────────────────────────┐
│       WELCOME EMAIL SENT                         │
│                                                  │
│  From: 10.vedaantambolkaryhs@gmail.com          │
│  To: patient@email.com                          │
│                                                  │
│  Subject: Welcome to Paripakvata                │
│                                                  │
│  Content:                                        │
│  • Beautiful HTML template                       │
│  • Patient's unique ID in prominent box          │
│  • Feature list                                  │
│  • Important: Share ID with doctor only          │
│  • Branding with logo                            │
└──────────────────────────────────────────────────┘
                       │
                       ↓
┌──────────────────────────────────────────────────┐
│    PATIENT SAVES ID                              │
│  • Patient notes down: PT12ABC789                │
│  • Keeps it safe for doctor visits               │
└──────────────────────────────────────────────────┘
```

---

## 👨‍⚕️ Doctor Workflow

```
START
  │
  ↓
┌─────────────────────┐
│  Doctor Opens App   │
└─────────────────────┘
  │
  ↓
┌─────────────────────┐
│  Role Selection     │
│  Clicks "Doctor"    │
└─────────────────────┘
  │
  ↓
┌─────────────────────┐
│  Login Screen       │
│  ID: DR001          │
│  PW: Doctor@123     │
└─────────────────────┘
  │
  ↓
┌─────────────────────┐
│  Validates in DB    │
│  Checks is_active   │
└─────────────────────┘
  │
  ├─ Invalid ──────────► Error: Invalid credentials
  │
  ├─ Valid ────────────┐
  │                    │
  ↓                    ↓
┌─────────────────────┐  ┌─────────────────────┐
│  Save Session       │  │  Show Dashboard     │
│  role=doctor        │  │  No bottom nav      │
│  doctor_id=xxx      │  │  Patient list       │
└─────────────────────┘  └─────────────────────┘
                           │
                           ↓
              ┌────────────────────────┐
              │  Click Add Patient     │
              └────────────────────────┘
                           │
                           ↓
              ┌────────────────────────┐
              │  Enter Patient ID      │
              │  (from patient's email)│
              └────────────────────────┘
                           │
                           ↓
              ┌────────────────────────┐
              │  Search Database       │
              │  user_profiles table   │
              └────────────────────────┘
                           │
              ├─ Not Found ────► Error: Patient not found
              │
              ├─ Already Added ► Warning: Already in list
              │
              ├─ Found ────────┐
              │                │
              ↓                ↓
┌────────────────────┐  ┌────────────────────┐
│  Add to DB         │  │  Show Success      │
│  doctor_patients   │  │  Reload list       │
└────────────────────┘  └────────────────────┘
                           │
                           ↓
              ┌────────────────────────┐
              │  Patient in List       │
              │  Click to view         │
              └────────────────────────┘
                           │
                           ↓
              ┌────────────────────────┐
              │  Patient Detail Screen │
              │  • Reports Tab         │
              │  • Diet Plan Tab       │
              │  READ-ONLY             │
              └────────────────────────┘
END
```

---

## 🔐 Security Flow

```
┌─────────────────────────────────────────┐
│         ROW LEVEL SECURITY (RLS)        │
└─────────────────────────────────────────┘
                    │
        ┌───────────┴────────────┐
        │                        │
        ↓                        ↓
┌──────────────┐      ┌─────────────────┐
│   Doctors    │      │ Doctor-Patients │
│    Table     │      │     Table       │
└──────────────┘      └─────────────────┘
        │                        │
        │ SELECT allowed         │ SELECT allowed
        │ for all (login)        │ only own patients
        │                        │
        ↓                        ↓
┌──────────────────────────────────────┐
│  Doctor can only see:                │
│  • Own profile                       │
│  • Patients they added               │
│  • Reports of their patients         │
│  • Diet plans of their patients      │
│                                      │
│  Doctor CANNOT:                      │
│  • See other doctors' patients       │
│  • Modify patient data               │
│  • Delete reports                    │
│  • Edit diet plans                   │
└──────────────────────────────────────┘
```

---

## 📱 UI Component Structure

```
RoleSelectionScreen
├── Gradient Background
├── White Card Container
│   ├── Logo + Title
│   ├── Subtitle
│   ├── Patient Button (Pink/Purple)
│   ├── OR Divider
│   ├── Doctor Button (Green/Dark)
│   └── Footer Text

DoctorLoginScreen
├── Gradient Background
├── White Card Container
│   ├── Logo + Paripakvata
│   ├── Doctor Icon (Green)
│   ├── Title + Subtitle
│   ├── Doctor ID Field
│   ├── Password Field (with visibility toggle)
│   ├── Login Button
│   └── Back Button

DoctorDashboardScreen
├── Custom AppBar (No back button)
│   ├── Logo + Paripakvata
│   ├── Language Selector (EN)
│   └── Logout Button
├── Header Section (Green Gradient)
│   ├── Title: "Doctor Dashboard"
│   ├── Subtitle: "Manage your patients"
│   └── Add Patient Button (White)
└── Patient List Section
    ├── Card Container
    │   ├── Title: "My Patients (X)"
    │   ├── Divider
    │   └── Patient Cards
    │       ├── Avatar
    │       ├── Name
    │       ├── Patient ID
    │       ├── Pregnancy Week
    │       └── Arrow
    └── Empty State (if no patients)

PatientDetailScreen
├── AppBar with Tabs
│   ├── Reports Tab
│   └── Diet Plan Tab
├── Patient Info Card (Green Gradient)
│   ├── Avatar
│   ├── Name + ID
│   └── Stats (Week, Phone)
└── Tab Content
    ├── Reports List
    │   ├── Report Cards
    │   │   ├── Icon
    │   │   ├── Type + Date
    │   │   ├── Analysis Preview
    │   │   └── View Button
    │   └── Empty State
    └── Diet Plan View
        ├── Header Card (Pink Gradient)
        ├── Meal Cards
        │   ├── Breakfast 🌅
        │   ├── Mid-Morning ☕
        │   ├── Lunch 🍽️
        │   ├── Evening Snack 🍵
        │   └── Dinner 🌙
        └── Empty State
```

---

## 🎨 Color Scheme

```
Patient Theme:
┌─────────────────────────────────────┐
│ Primary: #EC407A (Pink)             │
│ Secondary: #AB47BC (Purple)         │
│ Gradient: Pink → Purple             │
│ Used in: Patient buttons, cards     │
└─────────────────────────────────────┘

Doctor Theme:
┌─────────────────────────────────────┐
│ Primary: #2C5F2D (Dark Green)       │
│ Secondary: #40916C (Medium Green)   │
│ Accent: #81C784 (Light Green)       │
│ Gradient: Dark Green → Medium Green │
│ Used in: Doctor UI, headers         │
└─────────────────────────────────────┘

Shared:
┌─────────────────────────────────────┐
│ Background: #F5F5F5 (Light Gray)    │
│ Card: #FFFFFF (White)                │
│ Text: #2D3748 (Dark Gray)           │
│ Secondary Text: #718096 (Gray)      │
│ Success: #4CAF50 (Green)            │
│ Error: #F44336 (Red)                │
│ Warning: #FFC107 (Amber)            │
└─────────────────────────────────────┘
```

---

## 📊 Data Access Matrix

```
┌──────────────────┬─────────┬────────┬──────────┬───────────┐
│    Feature       │ Patient │ Doctor │  Admin   │   Guest   │
├──────────────────┼─────────┼────────┼──────────┼───────────┤
│ View Own Reports │    ✅   │   ❌   │    ✅    │    ❌     │
│ View Own Diet    │    ✅   │   ❌   │    ✅    │    ❌     │
│ Upload Reports   │    ✅   │   ❌   │    ✅    │    ❌     │
│ Generate Diet    │    ✅   │   ❌   │    ✅    │    ❌     │
│ Book Appointment │    ✅   │   ❌   │    ✅    │    ❌     │
│ Chat with Doctor │    ✅   │   ✅   │    ✅    │    ❌     │
│ Yoga/Music       │    ✅   │   ❌   │    ✅    │    ❌     │
│                  │         │        │          │           │
│ Add Patients     │    ❌   │   ✅   │    ✅    │    ❌     │
│ View Patient     │    ❌   │   ✅   │    ✅    │    ❌     │
│   Reports        │         │        │          │           │
│ View Patient     │    ❌   │   ✅   │    ✅    │    ❌     │
│   Diet Plans     │         │        │          │           │
│ Modify Patient   │    ❌   │   ❌   │    ✅    │    ❌     │
│   Data           │         │        │          │           │
│                  │         │        │          │           │
│ Login            │    ✅   │   ✅   │    ✅    │    ❌     │
│ Register         │    ✅   │   ❌   │    ❌    │    ✅     │
│ Logout           │    ✅   │   ✅   │    ✅    │    ❌     │
└──────────────────┴─────────┴────────┴──────────┴───────────┘
```

---

## 🔄 State Management

```
Patient Session:
┌─────────────────────────────────────┐
│ Stored in: Supabase Auth            │
│ user_id: UUID                        │
│ email: string                        │
│ role: patient (implicit)             │
│ session: JWT token                   │
└─────────────────────────────────────┘

Doctor Session:
┌─────────────────────────────────────┐
│ Stored in: SharedPreferences        │
│ doctor_id: UUID                      │
│ doctor_name: string                  │
│ user_role: "doctor"                  │
│ Note: No Supabase Auth session       │
└─────────────────────────────────────┘
```

---

**This visual guide complements the implementation documentation.**
**Refer to DOCTOR_PATIENT_SYSTEM_GUIDE.md for code examples.**
