# Complete File-by-File Documentation — Stocksyn Pro (`syncable_audit`)

This document provides a complete, code-verified explanation of every application source file, test file, and key configuration file in the repository, organized according to the actual folder structure.

---

## Folder: `lib/`

### File: `main.dart`
- **Relative Path:** `lib/main.dart`
- **File Type:** `.dart`
- **Purpose:** Application bootstrap, platform/Firebase initialization, GetX dependency injection, and root Material 3 widget setup.
- **Main Functionality:**
  - Ensures Flutter widget binding initialization (`WidgetsFlutterBinding.ensureInitialized()`).
  - Locks mobile orientation to portrait (`DeviceOrientation.portraitUp`) on Android/iOS when not running on Web.
  - Initializes Firebase (`await Firebase.initializeApp()`) inside a defensive `try/catch` block so startup logs a warning rather than crashing if Firebase is unavailable on desktop/tests.
  - Initializes `LocalStorageService` asynchronously and registers it permanently via `Get.put`.
  - Registers permanent `AuditController` and `AuthController` instances using constructor dependency injection.
  - Launches `StocksynProApp` with `authController.initialScreen`.
- **Important Classes & Functions:** `main()`, `StocksynProApp` (`StatelessWidget` wrapping `GetMaterialApp`).
- **Dependencies & Imports:** `dart:io`, `firebase_core`, `flutter/foundation.dart`, `flutter/material.dart`, `flutter/services.dart`, `get`, `app_colors.dart`, `audit_controller.dart`, `auth_controller.dart`, `firebase_auth_service.dart`, `firestore_sync_service.dart`, `local_storage_service.dart`.
- **Relationships:** Root orchestrator wiring Services → Controllers → Initial View.

---

## Folder: `lib/constants/`

### File: `app_colors.dart`
- **Relative Path:** `lib/constants/app_colors.dart`
- **File Type:** `.dart`
- **Purpose:** Centralizes all brand and semantic UI colors in one location.
- **Main Functionality:** Exposes static `Color` constants (`navy: 0xFF0D2B5E`, `blue: 0xFF1E5BB8`, `lightBlue: 0xFFB8D8F5`, `green: 0xFF2E9E4F`, `orange: 0xFFF28C28`, `red: 0xFFD64545`, `background: 0xFFF4F6FA`, `grey: 0xFF5A6B8C`).
- **Important Classes & Functions:** `AppColors`.
- **Dependencies & Imports:** `package:flutter/material.dart`.
- **Relationships:** Imported by `lib/main.dart` and all view files under `lib/views/`.

---

## Folder: `lib/models/`

### File: `user_profile.dart`
- **Relative Path:** `lib/models/user_profile.dart`
- **File Type:** `.dart`
- **Purpose:** Models the authenticated user's profile for both local offline storage and Cloud Firestore persistence.
- **Main Functionality:**
  - Stores `uid`, `fullName`, `email`, `emailVerified`, and `createdAt`.
  - Provides `copyWith()` for immutable updates.
  - Serializes to/from JSON (`toJson()`, `fromJson()`) using UTC ISO-8601 date strings for `SharedPreferences`.
  - Serializes to/from Cloud Firestore (`toFirestore({bool isCreate})`, `fromFirestore()`), setting `FieldValue.serverTimestamp()` for `updatedAt` and (on create) `createdAt`.
- **Important Classes & Functions:** `UserProfile`, `copyWith`, `toJson`, `fromJson`, `toFirestore`, `fromFirestore`.
- **Dependencies & Imports:** `package:cloud_firestore/cloud_firestore.dart`.
- **Relationships:** Returned by `FirebaseAuthService`, cached by `LocalStorageService`, and observed via `Rxn<UserProfile>` in `AuthController`.

### File: `audit_item.dart`
- **Relative Path:** `lib/models/audit_item.dart`
- **File Type:** `.dart`
- **Purpose:** Represents a single scanned or manually entered inventory audit row with offline sync state.
- **Main Functionality:**
  - Holds `id` (microsecond timestamp string), `uid` (owner UID), `name`, `sku`, `time` (formatted display time), `scannedAt` (UTC ISO-8601 string), `qty` (default `1`), and `isSynced` (default `false`).
  - Provides `copyWith()`, `toJson()`, `fromJson()` (with backward-compatible `legacyTimestamp` fallback derived from numeric `id`), `toFirestore(String ownerUid)` (injects `syncedAt: FieldValue.serverTimestamp()`), and `fromFirestore()` (sets `isSynced: true`).
  - Overrides `operator ==` and `hashCode` by `id`.
- **Important Classes & Functions:** `AuditItem`, `copyWith`, `toJson`, `fromJson`, `toFirestore`, `fromFirestore`.
- **Dependencies & Imports:** `package:cloud_firestore/cloud_firestore.dart`.
- **Relationships:** Managed in `AuditController.items`, persisted via `LocalStorageService`, and synced via `FirestoreSyncService`.

---

## Folder: `lib/services/`

### File: `local_storage_service.dart`
- **Relative Path:** `lib/services/local_storage_service.dart`
- **File Type:** `.dart`
- **Purpose:** Handles offline-first device persistence via `SharedPreferences`.
- **Main Functionality:**
  - `init()` acquires `SharedPreferences.getInstance()`.
  - Session methods: `saveUserProfile()`, `getUserProfile()`, `clearSession()` (also cleans legacy keys `employeeId`, `serverUrl`, `demoMode`).
  - Per-user audit item storage keyed by `audit_items_<uid>`: `loadAuditItems(uid)` and `saveAuditItems(uid, items)`.
  - Preference storage: `getAutoSync()` and `setAutoSync(value)` under key `auto_sync`.
- **Important Classes & Functions:** `LocalStorageService`.
- **Dependencies & Imports:** `dart:convert`, `package:shared_preferences/shared_preferences.dart`, `audit_item.dart`, `user_profile.dart`.
- **Relationships:** Injected into both `AuthController` and `AuditController`.

### File: `firebase_auth_service.dart`
- **Relative Path:** `lib/services/firebase_auth_service.dart`
- **File Type:** `.dart`
- **Purpose:** Encapsulates Firebase Authentication operations and Firestore `users/{uid}` profile document synchronization.
- **Main Functionality:**
  - Guards all SDK access with `_isFirebaseInitialized` (`Firebase.apps.isNotEmpty`), throwing typed `FirebaseAuthException` / `FirebaseException` when uninitialized.
  - `register()`: creates Firebase Auth user, sets `displayName`, sends verification email, reloads user, and performs a best-effort Firestore `users/{uid}` profile write.
  - `login()`: signs in with email/password, reloads user, fetches or creates `users/{uid}` document in Firestore, and syncs `emailVerified: true` to Firestore if newly verified.
  - `sendVerificationEmail()`, `reloadAndCheckEmailVerified()` (updates Firestore `emailVerified` when verified), `sendPasswordResetEmail()`, `signOut()`.
  - `mapError()`: translates Firebase Auth error codes (`invalid-email`, `user-disabled`, `user-not-found`, `wrong-password`, `invalid-credential`, `email-already-in-use`, `weak-password`, `too-many-requests`, `network-request-failed`, `operation-not-allowed`, `firebase-not-initialized`) into user-friendly strings.
- **Important Classes & Functions:** `FirebaseAuthService`.
- **Dependencies & Imports:** `cloud_firestore`, `firebase_auth`, `firebase_core`, `user_profile.dart`.
- **Relationships:** Consumed exclusively by `AuthController` (and mocked by `FakeFirebaseAuthService` in tests).

### File: `firestore_sync_service.dart`
- **Relative Path:** `lib/services/firestore_sync_service.dart`
- **File Type:** `.dart`
- **Purpose:** Provides Cloud Firestore CRUD operations for per-user audit items.
- **Main Functionality:**
  - Targets collection `users/{uid}/audit_items`.
  - `uploadItem(uid, item)`: writes/merges document `{itemId}` using `item.toFirestore(uid)`.
  - `fetchItems(uid)`: fetches all documents in `users/{uid}/audit_items` and sorts client-side by `scannedAt` descending (avoiding composite index requirements).
  - `deleteItem(uid, itemId)`: deletes document `{itemId}`.
- **Important Classes & Functions:** `FirestoreSyncService`.
- **Dependencies & Imports:** `cloud_firestore`, `firebase_core`, `audit_item.dart`.
- **Relationships:** Consumed exclusively by `AuditController` (and mocked by `FakeFirestoreSyncService` in tests).

---

## Folder: `lib/controllers/`

### File: `auth_controller.dart`
- **Relative Path:** `lib/controllers/auth_controller.dart`
- **File Type:** `.dart`
- **Purpose:** Reactive GetX controller governing user authentication, form validation, email verification gate, session restoration, and logout.
- **Main Functionality:**
  - Reactive state: `currentUser` (`Rxn<UserProfile>`), `isLoading`, `errorMessage`, `infoMessage`.
  - `onInit()` invokes `_restoreLocalSession()`, checking `LocalStorageService` first and falling back to `currentFirebaseUser`.
  - `initialScreen` routes to `LoginView` (no user), `VerifyEmailView` (unverified), or `HomeView` (verified).
  - `register()`: validates name (>=2 chars), email (`GetUtils.isEmail`), password (>=6 chars), and confirmation match; persists profile locally, loads `AuditController` for UID, navigates to `VerifyEmailView`, and displays snackbar.
  - `login()`: validates email/password, persists profile, loads `AuditController` for UID, enforces email verification, calls `pullFromCloudIfEmpty()`, and navigates to `HomeView`.
  - `resendVerificationEmail()`, `checkEmailVerified()`, `skipEmailVerificationForDev()` (development bypass marking `emailVerified: true` locally), `sendPasswordReset()`, and `logout()` (clears local session and `AuditController` state even if offline).
- **Important Classes & Functions:** `AuthController`.
- **Dependencies & Imports:** `flutter/material.dart`, `get`, `user_profile.dart`, `firebase_auth_service.dart`, `local_storage_service.dart`, auth/dashboard views, `audit_controller.dart`.
- **Relationships:** Mediates between `LoginView`, `RegisterView`, `VerifyEmailView`, `ForgotPasswordView`, `HomeView`, `SyncSettingsView`, and `FirebaseAuthService`/`LocalStorageService`.

### File: `audit_controller.dart`
- **Relative Path:** `lib/controllers/audit_controller.dart`
- **File Type:** `.dart`
- **Purpose:** Reactive GetX controller managing offline-first inventory scans, search/filtering, network monitoring, and Cloud Firestore synchronization.
- **Main Functionality:**
  - Reactive state: `items`, `isOnline`, `isSyncing`, `autoSync`, `syncProgress`, `syncDone`, `syncFailed`, `syncTotal`, `searchText`, `filter` (`All` | `Pending` | `Synced`).
  - Computed getters: `totalScans`, `pendingCount`, `syncedCount`, `visibleItems` (applies filter + case-insensitive name/SKU query).
  - `onInit()` restores `autoSync` preference, loads cached user's items, subscribes to `Connectivity().onConnectivityChanged` (triggering `_autoSyncIfEnabled()` upon reconnection), and starts a 30-second periodic auto-sync timer.
  - `addScan(sku, {name, qty})`: normalizes SKU; if an unsynced (`!isSynced`) item with the same SKU exists, increments `qty` and optionally updates `name`; otherwise prepends a new `AuditItem` and saves locally.
  - `updateItem()`: updates name/qty (deletes if `qty <= 0`), marks `isSynced = false`, and saves locally.
  - `deleteItem()`: removes locally and deletes from Firestore if synced and online.
  - `syncNow()`: uploads each pending item sequentially via `_syncService.uploadItem()`, persisting after each success and updating `syncProgress`, returning `SyncResult(done, failed, error)`.
  - `pullFromCloud()` / `pullFromCloudIfEmpty()`: fetches cloud items and merges non-duplicate IDs sorted by `scannedAt` descending.
  - `onClose()` cancels `_autoTimer` and `_connectivitySubscription`.
- **Important Classes & Functions:** `SyncResult`, `AuditController`.
- **Dependencies & Imports:** `dart:async`, `connectivity_plus`, `get`, `audit_item.dart`, `firestore_sync_service.dart`, `local_storage_service.dart`.
- **Relationships:** Driven by `HomeView`, `ScannerView`, `ItemsView`, `SyncSettingsView`, and lifecycle hooks in `AuthController`.

---

## Folder: `lib/views/`

### Folder: `lib/views/auth/`

- **`login_view.dart` (`LoginView`, `_LoginViewState`)**: Email & Password form with password visibility toggle, `Forgot Password?` link, reactive error banner, loading spinner on `LOG IN` button, and `Register` link.
- **`register_view.dart` (`RegisterView`, `_RegisterViewState`)**: 4-field form (`Full Name`, `Email Address`, `Password (min 6 characters)`, `Confirm Password`) with visibility toggles, reactive error display, and `CREATE ACCOUNT` action.
- **`verify_email_view.dart` (`VerifyEmailView`)**: Displays target email, reactive error/info banners, `I'VE VERIFIED MY EMAIL` button, `RESEND VERIFICATION EMAIL` button, `SKIP / DEMO VERIFY (BYPASS)` button, and `Use a different account` / AppBar logout action.
- **`forgot_password_view.dart` (`ForgotPasswordView`, `_ForgotPasswordViewState`)**: Email input with reactive error/info feedback and `SEND RESET LINK` button calling `AuthController.sendPasswordReset()`.

### Folder: `lib/views/dashboard/`

- **`home_view.dart` (`HomeView`)**: Displays logged-in user's full name in AppBar, email and reactive `ONLINE`/`OFFLINE` badge in header banner, summary card (`TOTAL SCANS`, `PENDING SYNC`, `CLOUD SYNCED`), navigation buttons (`START SCANNING`, `VIEW ITEMS`, `SYNC & PROFILE`), and confirmation dialog for logout.

### Folder: `lib/views/scanner/`

- **`scanner_view.dart` (`ScannerView`, `_ScannerViewState`)**: Split-screen live `MobileScanner` camera view (back camera, `DetectionSpeed.noDuplicates`, viewfinder overlay, close/torch/sync icons, 2-second duplicate-scan throttle, haptic feedback, `SAVED LOCALLY` toast, camera permission error fallback) paired with a `MANUAL SKU INPUT` bottom form (`Product Name (optional)` + `Enter SKU / Barcode` + `ADD`).

### Folder: `lib/views/items/`

- **`items_view.dart` (`ItemsView`)**: Search bar (`Search SKU or name...`), AppBar filter toggle (`All` / `Pending` / `Synced`), `ListView.builder` of item cards showing `name`, `sku · time`, `Synced`/`Pending` badge, inline `-`/`+` quantity buttons, tap-to-edit `AlertDialog` (name & quantity), delete button, and bottom actions (`SYNC TO CLOUD`, `+ SCAN MORE ITEMS`).

### Folder: `lib/views/settings/`

- **`sync_settings_view.dart` (`SyncSettingsView`)**: Displays locally persisted user profile card (name, email, email verification status), Cloud Firestore Sync card (`ONLINE`/`OFFLINE` label, `SYNC NOW` button with spinner, `RESTORE FROM CLOUD` button), `AUTO-SYNC WHEN ONLINE` `SwitchListTile`, sync `LinearProgressIndicator` progress card, `CLEAR SYNCED ITEMS` button, and `LOG OUT` button.

---

## Folder: `lib/widgets/`

### File: `app_logo.dart`
- **Relative Path:** `lib/widgets/app_logo.dart`
- **File Type:** `.dart`
- **Purpose:** Renders the custom Stocksyn Pro brand icon and optional title wordmark.
- **Main Functionality:** Draws a dark rounded square container (`#111418`) with neon-green (`#1BE785`) glowing border, four ascending chart bars, an `Icons.trending_up` arrow overlay, and optional `"Stock Syn Pro"` `RichText` wordmark.
- **Important Classes & Functions:** `AppLogo` (`size`, `showText`).
- **Dependencies & Imports:** `package:flutter/material.dart`.
- **Relationships:** Used on `LoginView` and verified in `test/widget_test.dart`.

---

## Folder: `test/`

### File: `widget_test.dart`
- **Relative Path:** `test/widget_test.dart`
- **File Type:** `.dart`
- **Purpose:** Automated unit and widget test suite for core models, offline storage, controllers, and authentication views.
- **Main Functionality:**
  - Implements in-memory `FakeFirebaseAuthService` and `FakeFirestoreSyncService` doubles so tests run deterministically without network/Firebase native plugins.
  - Uses `SharedPreferences.setMockInitialValues({})` and `Get.reset()` per test.
  - Verifies 9 test cases across 4 groups: `Model & LocalStorageService Tests` (3), `AuditController Offline & Sync Tests` (1), `AuthController Validation Tests` (2), and `MVC GetX Views Widget Tests` (3).
- **Important Classes & Functions:** `FakeFirebaseAuthService`, `FakeFirestoreSyncService`, `main()`.
- **Dependencies & Imports:** `flutter_test`, `get`, `shared_preferences`, controllers, models, services, auth views, `app_logo.dart`.
- **Relationships:** Validates the MVC layers independently of live Firebase services.

---

## Root Configuration & Firebase Files

- **`pubspec.yaml` / `pubspec.lock`**: Package manifest (`syncable_audit` v`1.0.0+1`, Dart `>=3.5.0 <4.0.0`) and exact resolved dependency versions.
- **`analysis_options.yaml`**: Enables `package:flutter_lints/flutter.yaml` and excludes platform/build directories from Dart analysis.
- **`.firebaserc`**: Binds the workspace default Firebase alias to project `stocksyn-pro-audit-2026`.
- **`firebase.json`**: Configures Firebase Auth (`emailPassword: true`) and maps Firestore rules/indexes files.
- **`firestore.rules`**: Rules v2 enforcing authenticated owner-only access (`request.auth.uid == userId`), strict field allowlists (`hasOnlyAllowedFields`, `hasRequiredFields`), string length bounds, email regex validation, ISO-8601 `scannedAt` regex validation, `qty` bounds (`1..1,000,000`), immutable field checks (`uid`, `email`, `createdAt`, `id`), and default deny-all fallback.
- **`firestore.indexes.json`**: Empty custom index configuration (`indexes: []`, `fieldOverrides: []`), as sorting is handled client-side.
- **`.gitignore`**: Excludes secrets (`google-services.json`, `GoogleService-Info.plist`, `.env*`), local `.zip` archives, `travelnest/`, `syncable_audit/`, `ppt_data.txt`, build directories, and IDE/Dart caches.
- **`.metadata`**: Flutter tool metadata recording stable channel and template revision `c197ca5199e9ee5661e865596c9c07294dfab51c`.
- **`android/app/build.gradle.kts` & `android/settings.gradle.kts`**: Configures AGP `8.11.1`, Kotlin `2.2.20`, Google Services plugin `4.4.2`, Java 17 target, and `applicationId = "com.syncable.syncable_audit"`.
- **`android/app/src/main/AndroidManifest.xml`**: Declares `INTERNET`, `ACCESS_NETWORK_STATE`, and `CAMERA` permissions, optional camera hardware feature, app label `"Stocksyn Pro"`, and `MainActivity`.
- **`web/index.html` & `web/manifest.json`**: Web bootstrapper (contains placeholder Firebase CDN snippet) and PWA manifest.
- **`ios/Runner/Info.plist`**: Declares `NSCameraUsageDescription` and iOS app metadata (`Syncable Audit`).
