# Mobile Shop POS — Stage 1 (Flutter + Drift SQLite)

Commercial, offline-first Android POS and Inventory Management foundation built for mobile phone and accessories retailers in Pakistan (PKR currency, English LTR + Urdu RTL).

## Stage 1 Folder Structure

```text
mobile_shop_pos/
├── analysis_options.yaml
├── l10n.yaml
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── localization/locale_controller.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/pkr_formatter.dart
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── tables/
│   │   │   │   ├── core_tables.dart
│   │   │   │   ├── inventory_tables.dart
│   │   │   │   ├── transaction_tables.dart
│   │   │   │   └── operations_tables.dart
│   │   │   └── daos/
│   │   │       ├── product_dao.dart
│   │   │       ├── dashboard_dao.dart
│   │   │       └── settings_dao.dart
│   │   └── repositories/
│   │       ├── product_repository.dart
│   │       └── dashboard_repository.dart
│   ├── features/
│   │   ├── navigation/app_shell.dart
│   │   ├── dashboard/dashboard_screen.dart
│   │   ├── products/product_list_screen.dart
│   │   ├── products/add_edit_product_screen.dart
│   │   ├── categories/categories_screen.dart
│   │   └── settings/settings_screen.dart
│   └── l10n/
│       ├── app_en.arb
│       └── app_ur.arb
└── test/
    └── product_repository_test.dart
```

## Running on an Android Device

1. Ensure Flutter SDK (>= 3.24) and Android platform platforms/USB debugging are installed:
   ```bash
   flutter doctor
   ```
2. Navigate into the Flutter project directory and create Android platform scaffolding if not yet generated:
   ```bash
   cd mobile_shop_pos
   flutter create . --platforms=android --org com.mobileshoppos
   ```
3. Install Dart & Flutter dependencies:
   ```bash
   flutter pub get
   ```
4. Generate localization files (`lib/l10n/generated/app_localizations.dart`) and Drift SQLite code (`*.g.dart`):
   ```bash
   flutter gen-l10n
   dart run build_runner build --delete-conflicting-outputs
   ```
5. Run static analysis and database unit tests:
   ```bash
   flutter analyze
   flutter test
   ```
6. Connect an Android phone (USB Debugging enabled) or launch an Android Emulator and run:
   ```bash
   flutter run
   ```
