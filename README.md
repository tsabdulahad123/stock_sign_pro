# Stocksyn Pro (`syncable_audit`)

Offline-first mobile barcode and SKU inventory auditing application built with **Flutter**, **MVC + GetX Architecture**, **Firebase Authentication**, and **Cloud Firestore**.

> **Academic Project** — COMSATS University Islamabad, Sahiwal Campus (Department of Computer Science)
> **Course:** Mobile App Development | **Instructor:** Mr. Ali Sher Kashif

---

## Project Description

Warehouse floors, stockrooms, and retail storage areas frequently experience weak or unavailable internet connectivity. **Stocksyn Pro** solves this problem by adopting an **offline-first** workflow: every scanned barcode or manually entered SKU is immediately persisted locally on the device via `SharedPreferences` as a `Pending` audit record, and synchronized per user to **Cloud Firestore** whenever connectivity is available (either manually or via background auto-sync).

---

## Project Objectives

1. Enable fast inventory counting via live camera barcode scanning (with torch toggle and duplicate-scan debouncing) and manual SKU entry.
2. Guarantee zero data loss offline by persisting user sessions and audit items locally in `SharedPreferences` before cloud upload.
3. Provide secure per-user authentication using Firebase Email/Password authentication, email verification, and password reset.
4. Synchronize audit items reliably with Cloud Firestore under strict owner-only security rules (`users/{uid}/audit_items/{itemId}`).
5. Maintain a clean, modular **MVC + GetX** codebase with unit and widget test coverage.

---

## Main Features

- **Firebase Authentication Flow**:
  - Account registration (`Full Name`, `Email`, `Password`, `Confirm Password`) with automatic verification email dispatch and Firestore profile creation.
  - Email verification gate (`VerifyEmailView`) with verification re-check, resend link, and a development bypass button (`SKIP / DEMO VERIFY`).
  - Email/Password login with automatic cloud profile sync and initial cloud restore if local records are empty.
  - Password reset via email (`ForgotPasswordView`) and offline-safe logout that clears local session state.
- **Live Barcode Scanner & Manual Entry (`ScannerView`)**:
  - Real-time back-camera barcode scanning using `mobile_scanner` (`DetectionSpeed.noDuplicates`) with 2-second same-SKU debounce, haptic feedback, and camera torch toggle.
  - Manual SKU and optional product name entry form for damaged or unreadable labels.
  - Smart duplicate aggregation: scanning or adding an SKU that already exists in `Pending` state increments its quantity instead of creating a duplicate row.
- **Dashboard & Inventory Management (`HomeView`, `ItemsView`)**:
  - Real-time reactive statistics: **Total Scans**, **Pending Sync**, and **Cloud Synced**, plus live **ONLINE / OFFLINE** connectivity badge.
  - Search by product name or SKU, cycle filters (`All` / `Pending` / `Synced`), inline `+`/`-` quantity controls, edit dialog (name & quantity), and delete (including remote Firestore deletion for synced items when online).
- **Cloud Sync & Restore (`SyncSettingsView`)**:
  - Manual **Sync Now** with real-time linear progress bar (`syncDone`, `syncFailed`, `syncTotal`).
  - **Restore from Cloud** to pull missing items from Cloud Firestore.
  - **Auto-Sync** toggle (`30`-second periodic check and automatic trigger upon network reconnection).
  - Clear locally cached synced items.

---

## Technologies Used

| Category | Technology | Verified Version | Purpose |
| :--- | :--- | :--- | :--- |
| Language | Dart | `3.13.7` (`>=3.5.0 <4.0.0`) | Core application & test language |
| Framework | Flutter (Material 3) | `3.47.9` (stable) | Cross-platform UI framework |
| State & Navigation | GetX (`get`) | `^4.6.6` (locked `4.7.3`) | Reactive state management & routing |
| Authentication | Firebase Auth (`firebase_auth`) | `^5.5.1` (locked `5.7.0`) | Email/Password auth & verification |
| Cloud Database | Cloud Firestore (`cloud_firestore`) | `^5.6.5` (locked `5.6.12`) | Per-user cloud inventory & profile storage |
| Firebase Core | `firebase_core` | `^3.12.1` (locked `3.15.2`) | Firebase SDK initialization |
| Local Storage | `shared_preferences` | `^2.3.2` (locked `2.5.6`) | Offline-first session & audit item persistence |
| Barcode Scanner | `mobile_scanner` | `^5.2.3` (locked `5.2.3`) | Camera barcode detection & torch control |
| Network Monitor | `connectivity_plus` | `^6.0.5` (locked `6.1.5`) | Online/offline connectivity detection |
| Linting & Testing | `flutter_lints` / `flutter_test` | `^5.0.0` / Flutter SDK | Static analysis & unit/widget tests |

For the complete dependency breakdown, see [docs/TECH_STACK.md](docs/TECH_STACK.md).

---

## Architecture

The project follows a layered **MVC + GetX** architecture:

```text
Views (lib/views/)  ──▶  Controllers (lib/controllers/)  ──▶  Services (lib/services/)  ──▶  Local / Cloud Storage
   UI Screens               Reactive Rx State & Logic           Firebase & Prefs APIs         SharedPreferences / Firestore
                                        ▲
                                        │
                             Models (lib/models/)
                           UserProfile & AuditItem
```

- **Models (`lib/models/`)**: Immutable/mutable domain objects (`UserProfile`, `AuditItem`) with `toJson`/`fromJson` and `toFirestore`/`fromFirestore`.
- **Views (`lib/views/`)**: Stateless/Stateful Flutter Material 3 screens observing reactive GetX observables (`Obx`). Views do not call Firebase or `SharedPreferences` directly.
- **Controllers (`lib/controllers/`)**: `AuthController` and `AuditController` manage validation, business logic, connectivity listeners, and state updates.
- **Services (`lib/services/`)**: `LocalStorageService`, `FirebaseAuthService`, and `FirestoreSyncService` isolate persistence and Firebase SDK calls.

---

## Folder Structure

```text
stocksyn pro app/
├── android/                  # Android native runner, Gradle build config, Manifest
├── ios/                      # iOS native runner & Xcode configuration
├── web/                      # Web runner entrypoint & PWA manifest
├── windows/                  # Windows desktop runner
├── macos/                    # macOS desktop runner
├── linux/                    # Linux desktop runner
├── lib/
│   ├── constants/
│   │   └── app_colors.dart
│   ├── controllers/
│   │   ├── audit_controller.dart
│   │   └── auth_controller.dart
│   ├── models/
│   │   ├── audit_item.dart
│   │   └── user_profile.dart
│   ├── services/
│   │   ├── firebase_auth_service.dart
│   │   ├── firestore_sync_service.dart
│   │   └── local_storage_service.dart
│   ├── views/
│   │   ├── auth/
│   │   │   ├── forgot_password_view.dart
│   │   │   ├── login_view.dart
│   │   │   ├── register_view.dart
│   │   │   └── verify_email_view.dart
│   │   ├── dashboard/
│   │   │   └── home_view.dart
│   │   ├── items/
│   │   │   └── items_view.dart
│   │   ├── scanner/
│   │   │   └── scanner_view.dart
│   │   └── settings/
│   │       └── sync_settings_view.dart
│   ├── widgets/
│   │   └── app_logo.dart
│   └── main.dart
├── test/
│   └── widget_test.dart
├── docs/                     # Academic report (DOCX & PDF) and technical docs
├── .firebaserc               # Firebase project alias (stocksyn-pro-audit-2026)
├── firebase.json             # Firebase Auth & Firestore config
├── firestore.rules           # Strict owner-only Firestore security rules
├── firestore.indexes.json    # Firestore index configuration
├── analysis_options.yaml     # Dart static analyzer & lint configuration
├── pubspec.yaml              # Flutter package manifest
└── pubspec.lock              # Locked dependency versions
```

---

## Installation & Environment Configuration

### Prerequisites
- Flutter SDK (`>=3.44.0`, tested with `3.47.9` stable) and Dart SDK (`>=3.5.0 <4.0.0`, tested with `3.13.7`)
- Android Studio / Android SDK (for Android builds; Java 17 compatible)
- A Firebase project with **Authentication (Email/Password)** and **Cloud Firestore** enabled

### Setup Steps
1. **Clone the repository**:
   ```bash
   git clone https://github.com/tsabdulahad123/stock_sign_pro.git
   cd stock_sign_pro
   ```
2. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```
3. **Configure Firebase locally** *(sensitive/project-specific config files are excluded from Git)*:
   - **Android**: Download your `google-services.json` from the Firebase Console (matching package `com.syncable.syncable_audit`) and place it at:
     `android/app/google-services.json`
   - **Firestore Rules**: Deploy [firestore.rules](firestore.rules) to your Firebase project:
     ```bash
     firebase deploy --only firestore:rules
     ```
   - **Web (optional)**: Replace the placeholder Firebase config in [web/index.html](web/index.html) with your real Firebase Web app keys if deploying to Web.

---

## Running & Testing

- **Run static analysis**:
  ```bash
  flutter analyze
  ```
- **Run unit and widget tests**:
  ```bash
  flutter test
  ```
- **Run the app on a connected Android device/emulator**:
  ```bash
  flutter run
  ```
- **Build an Android APK**:
  ```bash
  flutter build apk --release
  ```

---

## Documentation Deliverables

Comprehensive documentation is stored inside [`docs/`](docs/):
- [Academic & Technical Project Report (PDF)](docs/Stocksyn_Pro_Project_Report.pdf)
- [Academic & Technical Project Report (DOCX)](docs/Stocksyn_Pro_Project_Report.docx)
- [Complete File-by-File Documentation](docs/FILE_BY_FILE_DOCUMENTATION.md)
- [Complete Project File Inventory](docs/FILE_INVENTORY.md)
- [Technology Stack Documentation](docs/TECH_STACK.md)
- [GitHub Upload Summary](docs/GITHUB_UPLOAD_SUMMARY.md)

---

## Team Members & Responsibilities

| Member | Registration ID | Role & Responsibilities |
| :--- | :--- | :--- |
| **Abdul Ahad** | `FA24-BCS-230` | Group Leader & Logic Builder (GetX controllers, offline-first sync & state management) |
| **Muhammad Abubakar Saeed** | `FA24-BCS-225` | Screens Designer (Material 3 UI views, scanner/dashboard/items/settings screens, branding) |
| **Haseeb Ali** | `FA24-BCS-233` | Authentication & APK Builder (Firebase Auth integration, email verification flow, Android build setup) |

---

## Contribution Guidelines

1. Create a feature branch from `main` (e.g., `git checkout -b feature/your-feature`).
2. Follow `flutter_lints` guidelines and verify changes with `flutter analyze` and `flutter test`.
3. Never commit `google-services.json`, `GoogleService-Info.plist`, `.env` files, or signing keystores.
4. Open a pull request describing the changes and test results.

---

## License

No open-source license has been specified for this project. All rights reserved by the project authors (Academic Project — COMSATS University Islamabad, Sahiwal Campus).
