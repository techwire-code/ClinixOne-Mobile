import 'package:drift/drift.dart';
import 'core_tables.dart';
import 'inventory_tables.dart';

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get cnic => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  IntColumn get outstandingBalancePkr => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Suppliers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get companyName => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  IntColumn get outstandingBalancePkr => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get invoiceNumber => text()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  IntColumn get cashierUserId => integer().nullable().references(Users, #id)();
  IntColumn get subtotalPkr => integer().withDefault(const Constant(0))();
  IntColumn get discountPkr => integer().withDefault(const Constant(0))();
  IntColumn get totalPkr => integer().withDefault(const Constant(0))();
  IntColumn get paidPkr => integer().withDefault(const Constant(0))();
  IntColumn get duePkr => integer().withDefault(const Constant(0))();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();

  /// 'completed', 'partial', 'credit', 'cancelled', 'reversed'
  TextColumn get status => text().withDefault(const Constant('completed'))();
  IntColumn get reversedSaleId => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get soldAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {shopId, invoiceNumber},
      ];
}

class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get imeiId => integer().nullable().references(Imeis, #id)();
  TextColumn get productTitleSnapshot => text()();
  IntColumn get quantity => integer()();
  IntColumn get unitCostPkr => integer()();
  IntColumn get unitPricePkr => integer()();
  IntColumn get discountPkr => integer().withDefault(const Constant(0))();
  IntColumn get lineTotalPkr => integer()();
}

class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get billNumber => text()();
  IntColumn get supplierId => integer().references(Suppliers, #id)();
  IntColumn get userId => integer().nullable().references(Users, #id)();
  IntColumn get totalPkr => integer().withDefault(const Constant(0))();
  IntColumn get paidPkr => integer().withDefault(const Constant(0))();
  IntColumn get duePkr => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('completed'))();
  DateTimeColumn get purchasedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {shopId, billNumber},
      ];
}

class PurchaseItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  IntColumn get purchaseId => integer().references(Purchases, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get quantity => integer()();
  IntColumn get unitCostPkr => integer()();
  IntColumn get lineTotalPkr => integer()();
}
