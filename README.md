# Sahaara AI - Authentication & Medicine Module (Frontend)

Flutter screens: Login, Signup, Medicine Dashboard, Add Medicine form.
Owner: Hamza Ali (FA23-BSE-142)

## Run (first time)
1. Install Flutter (https://docs.flutter.dev/get-started/install) and run `flutter doctor`.
2. Open a terminal inside this folder (the one containing `pubspec.yaml`).
3. Generate the platform folders (android/ios/web...) - existing code is NOT overwritten:
   `flutter create --org com.sahaara --project-name sahaara_ai .`
4. `flutter pub get`
5. `flutter run`            (connected phone / emulator)
   `flutter run -d chrome`  (browser - quickest for a demo)

Demo login: demo@sahaara.ai / demo123  (or press "Use demo account").

## What works
- Signup / Login with form validation (email format, password length, confirm password, duplicate email)
- Medicine dashboard: progress, due-now alerts, filters (All / Upcoming / Taken / Missed)
- Add medicine: name, dosage, type, reminder time, before/after meal, notes
- Mark as taken / Undo, delete medicine, status (Taken / Upcoming / Due now / Missed)
- Data is saved on the device (shared_preferences), so no backend is needed to demo

## Backend (optional, backend/ folder)
MySQL schema + Node.js REST API (auth, medicines, dose history).
1. Run `backend/schema.sql` in MySQL.
2. `cd backend && cp .env.example .env` (fill DB password and JWT_SECRET)
3. `npm install && npm start`
JSON keys in the API match the Flutter `Medicine` model, so connecting the app later only
means replacing the methods in `lib/state/app_state.dart` with HTTP calls.
