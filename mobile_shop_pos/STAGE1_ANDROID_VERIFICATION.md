# ClinixOne Mobile — Stage 1 Windows Flutter & Android Verification Checklist

Target Commercial Brand: **ClinixOne Mobile**
Stage 1 Baseline Directory: `mobile_shop_pos/`

Complete every step below in **Windows PowerShell** or **Command Prompt** inside `mobile_shop_pos` before proceeding to Stage 2.

---

## 1. Flutter SDK & Android SDK Configuration (Windows)
- Confirm Flutter SDK (`>= 3.24.0`), Android SDK Platform, Android SDK Build-Tools, and Android licenses are healthy:
  ```powershell
  flutter --version
  flutter doctor -v
  ```
- Accept any pending Android SDK licenses if prompted:
  ```powershell
  flutter doctor --android-licenses
  ```
- Generate the Android platform directory (`android/`) while preserving `pubspec.yaml` and `lib/`:
  ```powershell
  cd mobile_shop_pos
  flutter create . --platforms=android --org com.clinixone
  ```
- Verify `android/app/src/main/AndroidManifest.xml` has `android:label="ClinixOne Mobile"` (or update it before building the APK).

## 2. Dependency Installation
- Fetch all Dart/Flutter dependencies offline-capable from `pubspec.yaml`:
  ```powershell
  flutter pub get
  ```
- Expected result: `Got dependencies!` with zero version solver errors.

## 3. Drift Code Generation
- Generate `app_database.g.dart`, `product_dao.g.dart`, `dashboard_dao.g.dart`, and `settings_dao.g.dart`:
  ```powershell
  dart run build_runner build --delete-conflicting-outputs
  ```
- Expected result: `Succeeded after ... with ... outputs` and zero generator warnings/errors.

## 4. Localization Generation (English LTR + Urdu RTL)
- Generate `lib/l10n/generated/app_localizations.dart` from `app_en.arb` and `app_ur.arb`:
  ```powershell
  flutter gen-l10n
  ```
- Expected result: `lib/l10n/generated/app_localizations.dart`, `app_localizations_en.dart`, and `app_localizations_ur.dart` created cleanly.

## 5. Flutter Static Analysis
- Run Dart/Flutter analyzer against `analysis_options.yaml`:
  ```powershell
  flutter analyze
  ```
- Expected result: `No issues found!`

## 6. Unit Tests (In-Memory Drift SQLite)
- Run Stage 1 repository & database tests:
  ```powershell
  flutter test
  ```
- Verify all 3 test cases pass:
  - Unique Shop ID initialization and default Pakistani mobile shop categories.
  - Mobile phone creation with 15-digit IMEI and dashboard stock valuation calculation.
  - Accessory creation and low-stock threshold detection.

## 7. Debug APK Compilation
- Build an installable Android Debug APK to verify Gradle, Kotlin/Java, and `sqlite3_flutter_libs` native `.so` bundling:
  ```powershell
  flutter build apk --debug
  ```
- Expected output artifact: `build\app\outputs\flutter-apk\app-debug.apk`.

## 8. Installation & Testing on a Physical Android Device
- Enable **Developer Options** and **USB Debugging** on the Android phone and connect via USB.
- Confirm ADB detects the device:
  ```powershell
  flutter devices
  ```
- Install and launch the debug build on the physical phone:
  ```powershell
  flutter run
  ```
  *(Or install the compiled APK directly with `flutter install`.)*
- Disconnect USB cable or turn on **Airplane Mode** to verify 100% offline operation.

## 9. SQLite Persistence After Closing & Reopening the App
- Add at least 1 Mobile Phone, 1 Accessory, and 1 new Category, and switch Shop Name in **Settings**.
- Switch language to **اردو (Urdu RTL)** and verify the entire layout flips cleanly to RTL with readable Urdu text.
- Force-close the app from Android Recent Apps (swipe away), wait 3 seconds, and reopen **ClinixOne Mobile**.
- Confirm:
  - All added products, IMEIs, categories, updated shop profile, and selected language (`en` or `ur`) remain intact.
  - The **Unique Shop ID** in Settings remains identical across restarts.

## 10. Product Creation, Editing, Searching & IMEI Validation
- **Phone Creation & IMEI Validation**:
  - Attempt to save a phone with fewer than 15 digits in IMEI 1 -> verify inline validation blocks saving.
  - Save a phone with a valid 15-digit IMEI 1 -> verify Dashboard **Total Products** and **Total Stock Value (PKR)** update immediately.
  - Attempt to register a second phone with the exact same IMEI 1 -> verify duplicate IMEI is rejected cleanly without crashing.
- **Accessory Creation & Optional IMEI**:
  - Create an accessory with Quantity `2` and Min Stock `5` -> verify it appears under **Low-Stock Products** on the Dashboard.
  - Verify the **Track Serial / IMEI (Optional)** toggle works without forcing IMEI entry when disabled.
- **Editing & Archiving**:
  - Open an existing product, update its Selling Price (PKR) or Quantity, save, and verify the updated PKR total on the list and Dashboard.
- **Search & Filter**:
  - Search by Model, Brand, SKU, Barcode, and full/partial 15-digit IMEI 1.
  - Verify segmented filters (**All**, **Mobile Phones**, **Accessories**, **Low Stock**) return accurate results.
