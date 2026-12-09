# LUMORA Salon Booking App — Flutter + Firebase + MVVM

## Included
- Firebase Email/Password signup and login
- Firestore user profiles with customer/owner role
- Role-aware customer and owner dashboards
- Owner Services CRUD (add, edit, delete)
- Customer live services list
- Black and gold/yellow theme
- Provider-based MVVM structure

## Setup on Windows
1. Create a Flutter project (to generate Android/Windows platform folders):
   `flutter create lumora_salon`
2. Copy this project's `lib` folder and `pubspec.yaml` into the new project.
3. Keep your Firebase-generated `lib/firebase_options.dart`. If you don't have it, run:
   `dart pub global activate flutterfire_cli`
   `flutterfire configure`
   Select your Firebase project and Android platform.
4. In Firebase Console enable Authentication > Email/Password and create Firestore Database.
5. Run:
   `flutter pub get`
   `flutter run`

## Firestore
- `users/{uid}`: uid, name, email, role, createdAt
- `services/{serviceId}`: name, description, price, duration, ownerId, createdAt, updatedAt

Publish `firestore.rules` in Firestore Database > Rules after reviewing them for your app.
These are a learning baseline. For production, assign owner role through trusted admin/backend,
not from an unrestricted public signup flow. Consider service approval/published status before
exposing services to all customers.

## Important
This archive is the complete Flutter application source/configuration, but does not include
machine-specific Firebase credentials or generated platform folders. Generate platform folders
with `flutter create` and Firebase config with `flutterfire configure`.
