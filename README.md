# ClinicCare – Clinic Management System

ClinicCare is a role-based Android mobile application built with **Flutter**, **Dart (Material Design 3)**, and **Firebase** for small and medium-sized medical clinics.

## Key Features
- **Role-Based Dashboards:** Dedicated navigation and permissions for **Admin**, **Doctor**, and **Receptionist**.
- **Authentication & Security:** Firebase Authentication with role-guarded routing (`GoRouter`) and Cloud Firestore Security Rules.
- **Patient Management:** Auto-generated Patient IDs, registration, editing, search (by name, phone, or ID), and tabbed patient profiles.
- **Doctor & Schedule Management:** Specialization filtering, consultation fees, availability status, and configurable weekly schedules with break times.
- **Appointment Booking:** Slot generation within working hours, conflict prevention using atomic Firestore transactions (`appointmentSlotLocks`), check-in, and cancellation slot release.
- **Medical Visits & Prescriptions:** Clinical visit recording (complaint, symptoms, diagnosis, treatment, follow-up) and multi-medicine prescriptions with printable/shareable **PDF generation**.
- **Payments & Reports:** Consultation fee recording, discounts, payment receipts (PDF), and live dashboard analytics using `fl_chart`.

## Technology Stack
- **Frontend:** Flutter, Dart, Material 3, Google Fonts, `fl_chart`
- **State & Routing:** `provider`, `go_router`
- **Backend:** Firebase Authentication, Cloud Firestore, Firebase Storage, Firebase Cloud Messaging (optional)
- **Utilities:** `intl`, `pdf`, `printing`, `image_picker`, `shared_preferences`

## Installation & Running
1. Ensure **Flutter SDK (>=3.4.0)** and **Android Studio / Android SDK** are installed (`flutter doctor`).
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Configure Firebase (see [FIREBASE_SETUP.md](FIREBASE_SETUP.md)).
   - Until Firebase is configured in `lib/firebase_options.dart`, the app runs in **Development Demo Mode** using an in-memory store so you can preview all workflows safely.
4. Run on an Android emulator or physical device:
   ```bash
   flutter run
   ```
5. Build a release APK:
   ```bash
   flutter build apk --release
   ```
