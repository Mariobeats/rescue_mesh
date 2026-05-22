# Firebase setup

This project is wired for Firebase Core and Cloud Firestore.

## Android

1. Open the Firebase console and create or select a Firebase project.
2. Add an Android app with package name:

   ```text
   com.example.rescue_mesh
   ```

3. Download `google-services.json`.
4. Place it here:

   ```text
   android/app/google-services.json
   ```

5. Run:

   ```sh
   flutter pub get
   flutter run
   ```

## iOS

1. Add an iOS app in the same Firebase project.
2. Use the bundle identifier from Xcode for the Runner target.
3. Download `GoogleService-Info.plist`.
4. Add it to `ios/Runner` using Xcode so it is included in the Runner target.

## Current local wiring

- `firebase_core` and `cloud_firestore` are in `pubspec.yaml`.
- `Firebase.initializeApp()` runs before `runApp()` in `lib/main.dart`.
- The Android Google Services Gradle plugin is enabled in:
  - `android/settings.gradle.kts`
  - `android/app/build.gradle.kts`
