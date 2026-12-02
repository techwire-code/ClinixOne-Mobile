import 'package:flutter/material.dart';

import 'app.dart';
import 'core/localization/locale_controller.dart';
import 'data/database/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase();
  final shopId = await db.ensureInitialized();
  final initialLocaleCode = await db.settingsDao.getLocaleCode(shopId);
  final localeController = LocaleController(
    db,
    shopId,
    Locale(initialLocaleCode),
  );

  runApp(
    MobileShopPosApp(
      db: db,
      shopId: shopId,
      localeController: localeController,
    ),
  );
}
