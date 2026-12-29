# ClinicCare – Firebase Setup Guide

## 1. Create a Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project** and name it `ClinicCare`.
3. Enable **Authentication** → **Sign-in method** → **Email/Password**.
4. Enable **Cloud Firestore** in production mode.

## 2. Register the Android App
1. In Project Settings, click **Add app** → **Android**.
2. Use Android package name: `com.cliniccare.app`.
3. Download `google-services.json` and place it at `android/app/google-services.json`.
4. Uncomment `id "com.google.gms.google-services"` in `android/app/build.gradle`.
5. Run FlutterFire CLI to generate `lib/firebase_options.dart`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## 3. Deploy Firestore Security Rules
```bash
firebase login
firebase init firestore
firebase deploy --only firestore:rules
```
Use the provided `firestore.rules` file in the project root.

## 4. Seed Demo Accounts (Development Only)
1. Download a service account key from **Project Settings → Service Accounts** and save it as `scripts/serviceAccountKey.json` (do NOT commit this file).
2. Run:
   ```bash
   npm install firebase-admin
   node scripts/seed_demo.js
   ```
This creates 1 Admin, 2 Doctors, 1 Receptionist, schedules, and 10 sample patients.
