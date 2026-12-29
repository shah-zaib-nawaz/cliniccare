# ClinicCare – Project Documentation

## 1. Introduction
ClinicCare is an Android-first Clinic Management System designed to streamline daily clinical, administrative, and front-desk operations for small and medium-sized outpatient clinics.

## 2. Problem Statement
Many small clinics rely on paper registers or disconnected spreadsheets for patient records, appointment scheduling, prescriptions, and billing. This leads to double-booked time slots, lost medical histories, illegible handwritten prescriptions, and inaccurate revenue tracking.

## 3. Objectives
- Centralize patient, doctor, appointment, visit, prescription, and payment records in Cloud Firestore.
- Enforce strict role-based access control (RBAC) across Admin, Doctor, and Receptionist roles.
- Prevent appointment double-booking using atomic Firestore transactions.
- Generate standardized, printable PDF prescriptions and payment receipts.

## 4. Scope
- **In Scope:** Android mobile application, staff authentication, patient registration/search, doctor & schedule management, appointment booking & status tracking, medical visit notes, multi-medicine prescriptions with PDF export, payment tracking, and analytics dashboards.
- **Out of Scope:** Online payment gateways, AI diagnostics, and web/desktop portals.

## 5. Functional Requirements
1. **Authentication:** Email/password login, session persistence, role identification, and Admin-only staff creation.
2. **Admin Module:** Live clinic statistics, weekly appointment chart, doctor & receptionist management, clinic settings, and reports.
3. **Patient Module:** Patient registration, editing, deletion protection for active appointments, search, and full history tabs.
4. **Appointment Module:** Working-hour slot generation, conflict prevention, check-in, and cancellation.
5. **Clinical Module:** Visit recording, diagnosis, follow-up date, and multi-medicine prescriptions with PDF export.
6. **Payment Module:** Fee collection, discount calculation, unpaid appointment tracking, and PDF receipts.

## 6. Non-Functional Requirements
- **Security:** Enforced via Firebase Authentication and `firestore.rules` (not just UI hiding).
- **Usability:** Material Design 3 with consistent color hierarchy, empty states, and form validation.
- **Maintainability:** Layered architecture (`models/`, `services/`, `providers/`, `screens/`, `core/`).

## 7. System Architecture
```
UI Screens (lib/screens/)
   ↓
Providers / State Management (lib/providers/)
   ↓
Services Layer (lib/services/)
   ↓
Cloud Firestore & Firebase Auth (or DemoStore when unconfigured)
```

## 8. User Roles
- **Admin:** Full operational oversight, staff account creation, schedules, reports, and clinic settings.
- **Doctor:** Personal schedule, assigned appointments, clinical visits, diagnoses, and prescriptions.
- **Receptionist:** Patient registration, appointment booking/check-in, and payment collection.
