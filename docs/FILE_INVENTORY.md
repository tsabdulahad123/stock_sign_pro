# Complete Project File Inventory — Stocksyn Pro (`syncable_audit`)

This inventory separates tracked application source files, tests, documentation, configuration files, and platform runner files from excluded local backups, caches, dependencies, and build artifacts.

---

## 1. Application Source Files (`lib/` — 17 Dart files)

| File Name | Relative Path | Type | Role |
| :--- | :--- | :--- | :--- |
| `main.dart` | `lib/main.dart` | `.dart` | Application entrypoint & GetX dependency bootstrap |
| `app_colors.dart` | `lib/constants/app_colors.dart` | `.dart` | Brand and semantic UI color constants |
| `audit_item.dart` | `lib/models/audit_item.dart` | `.dart` | Inventory audit item data model (JSON & Firestore) |
| `user_profile.dart` | `lib/models/user_profile.dart` | `.dart` | Authenticated user profile model (JSON & Firestore) |
| `local_storage_service.dart` | `lib/services/local_storage_service.dart` | `.dart` | `SharedPreferences` persistence for session, items, and settings |
| `firebase_auth_service.dart` | `lib/services/firebase_auth_service.dart` | `.dart` | Firebase Auth wrapper & user profile Firestore initialization |
| `firestore_sync_service.dart` | `lib/services/firestore_sync_service.dart` | `.dart` | Cloud Firestore CRUD sync service (`users/{uid}/audit_items`) |
| `auth_controller.dart` | `lib/controllers/auth_controller.dart` | `.dart` | Reactive GetX authentication & session controller |
| `audit_controller.dart` | `lib/controllers/audit_controller.dart` | `.dart` | Reactive GetX scanning, filtering, connectivity & sync controller |
| `login_view.dart` | `lib/views/auth/login_view.dart` | `.dart` | Sign-in screen |
| `register_view.dart` | `lib/views/auth/register_view.dart` | `.dart` | Account registration screen |
| `verify_email_view.dart` | `lib/views/auth/verify_email_view.dart` | `.dart` | Email verification gate screen |
| `forgot_password_view.dart` | `lib/views/auth/forgot_password_view.dart` | `.dart` | Password reset request screen |
| `home_view.dart` | `lib/views/dashboard/home_view.dart` | `.dart` | Main dashboard with connectivity badge & scan statistics |
| `scanner_view.dart` | `lib/views/scanner/scanner_view.dart` | `.dart` | Live camera barcode scanner & manual SKU entry screen |
| `items_view.dart` | `lib/views/items/items_view.dart` | `.dart` | Searchable, filterable scanned items list with edit/delete |
| `sync_settings_view.dart` | `lib/views/settings/sync_settings_view.dart` | `.dart` | Profile summary, manual/auto Cloud Firestore sync & restore |
| `app_logo.dart` | `lib/widgets/app_logo.dart` | `.dart` | Custom vector-style `AppLogo` widget |

*(Note: Total Dart files in `lib/` = 18 files.)*

---

## 2. Automated Test Files (`test/` — 1 Dart file)

| File Name | Relative Path | Type | Role |
| :--- | :--- | :--- | :--- |
| `widget_test.dart` | `test/widget_test.dart` | `.dart` | Unit & widget tests (9 test cases covering models, storage, controllers, and auth views) |

---

## 3. Project Configuration, Firebase & Documentation Files

| File Name | Relative Path | Type | Role |
| :--- | :--- | :--- | :--- |
| `pubspec.yaml` | `pubspec.yaml` | `.yaml` | Flutter package manifest and SDK constraints |
| `pubspec.lock` | `pubspec.lock` | `.lock` | Exact locked dependency graph |
| `analysis_options.yaml` | `analysis_options.yaml` | `.yaml` | Dart static analyzer & `flutter_lints` configuration |
| `.gitignore` | `.gitignore` | config | Git exclusion rules for secrets, caches, builds, and local backups |
| `.metadata` | `.metadata` | config | Flutter project channel/revision metadata |
| `.firebaserc` | `.firebaserc` | JSON | Firebase CLI default project alias (`stocksyn-pro-audit-2026`) |
| `firebase.json` | `firebase.json` | JSON | Firebase Auth provider & Firestore rules/indexes mapping |
| `firestore.rules` | `firestore.rules` | `.rules` | Cloud Firestore security rules (owner-only & schema validation) |
| `firestore.indexes.json` | `firestore.indexes.json` | JSON | Cloud Firestore composite index definitions (empty) |
| `README.md` | `README.md` | `.md` | GitHub repository overview, setup, and usage guide |
| `Stocksyn_Pro_Project_Report.docx` | `docs/Stocksyn_Pro_Project_Report.docx` | `.docx` | Comprehensive academic & technical project report |
| `Stocksyn_Pro_Project_Report.pdf` | `docs/Stocksyn_Pro_Project_Report.pdf` | `.pdf` | PDF edition of the academic & technical project report |
| `FILE_BY_FILE_DOCUMENTATION.md` | `docs/FILE_BY_FILE_DOCUMENTATION.md` | `.md` | Detailed file-by-file architectural documentation |
| `FILE_INVENTORY.md` | `docs/FILE_INVENTORY.md` | `.md` | Complete project file inventory |
| `TECH_STACK.md` | `docs/TECH_STACK.md` | `.md` | Verified technology stack & dependency matrix |
| `GITHUB_UPLOAD_SUMMARY.md` | `docs/GITHUB_UPLOAD_SUMMARY.md` | `.md` | Final GitHub upload & verification report |

---

## 4. Platform Runner & Resource Files (Tracked)

### Android (`android/`)
- `android/.gitignore`
- `android/build.gradle.kts`, `android/settings.gradle.kts`, `android/gradle.properties`, `android/gradle/wrapper/gradle-wrapper.properties`
- `android/app/build.gradle.kts`
- `android/app/src/main/AndroidManifest.xml`, `android/app/src/debug/AndroidManifest.xml`, `android/app/src/profile/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/syncable/syncable_audit/MainActivity.kt`
- `android/app/src/main/res/drawable/launch_background.xml`, `android/app/src/main/res/drawable-v21/launch_background.xml`
- `android/app/src/main/res/values/styles.xml`, `android/app/src/main/res/values-night/styles.xml`
- `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`

### iOS (`ios/`)
- `ios/.gitignore`
- `ios/Flutter/AppFrameworkInfo.plist`, `Debug.xcconfig`, `Release.xcconfig`
- `ios/Runner/AppDelegate.swift`, `SceneDelegate.swift`, `Info.plist`, `Runner-Bridging-Header.h`
- `ios/Runner/Base.lproj/{LaunchScreen.storyboard,Main.storyboard}`
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/*` (15 icon PNGs + `Contents.json`)
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/*` (3 PNGs + `Contents.json` + `README.md`)
- `ios/Runner.xcodeproj/*`, `ios/Runner.xcworkspace/*`, `ios/RunnerTests/RunnerTests.swift`

### Web (`web/`), Windows (`windows/`), macOS (`macos/`), Linux (`linux/`)
- `web/`: `index.html`, `manifest.json`, `favicon.png`, `icons/Icon-{192,512}.png`, `icons/Icon-maskable-{192,512}.png`
- `windows/`: `.gitignore`, `CMakeLists.txt`, `flutter/CMakeLists.txt`, `flutter/generated_plugins.cmake`, `flutter/generated_plugin_registrant.{cc,h}`, `runner/` (`CMakeLists.txt`, `main.cpp`, `flutter_window.{cpp,h}`, `win32_window.{cpp,h}`, `utils.{cpp,h}`, `resource.h`, `Runner.rc`, `runner.exe.manifest`, `resources/app_icon.ico`)
- `macos/`: `.gitignore`, `Flutter/{Flutter-Debug.xcconfig,Flutter-Release.xcconfig,GeneratedPluginRegistrant.swift}`, `Runner/` (`AppDelegate.swift`, `MainFlutterWindow.swift`, `Info.plist`, `DebugProfile.entitlements`, `Release.entitlements`, `Base.lproj/MainMenu.xib`, `Configs/*`, `Assets.xcassets/AppIcon.appiconset/*`), `Runner.xcodeproj/*`, `Runner.xcworkspace/*`, `RunnerTests/RunnerTests.swift`
- `linux/`: `.gitignore`, `CMakeLists.txt`, `flutter/CMakeLists.txt`, `flutter/generated_plugins.cmake`, `flutter/generated_plugin_registrant.{cc,h}`, `runner/` (`CMakeLists.txt`, `main.cc`, `my_application.{cc,h}`)

---

## 5. Excluded Files, Generated Artifacts, Dependencies & Local Archives (`.gitignore`)

These items remain safely on the local disk and are **excluded from GitHub**:

| Item / Pattern | Category | Reason Excluded |
| :--- | :--- | :--- |
| `android/app/google-services.json` | Firebase Config | Excluded per repository owner preference / security hygiene |
| `ios/Runner/GoogleService-Info.plist`, `macos/Runner/GoogleService-Info.plist`, `.env*` | Secrets / Config | Credential & environment secret protection |
| `New folder (2).zip` (~1.22 GB), `last.zip` (~32.4 MB), `lib.zip`, `New folder.zip`, `syncable_audit.zip` (`*.zip`) | Backup Archives | Oversized/redundant local backups (`New folder (2).zip` exceeds GitHub's 100 MB limit) |
| `travelnest/` | Unrelated Subproject | Separate React + Vite project and its `node_modules/` not part of Stocksyn Pro |
| `syncable_audit/` | Leftover Build Folder | Contains nested `build/app/intermediates/` artifacts |
| `ppt_data.txt` | Draft Notes | Superseded local presentation text draft |
| `.dart_tool/`, `.flutter-plugins-dependencies`, `.pub-cache/`, `.pub/` | Dart/Flutter Caches | Machine-generated package resolution caches |
| `/build/`, `/android/build/`, `/android/.gradle/`, `**/.kotlin/`, `/android/captures/`, `/android/local.properties` | Build Artifacts & SDK Paths | Compiled outputs and machine-specific Android SDK paths |
| `android/gradle/wrapper/gradle-wrapper.jar`, `android/gradlew*`, `GeneratedPluginRegistrant.*`, `ios/Flutter/ephemeral/`, `macos/Flutter/ephemeral/` | Generated Runner Files | Regenerated automatically by `flutter pub get` / Flutter build tools |
| `.idea/`, `*.iml` (`syncable_audit.iml`, `android/syncable_audit_android.iml`) | IDE Metadata | Local Android Studio / IntelliJ workspace files |
| `tool/` | Empty Directory | Contains no files (Git does not track empty directories) |
