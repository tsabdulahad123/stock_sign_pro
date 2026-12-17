# Technology Stack Documentation — Stocksyn Pro (`syncable_audit`)

Every technology and version listed below was verified directly against `pubspec.yaml`, `pubspec.lock`, `android/settings.gradle.kts`, `android/app/build.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties`, `firestore.rules`, and `flutter --version` output.

## Core Stack Summary

| Category | Technology | Verified Version | Purpose |
| :--- | :--- | :--- | :--- |
| Language | Dart | `3.13.7` (`pubspec.yaml`: `>=3.5.0 <4.0.0`, `pubspec.lock`: `>=3.13.0 <4.0.0`) | Application logic, models, controllers, services, UI views, and tests |
| Language (Android Host) | Kotlin | `2.2.20` (`org.jetbrains.kotlin.android` in `android/settings.gradle.kts`, JVM 17) | Android `MainActivity` host wrapper |
| Language (Apple Host) | Swift | Xcode runner (`AppDelegate.swift`, `SceneDelegate.swift`) | iOS/macOS Flutter engine bootstrap |
| Language (Desktop Host) | C++ / CMake | Windows & Linux Flutter runners | Native desktop window embedding |
| Framework | Flutter | `3.47.9` (stable, `pubspec.lock`: `>=3.44.0`, Material 3 enabled) | Cross-platform mobile UI framework |
| State & Routing | GetX (`get`) | `^4.6.6` (locked `4.7.3`) | Reactive state (`Rx`, `Obx`), dependency injection (`Get.put`, `Get.find`), and navigation |
| Backend / Auth | Firebase Authentication (`firebase_auth`) | `^5.5.1` (locked `5.7.0`) | Email/password registration, sign-in, email verification, password reset, and sign-out |
| Database (Cloud) | Cloud Firestore (`cloud_firestore`) | `^5.6.5` (locked `5.6.12`) | Per-user cloud storage (`users/{uid}` and `users/{uid}/audit_items/{itemId}`) |
| Database / Storage (Local) | SharedPreferences (`shared_preferences`) | `^2.3.2` (locked `2.5.6`) | Offline-first local persistence of user session, audit items, and auto-sync toggle |
| Firebase SDK Core | `firebase_core` | `^3.12.1` (locked `3.15.2`) | Native Firebase initialization (`Firebase.initializeApp()`) |
| Security Rules | Firestore Security Rules | `rules_version = '2'` (`firestore.rules`) | Owner-only authentication, schema validation, and immutability enforcement |
| Library (Hardware/Camera) | `mobile_scanner` | `^5.2.3` (locked `5.2.3`) | Live camera barcode detection and torch (flashlight) control |
| Library (Network) | `connectivity_plus` | `^6.0.5` (locked `6.1.5`) | Real-time network interface monitoring (`ONLINE` / `OFFLINE` status and auto-sync trigger) |
| Dev Library (Linting) | `flutter_lints` | `^5.0.0` (locked `5.0.0`, transitive `lints` `5.1.1`) | Recommended Dart & Flutter static analysis lint rules |
| Dev Library (Testing) | `flutter_test` | Flutter SDK (`test_api` `0.7.12`) | Unit tests (`test()`) and widget tests (`testWidgets()`) |
| Dev Library (Imaging) | `image` | `^4.3.0` (locked `4.13.1`) | Dev dependency declared in `pubspec.yaml` |
| Build Tool (Android) | Android Gradle Plugin (AGP) | `8.11.1` | Android APK/AAB compilation and resource packaging |
| Build Tool (Gradle) | Gradle Wrapper | `9.1.0` (`gradle-9.1.0-bin.zip`) | Android build automation (Java 17 target) |
| Build Plugin (Firebase) | Google Services Gradle Plugin | `4.4.2` (`com.google.gms.google-services`) | Reads `android/app/google-services.json` into Android resources |
| DevTools | Flutter DevTools | `2.60.0` | Profiling, widget inspection, and debugging |

## Direct vs. Key Platform Dependencies (from `pubspec.lock`)

- **Direct `dependencies` (`pubspec.yaml`)**: `flutter` (SDK), `get` (`4.7.3`), `firebase_core` (`3.15.2`), `firebase_auth` (`5.7.0`), `cloud_firestore` (`5.6.12`), `mobile_scanner` (`5.2.3`), `shared_preferences` (`2.5.6`), `connectivity_plus` (`6.1.5`).
- **Direct `dev_dependencies` (`pubspec.yaml`)**: `flutter_test` (SDK), `flutter_lints` (`5.0.0`), `image` (`4.13.1`).
- **Platform Adapter Packages (transitive in `pubspec.lock`)**:
  - `cloud_firestore_platform_interface` (`6.6.12`), `cloud_firestore_web` (`4.4.12`)
  - `firebase_auth_platform_interface` (`7.7.3`), `firebase_auth_web` (`5.15.3`)
  - `firebase_core_platform_interface` (`6.0.3`), `firebase_core_web` (`2.24.1`)
  - `shared_preferences_android` (`2.5.4`), `shared_preferences_foundation` (`2.5.7`), `shared_preferences_linux` (`2.4.1`), `shared_preferences_web` (`2.4.3`), `shared_preferences_windows` (`2.4.1`)
  - `connectivity_plus_platform_interface` (`2.1.0`)
  - `jni` (`1.1.2`), `jni_util` (`1.0.0`), `dbus` (`0.7.15`), `web` (`1.1.2`), `xml` (`7.0.1`)
