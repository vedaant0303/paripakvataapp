# Paripakvata — Women's Health & Wellness Companion

**Paripakvata** is a cross-platform Flutter healthcare application designed as a dual-role (**Patient** and **Doctor**) companion for women's health, preventive care, nutrition, mental wellbeing, and doctor-patient collaboration.

It combines **Supabase** (authentication, PostgreSQL database, real-time messaging, and file storage), **Google ML Kit** (on-device OCR for medical reports), **Groq AI** (`llama-3.1-8b-instant` for medical report summarization, health Q&A, and 15-day personalized diet planning), and **Sarvam AI** (runtime multilingual translation across 11 languages).

---

## Table of Contents

- [Key Features](#key-features)
  - [Patient Portal](#patient-portal)
  - [Doctor Portal](#doctor-portal)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [1. Clone & Install Dependencies](#1-clone--install-dependencies)
  - [2. Configure Supabase Backend](#2-configure-supabase-backend)
  - [3. Configure API Keys & SMTP](#3-configure-api-keys--smtp)
  - [4. Run the Application](#4-run-the-application)
- [Multilingual Support](#multilingual-support)
- [Additional / Legacy Modules in Repository](#additional--legacy-modules-in-repository)
- [Security & Production Notes](#security--production-notes)

---

## Key Features

### Patient Portal

- **Role Selection & Authentication** (`RoleSelectionScreen`, `LoginScreen`):
  - Email/password sign-up and sign-in via Supabase Auth.
  - Automatic generation of a unique Patient ID (e.g., `PT...`) stored in `user_profiles` for linking with doctors, with optional welcome email delivery via SMTP (`EmailService`).
- **Patient Dashboard & 5-Tab Navigation** (`MainDashboard`, `MainNavigation`):
  - Daily motivational thoughts (`DailyThoughts`), health tips, live counts of scheduled appointments and scanned reports, and quick-access feature cards.
  - Bottom navigation tabs for **Home**, **Reports**, **Diet Plan**, **AI Assistant**, and **Wellbeing**.
- **Medical Report OCR & AI Analysis** (`ScanReportScreen`):
  - Capture or pick medical report images using `image_picker`.
  - Extract text locally on-device with `google_mlkit_text_recognition` (`OcrService`).
  - Summarize and title reports via Groq AI (`GroqService`), upload report images to Supabase Storage (`medical_reports` bucket), and persist records in `scan_reports`.
- **AI Gynaecologist Assistant** (`ChatScreen`):
  - Context-aware conversational health assistant powered by Groq (`llama-3.1-8b-instant`) for general women's health questions.
- **Personalized 15-Day Diet Planner** (`DietPlannerScreen`, `RecipeScreen`):
  - Collects a health profile (`womens_health_profiles`) including age, height, weight/BMI, menstrual cycle status, pregnancy/breastfeeding status, hormonal disorders, diet type, cuisine preference, and food allergies.
  - Generates structured 15-day meal plans and macronutrient targets (`womens_diet_plans`) via Groq AI, with recipe guidance and doctor-editable plans.
- **Yoga & Physical Wellness** (`YogaListScreen`, `YogaDetailScreen`):
  - Guided gentle yoga poses with local image assets (`assets/yoga/`), instructions, and benefits.
- **Mental Health, Journaling, Reading & Music Therapy** (`MentalHealthDashboardScreen`, `JournalScreen`, `MentalWellnessExercisesScreen`, `BookReadingScreen`, `MusicTherapyScreen`):
  - Private personal journaling (`journal_entries`), guided breathing/meditation exercises, a wellness book reader (`book_contents`), crisis helpline access, and calming audio/music playback (`audioplayers`, `assets/audio/`, `MusicService`).
- **Appointments & Real-Time Doctor Chat** (`AppointmentScreen`, `DoctorPatientChatScreen`):
  - Schedule and manage appointments (`appointments`) with local reminders via `flutter_local_notifications` and `timezone`.
  - Real-time patient-doctor messaging (`MessagingService` backed by Supabase `messages` table and Realtime channels) with unread badge counts.
- **Profile Management** (`ProfileScreen`):
  - View/copy unique Patient ID, update health details (allergies, current conditions, demographics), and upload profile pictures to the `avatars` Supabase Storage bucket.

### Doctor Portal

- **Doctor Authentication** (`DoctorLoginScreen`, `DoctorSignupScreen`):
  - Dedicated sign-in and registration workflow backed by the `doctors` table and persisted session role via `SharedPreferences`.
- **Doctor Dashboard** (`DoctorDashboardScreen`):
  - Link patients by entering their unique Patient ID (`PT...`) into `doctor_patients`.
  - View assigned patient profiles and unread message counts per patient.
- **Patient Detail & Care Management** (`PatientDetailScreen`, `DoctorDietEditScreen`):
  - Inspect patient medical scan reports, review and edit active patient diet plans, and chat directly with patients in real time.

---

## Tech Stack

| Layer | Technology / Package |
| --- | --- |
| **Framework** | Flutter (`sdk: ">=3.3.0 <4.0.0"`), Material Design |
| **State Management** | `provider` (`LanguageProvider`) |
| **Backend & Database** | `supabase_flutter` (Auth, PostgreSQL, Realtime, Storage) |
| **AI & LLM** | Groq API (`llama-3.1-8b-instant` via `http`), `google_generative_ai` |
| **On-Device OCR** | `google_mlkit_text_recognition` |
| **Translation / i18n** | Sarvam AI Translation API (`SarvamTranslationService`), `flutter_localizations`, `intl` |
| **Media & Charts** | `audioplayers`, `image_picker`, `fl_chart`, `flutter_svg`, `shimmer` |
| **Notifications & Email** | `flutter_local_notifications`, `timezone`, `mailer` |
| **Local Storage & Utils** | `shared_preferences`, `url_launcher`, `uuid`, `path` |

---

## Project Structure

```text
paripakvata/
├── lib/
│   ├── main.dart                     # App initialization, Supabase setup, AuthWrapper, Login & MainDashboard
│   ├── l10n/                         # ARB localization files (en, hi, ta, te, bn, mr, gu, kn, ml, pa, ur)
│   ├── models/                       # Data models (User/Diet, ScanReport, Appointment, MentalHealth, Doctor, etc.)
│   ├── providers/                    # ChangeNotifier providers (language_provider.dart)
│   ├── screens/                      # Patient, Doctor, AI Chat, Diet, Yoga, Mental Health & Auth UI screens
│   ├── services/                     # Supabase, Groq, OCR, Sarvam Translation, Messaging, Email & Music services
│   ├── utils/                        # Theme colors (app_colors.dart), daily thoughts, UI constants
│   └── widgets/                      # Reusable UI components (CustomAppBar, MainNavigation, TranslatedText, etc.)
├── assets/
│   ├── audio/                        # Bundled ambient & relaxation MP3 tracks
│   ├── icon/                         # App launcher icon (app_icon.png)
│   ├── images/                       # General image assets
│   ├── music/                        # Music assets directory
│   └── yoga/                         # Yoga pose illustrations/photos
├── android/                          # Android Gradle config (namespace: com.example.paripakvata)
├── ios/, web/, windows/, linux/, macos/  # Flutter platform targets
├── test/                             # Flutter widget tests
├── *.sql                             # Supabase schema, RLS policy, and migration scripts
├── l10n.yaml                         # Flutter localization configuration
└── pubspec.yaml                      # Package dependencies & asset declarations
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** (with Dart `>=3.3.0 <4.0.0`)
- **Android Studio / Xcode / VS Code** with platform tooling for your target device
- A **Supabase** project (URL + anon key)
- API keys for **Groq** and **Sarvam AI** (and optionally Gmail App Password for SMTP welcome emails)

### 1. Clone & Install Dependencies

```bash
git clone <your-repository-url>
cd paripakvata
flutter pub get
```

### 2. Configure Supabase Backend

Execute the SQL scripts in the repository root inside your **Supabase SQL Editor** to provision tables, columns, and Row-Level Security (RLS) policies:

1. **Core Patient Profiles & Fixes**:
   - `ALL_IN_ONE_FIX.sql` (provisions/repairs `user_profiles` columns including `patient_unique_id`, `allergies`, `profile_picture_url`)
2. **Doctor Portal & Messaging**:
   - `doctors_database_complete.sql` (or `doctors_database.sql`, `fix_doctors_rls.sql`)
   - `supabase_messages_setup.sql` (creates `messages` table for real-time doctor-patient chat)
   - `setup_doctor_consultation_database.sql` (consultations, slots, prescriptions, reviews)
3. **Health Modules**:
   - `diet_planner_database.sql` & `update_diet_planner_with_preferences.sql` (`womens_health_profiles`, `womens_diet_plans`)
   - `mental_health_database.sql` (`mood_logs`, `journal_entries`, `meditation_sessions`, `mood_triggers`, `mental_health_resources`)
   - `book_content_table.sql` (`book_contents`)
   - `complete_database_setup.sql` (appointments, exercise/hydration/wellness goals, and pregnancy tracking tables)
4. **Supabase Storage Buckets**:
   - Create a **private** bucket named `medical_reports` for scanned medical report uploads.
   - Create a **public** bucket named `avatars` for user profile pictures, then run `setup_storage_policies.sql`.

### 3. Configure API Keys & SMTP

Update the service configuration values with your own keys before building or deploying:

- **Supabase**: `url` and `anonKey` in `lib/main.dart`
- **Groq AI**: `GroqService.apiKey` in `lib/services/groq_service.dart`
- **Sarvam Translation**: `SarvamTranslationService._apiKey` in `lib/services/sarvam_translation_service.dart`
- **SMTP Email (Optional)**: `_senderEmail` and `_senderPassword` in `lib/services/email_service.dart`

### 4. Run the Application

```bash
# Run on a connected device or emulator
flutter run

# Build a release Android APK
flutter build apk --release
```

---

## Multilingual Support

Paripakvata supports runtime UI switching across **11 languages** via `LanguageProvider`, `TranslatedText`, and `SarvamTranslationService` (with local caching in `SharedPreferences`):

- English (`en`)
- Hindi (`hi` — हिंदी)
- Tamil (`ta` — தமிழ்)
- Telugu (`te` — తెలుగు)
- Bengali (`bn` — বাংলা)
- Marathi (`mr` — मराठी)
- Gujarati (`gu` — ગુજરાતી)
- Kannada (`kn` — ಕನ್ನಡ)
- Malayalam (`ml` — മലയാളം)
- Punjabi (`pa` — ਪੰਜਾਬੀ)
- Urdu (`ur` — اردو)

ARB translation files are also maintained under `lib/l10n/`.

---

## Additional / Legacy Modules in Repository

While the primary dashboard (`MainDashboard`) and `MainNavigation` expose the active women's health workflows listed above, the codebase also retains screens, models, services, and SQL schemas for additional/experimental capabilities:

- **Pregnancy & Maternal Tracking**: `pregnancy_tracker_screen.dart`, `pregnancy_week_info_screen.dart`, `contraction_timer_screen.dart`, `kick_counter_screen.dart`, `weight_tracker_screen.dart`, `prenatal_appointments_screen.dart` (currently unlinked from `MainDashboard`).
- **Exercise & Wellness Trackers**: `exercise_wellness_dashboard_screen.dart`, `workout_logging_screen.dart`, `hydration_tracker_screen.dart`, `wellness_goals_screen.dart`, `exercise_recommendations_screen.dart`.
- **Additional AI & Consultation Adapters**: `gemini_service.dart`, `openrouter_service.dart`, `together_service.dart`, `jiosaavn_service.dart`, `spotify_service.dart`, `youtube_music_service.dart`, `doctor_consultation_service.dart`.

---

## Security & Production Notes

- **Move Secrets Out of Source Code**: Several API keys and SMTP credentials are currently defined as constants in `lib/main.dart` and `lib/services/*.dart`. Before publishing or sharing this repository publicly, rotate those keys and inject secrets via `--dart-define` or a secure backend proxy.
- **Test Suite**: `test/widget_test.dart` currently contains the default Flutter counter smoke test and should be updated to match `MyApp` and Supabase mocking before running CI tests.
- **Medical Disclaimer**: AI-generated health insights, report summaries, and diet plans in Paripakvata are for informational support only and do not replace professional medical diagnosis or treatment.
