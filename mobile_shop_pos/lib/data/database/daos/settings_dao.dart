import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/core_tables.dart';
import '../tables/operations_tables.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [Shops, ApplicationSettings, AuditLogs])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Stream<Shop> watchShop(String shopId) {
    return (select(shops)..where((s) => s.id.equals(shopId))).watchSingle();
  }

  Future<String> getLocaleCode(String shopId) async {
    final row = await (select(applicationSettings)
          ..where((s) =>
              s.shopId.equals(shopId) & s.settingKey.equals('locale')))
        .getSingleOrNull();
    return row?.settingValue ?? 'en';
  }

  Future<void> saveLocaleCode(String shopId, String localeCode) async {
    await transaction(() async {
      final existing = await (select(applicationSettings)
            ..where((s) =>
                s.shopId.equals(shopId) & s.settingKey.equals('locale')))
          .getSingleOrNull();
      if (existing == null) {
        await into(applicationSettings).insert(
          ApplicationSettingsCompanion.insert(
            shopId: shopId,
            settingKey: 'locale',
            settingValue: localeCode,
            updatedAt: Value(DateTime.now()),
          ),
        );
      } else {
        await (update(applicationSettings)
              ..where((s) => s.id.equals(existing.id)))
            .write(
          ApplicationSettingsCompanion(
            settingValue: Value(localeCode),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  Future<void> updateShopProfile({
    required String shopId,
    required String name,
    required String ownerName,
    required String phone,
    required String address,
  }) async {
    await transaction(() async {
      await (update(shops)..where((s) => s.id.equals(shopId))).write(
        ShopsCompanion(
          name: Value(name.trim()),
          ownerName: Value(ownerName.trim()),
          phone: Value(phone.trim()),
          address: Value(address.trim()),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await into(auditLogs).insert(
        AuditLogsCompanion.insert(
          shopId: shopId,
          action: 'shop_updated',
          entityTable: 'shops',
          entityId: shopId,
          summary: 'Updated shop profile for "$name".',
        ),
      );
    });
  }
}
