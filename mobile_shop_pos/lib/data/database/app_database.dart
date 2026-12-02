import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'daos/dashboard_dao.dart';
import 'daos/product_dao.dart';
import 'daos/settings_dao.dart';
import 'tables/core_tables.dart';
import 'tables/inventory_tables.dart';
import 'tables/operations_tables.dart';
import 'tables/transaction_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Shops,
    Users,
    Categories,
    Products,
    Imeis,
    Customers,
    Suppliers,
    Sales,
    SaleItems,
    Purchases,
    PurchaseItems,
    Payments,
    Expenses,
    StockMovements,
    AuditLogs,
    ApplicationSettings,
  ],
  daos: [
    ProductDao,
    DashboardDao,
    SettingsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_products_shop_active '
            'ON products (shop_id, is_active, product_type);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_imeis_shop_status '
            'ON imeis (shop_id, product_id, status);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_sales_shop_date '
            'ON sales (shop_id, sold_at, status);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_stock_movements_shop_prod '
            'ON stock_movements (shop_id, product_id, created_at);',
          );
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Reserved for staged migrations in future releases.
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  /// Initializes the local shop installation on first launch inside a single
  /// transaction and returns the active unique shop ID.
  Future<String> ensureInitialized() async {
    return transaction(() async {
      final existingShops = await select(shops).get();
      if (existingShops.isNotEmpty) {
        return existingShops.first.id;
      }

      final newShopId = const Uuid().v4();

      await into(shops).insert(
        ShopsCompanion.insert(
          id: newShopId,
          name: 'Al-Madina Mobile Center',
          ownerName: const Value('Muhammad Bilal'),
          phone: const Value('0300-0000000'),
          address: const Value('Main Mobile Market, Hall Road, Lahore'),
          currencyCode: const Value('PKR'),
        ),
      );

      await into(users).insert(
        UsersCompanion.insert(
          shopId: newShopId,
          fullName: 'Muhammad Bilal',
          username: 'owner',
          pinHash: '0000',
          role: const Value('owner'),
        ),
      );

      final defaultCategories = <CategoriesCompanion>[
        CategoriesCompanion.insert(
          shopId: newShopId,
          name: 'Smartphones',
          nameUr: const Value('اسمارٹ فونز'),
          typeHint: const Value('phone'),
          sortOrder: const Value(1),
        ),
        CategoriesCompanion.insert(
          shopId: newShopId,
          name: 'Chargers & Cables',
          nameUr: const Value('چارجرز اور کیبلز'),
          typeHint: const Value('accessory'),
          sortOrder: const Value(2),
        ),
        CategoriesCompanion.insert(
          shopId: newShopId,
          name: 'Handsfree & Earbuds',
          nameUr: const Value('ہینڈز فری اور ایئربڈز'),
          typeHint: const Value('accessory'),
          sortOrder: const Value(3),
        ),
        CategoriesCompanion.insert(
          shopId: newShopId,
          name: 'Cases & Protectors',
          nameUr: const Value('کیس اور پروٹیکٹرز'),
          typeHint: const Value('accessory'),
          sortOrder: const Value(4),
        ),
        CategoriesCompanion.insert(
          shopId: newShopId,
          name: 'Power Banks',
          nameUr: const Value('پاور بینکس'),
          typeHint: const Value('accessory'),
          sortOrder: const Value(5),
        ),
      ];

      await batch((Batch b) {
        b.insertAll(categories, defaultCategories);
        b.insertAll(applicationSettings, [
          ApplicationSettingsCompanion.insert(
            shopId: newShopId,
            settingKey: 'locale',
            settingValue: 'en',
          ),
          ApplicationSettingsCompanion.insert(
            shopId: newShopId,
            settingKey: 'active_shop_id',
            settingValue: newShopId,
          ),
        ]);
      });

      await into(auditLogs).insert(
        AuditLogsCompanion.insert(
          shopId: newShopId,
          action: 'shop_initialized',
          entityTable: 'shops',
          entityId: newShopId,
          summary: 'Commercial installation initialized with unique shop identity.',
        ),
      );

      return newShopId;
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'mobile_shop_pos.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
