import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';

class LocaleController extends ValueNotifier<Locale> {
  LocaleController(this._db, this._shopId, Locale initialLocale)
      : super(initialLocale);

  final AppDatabase _db;
  final String _shopId;

  bool get isUrdu => value.languageCode == 'ur';

  Future<void> setLocale(String languageCode) async {
    if (value.languageCode == languageCode) return;
    value = Locale(languageCode);
    await _db.settingsDao.saveLocaleCode(_shopId, languageCode);
  }
}
