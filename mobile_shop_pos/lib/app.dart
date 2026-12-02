import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/localization/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'features/navigation/app_shell.dart';
import 'l10n/generated/app_localizations.dart';

class MobileShopPosApp extends StatelessWidget {
  const MobileShopPosApp({
    super.key,
    required this.db,
    required this.shopId,
    required this.localeController,
  });

  final AppDatabase db;
  final String shopId;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: localeController,
      builder: (context, locale, _) {
        final isUrdu = locale.languageCode == 'ur';
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          locale: locale,
          supportedLocales: const <Locale>[
            Locale('en'),
            Locale('ur'),
          ],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light(isUrdu: isUrdu),
          home: AppShell(
            db: db,
            shopId: shopId,
            localeController: localeController,
          ),
        );
      },
    );
  }
}
