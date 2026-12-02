import 'package:drift/drift.dart';
import 'core_tables.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get nameUr => text().withDefault(const Constant(''))();
  TextColumn get typeHint => text().withDefault(const Constant('both'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {shopId, name},
      ];
}

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  IntColumn get categoryId => integer().references(Categories, #id)();

  /// 'phone' or 'accessory'
  TextColumn get productType => text()();

  /// Display title: e.g. "Samsung Galaxy A55" for phones or "Anker 20W Charger" for accessories
  TextColumn get name => text().withLength(min: 1, max: 150)();
  TextColumn get brand => text().withDefault(const Constant(''))();
  TextColumn get model => text().withDefault(const Constant(''))();

  // Phone-specific specifications
  TextColumn get ram => text().withDefault(const Constant(''))();
  TextColumn get storage => text().withDefault(const Constant(''))();
  TextColumn get color => text().withDefault(const Constant(''))();
  TextColumn get ptaStatus => text().withDefault(const Constant('pta_approved'))();
  TextColumn get condition => text().withDefault(const Constant('new'))();
  TextColumn get warranty => text().withDefault(const Constant(''))();

  // Accessory / catalog codes
  TextColumn get sku => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().withDefault(const Constant(''))();

  // Pricing stored in whole PKR rupees
  IntColumn get purchasePricePkr => integer().withDefault(const Constant(0))();
  IntColumn get sellingPricePkr => integer().withDefault(const Constant(0))();

  // Stock control (for accessories, or cached count for quick queries)
  IntColumn get stockQuantity => integer().withDefault(const Constant(0))();
  IntColumn get minStockLevel => integer().withDefault(const Constant(3))();
  BoolColumn get trackImei => boolean().withDefault(const Constant(false))();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Imeis extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get imei1 => text().withLength(min: 15, max: 20)();
  TextColumn get imei2 => text().nullable()();

  /// 'in_stock', 'sold', 'returned', 'damaged'
  TextColumn get status => text().withDefault(const Constant('in_stock'))();
  IntColumn get purchasePricePkr => integer().withDefault(const Constant(0))();
  IntColumn get sellingPricePkr => integer().withDefault(const Constant(0))();
  IntColumn get purchaseItemId => integer().nullable()();
  IntColumn get saleItemId => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {shopId, imei1},
      ];
}
