<div align="center">
  <img src="assets/icon/app_icon.png" alt="Paripakvata Logo" width="110" />
  <h1>Paripakvata</h1>
  <p><strong>AI-Powered Women's Health, Wellness & Doctor Collaboration Companion</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%3E%3D3.3.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase" />
    <img src="https://img.shields.io/badge/Groq-Llama_3.1_8B-F55036?style=for-the-badge" alt="Groq AI" />
    <img src="https://img.shields.io/badge/ML_Kit-On--Device_OCR-4285F4?style=for-the-badge&logo=google&logoColor=white" alt="Google ML Kit" />
    <img src="https://img.shields.io/badge/Languages-11_Supported-006978?style=for-the-badge" alt="11 Languages" />
  </p>

  <p>
    <a href="#-overview">Overview</a> •
    <a href="#-architecture">Architecture</a> •
    <a href="#-core-features">Features</a> •
    <a href="#-database--storage">Database</a> •
    <a href="#-tech-stack">Tech Stack</a> •
    <a href="#-getting-started">Setup Guide</a>
  </p>
</div>

---

## 🌸 Overview

**Paripakvata** is a cross-platform Flutter healthcare application built around a **dual-role ecosystem (Patient & Doctor)** for holistic women's health management. It unites clinical record intelligence, personalized nutrition, mental wellbeing, and real-time doctor-patient care in a single accessible interface.

### What Makes Paripakvata Stand Out

| Capability | How It Works |
| --- | --- |
| **On-Device OCR + AI Analysis** | Extracts text from medical report photos locally via **Google ML Kit**, then generates clear summaries & titles with **Groq (`llama-3.1-8b-instant`)**. |
| **Doctor-Patient Linking (`PT...`)** | Every patient receives a unique `PT` identifier at sign-up so doctors can link them directly, inspect reports, edit diet plans, and message in real time. |
| **15-Day Adaptive Diet & Recipes** | Builds personalized 15-day meal plans from BMI, cycle status, hormonal conditions, and allergies—complete with AI-generated Indian recipes & doctor overrides. |
| **11-Language Runtime Translation** | Translates UI strings dynamically via **Sarvam AI** with persistent `SharedPreferences` caching across English and 10 Indian languages. |
| **Holistic Mental & Physical Care** | Combines private journaling, guided breathing & meditation, a wellness book library, gentle yoga guides, and therapeutic audio playback. |

---

## 🏗 Architecture

```mermaid
flowchart LR
    subgraph Client["Flutter App (Patient & Doctor Roles)"]
        UI["Screens & Widgets\n(MainNavigation / DoctorDashboard)"]
        OCR["Google ML Kit\nOn-Device OCR"]
        L10N["LanguageProvider\n+ TranslatedText Cache"]
    end

    subgraph AI["AI & Translation APIs"]
        Groq["Groq Cloud API\n(llama-3.1-8b-instant)"]
        Sarvam["Sarvam AI\nTranslation API"]
    end

    subgraph Backend["Supabase Platform"]
        Auth["Supabase Auth"]
        DB[("PostgreSQL + RLS\n(Profiles, Reports, Diets,\nAppointments, Messages)")]
        RT["Supabase Realtime\n(Doctor-Patient Chat)"]
        Storage["Supabase Storage\n(medical_reports, avatars)"]
    end

    UI --> Auth
    UI --> DB
    UI --> RT
    UI --> Storage
    UI --> OCR --> Groq
    UI --> Groq
    L10N --> Sarvam
```

### Dual-Role Navigation Flow

```mermaid
flowchart TD
    Launch["App Launch (AuthWrapper)"] -->|No Active Session| Role["RoleSelectionScreen"]
    Launch -->|Authenticated Patient| PatientNav["MainNavigation (5 Tabs)"]
    Launch -->|Saved Doctor Session| DocDash["DoctorDashboardScreen"]

    Role -->|Patient| PAuth["LoginScreen / Sign Up\n(Generates PT... ID + Welcome Email)"] --> PatientNav
    Role -->|Doctor| DAuth["DoctorLoginScreen / DoctorSignupScreen"] --> DocDash

    PatientNav --> Tab1["Home: MainDashboard\n(Daily Thought, Stats, 8 Feature Cards)"]
    PatientNav --> Tab2["Reports: ScanReportScreen"]
    PatientNav --> Tab3["Diet Plan: DietPlannerScreen"]
    PatientNav --> Tab4["AI Assistant: ChatScreen"]
    PatientNav --> Tab5["Wellbeing: MentalHealthDashboardScreen"]

    DocDash -->|Link Patient via PT ID| PatDetail["PatientDetailScreen"]
    PatDetail --> DocReports["Review Scan Reports"]
    PatDetail --> DocDiet["DoctorDietEditScreen"]
    PatDetail --> DocChat["DoctorPatientChatScreen"]
```

---

## ✨ Core Features

### 👩 Patient Portal

<details open>
<summary><strong>1. Smart Dashboard & Navigation</strong> — <code>MainDashboard</code>, <code>MainNavigation</code>, <code>CustomAppBar</code></summary>

- **Daily Wellness Pulse**: Curated daily motivational thoughts (`DailyThoughts`) and hydration/health tips.
- **Live Health Metrics**: Real-time counts of scheduled appointments and uploaded medical reports, plus unread doctor message badges.
- **5-Tab Bottom Navigation**: Instant switching between **Home**, **Reports**, **Diet Plan**, **AI Assistant**, and **Wellbeing**.
- **Top App Bar**: Quick access to profile management, runtime language switcher (11 languages), and logout.

</details>

<details open>
<summary><strong>2. Medical Report Scanner & AI Summarizer</strong> — <code>ScanReportScreen</code>, <code>OcrService</code>, <code>GroqService</code></summary>

- Capture reports via camera or gallery (`image_picker`).
- Perform fast, offline text extraction on-device using `google_mlkit_text_recognition`.
- Send extracted text to Groq (`llama-3.1-8b-instant`) to auto-generate a descriptive report title and plain-language summary.
- Upload report images securely to the private `medical_reports` Supabase Storage bucket (accessed via signed URLs) and store metadata in `scan_reports`.

</details>

<details open>
<summary><strong>3. AI Gynaecologist Assistant</strong> — <code>ChatScreen</code></summary>

- Conversational women's health assistant powered by Groq (`llama-3.1-8b-instant`) with session chat history context and rate-limited request handling.
- Provides general educational guidance with built-in medical disclaimer reminders.

</details>

<details open>
<summary><strong>4. Personalized 15-Day Diet Planner & Recipes</strong> — <code>DietPlannerScreen</code>, <code>RecipeScreen</code>, <code>DietPlannerService</code></summary>

- Captures a comprehensive health profile (`womens_health_profiles`): age, height, weight, auto-calculated BMI, menstrual cycle status, pregnancy/breastfeeding status, hormonal disorders, diet type, cuisine preference, and food allergies.
- Generates tailored 15-day meal plans with daily calorie and macronutrient targets (`womens_diet_plans`).
- **On-Demand AI Recipes**: Tap any meal item to generate step-by-step Indian/customized recipes, prep/cook times, ingredients, nutrition breakdown, and video links via `RecipeScreen`.
- Automatically tracks the current day (`1–15`) from plan creation and supports direct doctor edits.

</details>

<details open>
<summary><strong>5. Gentle Yoga, Mental Health, Reading & Music Therapy</strong></summary>

- **Yoga (`YogaListScreen`, `YogaDetailScreen`)**: Safe, gentle poses with bundled local photography (`assets/yoga/`), duration targets, step-by-step instructions, benefits, and safety notes.
- **Mental Health (`MentalHealthDashboardScreen`)**: Central hub with guided breathing/meditation timers (`MentalWellnessExercisesScreen` — e.g., Deep Breathing, Box Breathing), wellness book library (`BookReadingScreen` backed by `book_contents`), and emergency helpline access.
- **Private Journaling (`JournalScreen`)**: Create, review, and delete personal journal entries persisted in `journal_entries`.
- **Music & Sound Therapy (`MusicTherapyScreen`, `MusicService`)**: Stream calming tracks and play bundled ambient audio (`assets/audio/`: rain, ocean waves, forest birds, binaural beats, campfire, waterfall, white noise, zen garden, etc.) via `audioplayers`.

</details>

<details open>
<summary><strong>6. Appointments, Profile & Real-Time Doctor Chat</strong></summary>

- **Appointments (`AppointmentScreen`, `AppointmentService`)**: Schedule and track visits (`appointments`) with timezone-aware local reminder notifications (`flutter_local_notifications` + `timezone`).
- **Real-Time Messaging (`DoctorPatientChatScreen`, `MessagingService`)**: Instant two-way chat with assigned doctors via Supabase Realtime (`messages` table) and local push notifications.
- **Profile (`ProfileScreen`)**: Copy and share your unique `PT...` Patient ID, update allergies/conditions/demographics, and upload avatars to the public `avatars` bucket.

</details>

---

### 🩺 Doctor Portal

- **Dedicated Doctor Onboarding** (`DoctorLoginScreen`, `DoctorSignupScreen`): Registers doctors with name, email, specialty, medical license number, hospital, and phone in the `doctors` table.
- **Patient Linking via Unique ID** (`DoctorDashboardScreen`): Add patients by entering their `PT...` ID (`doctor_patients`), view patient summaries, and monitor per-patient unread message badges.
- **Clinical Review & Plan Customization** (`PatientDetailScreen`, `DoctorDietEditScreen`):
  - Inspect patient medical scan reports and AI summaries.
  - Review and edit a patient's active 15-day diet plan (`womens_diet_plans`).
  - Communicate directly with patients in real time.

---

## 🎨 Design System

Paripakvata uses a calming wellness palette defined in [`lib/utils/app_colors.dart`](file:///c:/Users/hp/OneDrive/Desktop/paripakvata/lib/utils/app_colors.dart):

| Role | Color | Hex | Usage |
| --- | --- | --- | --- |
| **Primary** | Deep Teal | `#006978` | App bars, primary buttons, active navigation, headings |
| **Secondary** | Soft Teal | `#40A4C4` | Gradients, scanner cards, doctor portal accents |
| **Surface Tint** | Sage | `#EAEFED` | Input borders, subtle card & app-bar gradients |
| **Background** | Warm Off-White | `#FAF8F6` | Scaffold background across patient screens |
| **Accents** | Mint / Lavender / Peach / Sky Blue | `#98D8C8` / `#B8A4C9` / `#FFB6A3` / `#87CEEB` | Section-coded dashboard cards (Diet, AI & Mental Health, Appointments, Yoga) |
| **Highlight** | Coral | `#FF6F61` | Highlights and coral accents |

---

## 🗄 Database & Storage

The repository includes SQL setup scripts in the root directory for provisioning Supabase PostgreSQL tables, RLS policies, and Storage buckets:

| Module | Key Tables | Primary SQL Script(s) |
| --- | --- | --- |
| **User & Patient Profiles** | `user_profiles` (`user_id`, `patient_unique_id`, `allergies`, `profile_picture_url`, etc.) | `ALL_IN_ONE_FIX.sql`, `add_patient_id_columns.sql` |
| **Doctors & Linking** | `doctors`, `doctor_patients` | `doctors_database_complete.sql`, `fix_doctors_rls.sql` |
| **Real-Time Messaging** | `messages` | `supabase_messages_setup.sql` |
| **Medical Reports** | `scan_reports` | Managed in Supabase + `add_title_to_scan_reports.sql` |
| **Diet Planner** | `womens_health_profiles`, `womens_diet_plans` | `diet_planner_database.sql`, `update_diet_planner_with_preferences.sql` |
| **Mental Health & Books** | `mood_logs`, `journal_entries`, `meditation_sessions`, `mood_triggers`, `mental_health_resources`, `book_contents` | `mental_health_database.sql`, `book_content_table.sql` |
| **Appointments & Wellness** | `appointments`, `workout_sessions`, `hydration_logs`, `wellness_goals`, `exercise_recommendations` | `complete_database_setup.sql`, `exercise_wellness_database.sql` |
| **Consultations & Pregnancy** | `consultations`, `doctor_time_slots`, `prescriptions`, `doctor_reviews`, `pregnancy_profiles`, `contractions`, `kick_counts`, `pregnancy_weight_tracking` | `setup_doctor_consultation_database.sql`, `video_consultation_database.sql`, `pregnancy_tracker_database.sql` |

### Supabase Storage Buckets

| Bucket Name | Visibility | Purpose | Policy Script |
| --- | --- | --- | --- |
| `medical_reports` | Private (Signed URLs) | Stores scanned patient medical report images under `reports/<user_id>/...` | Configure authenticated upload/read RLS |
| `avatars` | Public | Stores patient profile pictures under `profile_pictures/...` | `setup_storage_policies.sql` |

---

## 🧰 Tech Stack

| Category | Packages & Services |
| --- | --- |
| **Core** | `flutter`, `flutter_localizations`, `provider` (`^6.1.1`), `intl` (`^0.20.2`) |
| **Backend** | `supabase_flutter` (`^2.5.0`) |
| **AI & Vision** | `http` (`^1.2.0` for Groq & Sarvam APIs), `google_generative_ai` (`^0.4.6`), `google_mlkit_text_recognition` (`^0.13.0`) |
| **Media & UI** | `image_picker` (`^1.0.7`), `audioplayers` (`^6.0.0`), `fl_chart` (`^0.69.0`), `flutter_svg` (`^2.0.9`), `shimmer` (`^3.0.0`) |
| **Notifications & Email** | `flutter_local_notifications` (`^18.0.1`), `timezone` (`^0.9.2`), `mailer` (`^6.1.0`) |
| **Utilities** | `shared_preferences` (`^2.2.2`), `url_launcher` (`^6.2.4`), `uuid` (`^4.3.3`), `path` (`^1.8.3`) |

---

## 📁 Project Structure

```text
paripakvata/
├── lib/
│   ├── main.dart                     # Entry point, Supabase init, AuthWrapper, Login & MainDashboard
│   ├── l10n/                         # ARB files & generated localizations (11 locales)
│   ├── models/                       # 24 domain models (DietPlan, ScanReport, Appointment, Doctor, etc.)
│   ├── providers/                    # LanguageProvider (persisted locale state)
│   ├── screens/                      # 44 screens across Patient, Doctor, AI, Diet, Yoga & Mental Health flows
│   ├── services/                     # Groq, OCR, Sarvam Translation, Messaging, Email, Diet, Music & Wellness
│   ├── utils/                        # AppColors, DailyThoughts, UI constants
│   └── widgets/                      # CustomAppBar, MainNavigation, DashboardCard, TranslatedText, etc.
├── assets/
│   ├── audio/                        # 12 bundled MP3 relaxation & ambient tracks
│   ├── icon/                         # App launcher icon (app_icon.png)
│   ├── images/                       # General images
│   ├── music/                        # Music assets
│   └── yoga/                         # Yoga pose images (butterfly, cat_cow, childs_pose, legs_up_wall, etc.)
├── android/                          # Android build config (namespace: com.example.paripakvata, Java 11, desugaring)
├── ios/, web/, windows/, linux/, macos/
├── test/                             # Widget tests
├── *.sql                             # Supabase schemas, migrations & RLS policies
├── l10n.yaml                         # ARB localization config
└── pubspec.yaml                      # Dependencies & asset manifests
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** (`>=3.3.0 <4.0.0` Dart constraint)
- **Android Studio / Xcode / VS Code** for your target platform (`android`, `ios`, `web`, `windows`, `macos`, `linux`)
- A **Supabase** project
- API keys for **Groq** and **Sarvam AI** (plus Gmail App Password if enabling SMTP welcome emails)

### 1. Clone & Install Packages

```bash
git clone <your-repository-url>
cd paripakvata
flutter pub get
```

### 2. Provision Supabase

1. Open your project's **Supabase SQL Editor** and run the required `.sql` scripts from the repository root (`ALL_IN_ONE_FIX.sql`, `doctors_database_complete.sql`, `supabase_messages_setup.sql`, `diet_planner_database.sql`, `mental_health_database.sql`, `book_content_table.sql`, `complete_database_setup.sql`).
2. In **Supabase Storage**:
   - Create a **private** bucket named `medical_reports`.
   - Create a **public** bucket named `avatars` and run `setup_storage_policies.sql`.

### 3. Configure Service Credentials

Replace the configuration values with your own project credentials:

| Service | File | Configuration Target |
| --- | --- | --- |
| **Supabase** | `lib/main.dart` | `Supabase.initialize(url: ..., anonKey: ...)` |
| **Groq AI** | `lib/services/groq_service.dart` | `GroqService.apiKey` |
| **Sarvam AI** | `lib/services/sarvam_translation_service.dart` | `SarvamTranslationService._apiKey` |
| **SMTP Email (Optional)** | `lib/services/email_service.dart` | `_senderEmail`, `_senderPassword` |

### 4. Run or Build

```bash
# Run on a connected device or emulator
flutter run

# Build a release Android APK
flutter build apk --release
```

---

## 🌍 Multilingual Support

Runtime translation is powered by `LanguageProvider`, `TranslatedText`, and `SarvamTranslationService` with persistent local caching, alongside ARB templates under `lib/l10n/`:

| Code | Language | Native Script | Code | Language | Native Script |
| --- | --- | --- | --- | --- | --- |
| `en` | English | English | `gu` | Gujarati | ગુજરાતી |
| `hi` | Hindi | हिंदी | `kn` | Kannada | ಕನ್ನಡ |
| `ta` | Tamil | தமிழ் | `ml` | Malayalam | മലയാളം |
| `te` | Telugu | తెలుగు | `pa` | Punjabi | ਪੰਜਾਬੀ |
| `bn` | Bengali | বাংলা | `ur` | Urdu | اردو |
| `mr` | Marathi | मराठी | | | |

---

## 📦 Additional & Legacy Modules in Repository

Beyond the active dashboard flows (`MainDashboard` and `MainNavigation`), this repository also contains models, screens, services, and SQL schemas for extended/previously explored features:

- **Pregnancy & Maternal Tracking**: `pregnancy_tracker_screen.dart`, `pregnancy_week_info_screen.dart`, `contraction_timer_screen.dart`, `kick_counter_screen.dart`, `weight_tracker_screen.dart`, `prenatal_appointments_screen.dart` (currently unlinked from `MainDashboard`).
- **Exercise & Habit Trackers**: `exercise_wellness_dashboard_screen.dart`, `workout_logging_screen.dart`, `hydration_tracker_screen.dart`, `wellness_goals_screen.dart`, `exercise_recommendations_screen.dart`.
- **Alternative AI & Music Adapters**: `gemini_service.dart`, `openrouter_service.dart`, `together_service.dart`, `jiosaavn_service.dart`, `spotify_service.dart`, `youtube_music_service.dart`, `doctor_consultation_service.dart`.

---

## 🔒 Production & Safety Checklist

- **Externalize Secrets**: Source files currently contain embedded API/Supabase/SMTP constants (`lib/main.dart`, `lib/services/*.dart`). Move secrets to `--dart-define` environment variables or a secure backend proxy and rotate exposed keys before publishing.
- **Update Tests**: `test/widget_test.dart` still holds the default Flutter counter template; update it with Supabase mocks for CI verification.
- **Medical Disclaimer**: AI-generated report summaries, health chat responses, and diet recommendations are informational aids only and do not substitute professional clinical diagnosis or treatment.
