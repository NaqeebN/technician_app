# Technician Anywhere

A complete Flutter service marketplace scaffold using MVP architecture, Provider state management, and Firebase from startup.

## Architecture

- **Models**: Firestore-ready data classes with `toMap`, `fromMap`, and document factories.
- **Views**: Screens and reusable widgets only. No direct Firebase calls.
- **Presenters**: Business operations that coordinate providers and Firebase services.
- **Providers**: `ChangeNotifier` state containers exposing loading, errors, data, and subscriptions.
- **Services**: Firebase Authentication, Cloud Firestore, Firebase Storage, and Firebase Cloud Messaging structure.

## Folder Structure

```text
lib/
  core/
    constants/app_constants.dart
    theme/app_theme.dart
    utils/responsive_helper.dart
    utils/validators.dart
  models/
    app_user_model.dart
    service_provider_model.dart
    service_category_model.dart
    service_request_model.dart
    verification_document_model.dart
  presenters/
    auth_presenter.dart
    category_presenter.dart
    provider_presenter.dart
    request_presenter.dart
    user_presenter.dart
  providers/
    auth_provider.dart
    user_provider.dart
    service_provider_provider.dart
    service_request_provider.dart
    category_provider.dart
  services/
    firebase_auth_service.dart
    firestore_service.dart
    firebase_storage_service.dart
    notification_service.dart
  views/
    splash/
    auth/
    user/
    service_provider/
    shared/
  widgets/
  routes/app_routes.dart
  firebase_options.dart
  main.dart
```

## Dependencies

`pubspec.yaml` includes:

- `provider`
- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `firebase_storage`
- `firebase_messaging`
- `image_picker`
- `file_picker`
- `uuid`
- `intl`

## Firebase Setup

1. Create a Firebase project.
2. Enable Email/Password sign-in in Firebase Authentication.
3. Create Cloud Firestore and Firebase Storage.
4. Install Firebase CLI and FlutterFire CLI.
5. Run `flutterfire configure` from this project root.
6. Replace `lib/firebase_options.dart` with the generated file.
7. Add `google-services.json` to `android/app/` and `GoogleService-Info.plist` to `ios/Runner/` if your FlutterFire workflow provides them.
8. Deploy `firestore.rules`, `storage.rules`, and `firestore.indexes.json`.

Official references:

- Firebase Flutter setup: https://firebase.google.com/docs/flutter/setup
- Firebase Security Rules with Auth: https://firebase.google.com/docs/rules/rules-and-auth
- Firestore rules conditions and queries: https://firebase.google.com/docs/firestore/security/rules-conditions

## Android and iOS Notes

- Android manifest includes internet, camera, and Android 13 notification permissions.
- iOS `Info.plist` includes camera, photo library, and notification usage descriptions.
- Keep your Android `applicationId` and iOS bundle identifier aligned with the Firebase apps you register.
- Firebase Messaging on iOS also requires APNs setup in the Firebase console before production notifications work.

## Firestore Collections

- `users/{userId}`
- `service_providers/{providerId}`
- `service_providers/{providerId}/verification_documents/{documentId}`
- `service_categories/{categoryId}`
- `service_requests/{requestId}`

Provider verification starts as `pending`. Approved providers can access the dashboard. Provider request streams are filtered by selected service category.

## Seed Categories

`CategoryProvider.seedDefaultCategoriesIfEmpty()` calls `FirestoreService.seedDefaultCategoriesIfEmpty()` and creates:

Maid, Mechanic, Electrician, Plumber, AC Technician, Carpenter, Cleaner, Painter, Other.

Use this during development or run equivalent seed logic from a trusted admin/server context. The production rules draft allows category writes only to admin users.

## Suggested Indexes

The included `firestore.indexes.json` defines:

- `service_categories`: `isActive ASC`, `name ASC`
- `service_requests`: `userId ASC`, `createdAt DESC`
- `service_requests`: `categoryId ASC`, `status ASC`, `createdAt DESC`

## Run

```bash
flutter pub get
flutter run
```

## Debug Demo Accounts

In debug builds, the login screen includes local demo access for testing:

- User: `demo.user@technician.test`
- Service provider: `demo.provider@technician.test`
- Password: `password123`

The demo provider is treated as approved locally so the provider dashboard can be tested without admin verification.

Run checks with:

```bash
flutter analyze
flutter test
```
