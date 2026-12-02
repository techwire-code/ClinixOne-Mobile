import 'package:drift/drift.dart';
import 'core_tables.dart';
import 'inventory_tables.dart';
import 'transaction_tables.dart';

class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();

  /// 'customer_receipt', 'supplier_payment', 'sale_refund'
  TextColumn get direction => text()();
  TextColumn get partyType => text()();
  IntColumn get partyId => integer()();
  IntColumn get saleId => integer().nullable().references(Sales, #id)();
  IntColumn get purchaseId => integer().nullable().references(Purchases, #id)();
  IntColumn get amountPkr => integer()();

  /// 'cash', 'bank_transfer', 'easypaisa', 'jazzcash'
  TextColumn get method => text()();
  TextColumn get referenceNo => text().withDefault(const Constant(''))();
  IntColumn get userId => integer().nullable().references(Users, #id)();
  BoolColumn get isReversed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get paidAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get title => text().withLength(min: 1, max: 140)();
  TextColumn get category => text().withDefault(const Constant('general'))();
  IntColumn get amountPkr => integer()();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
  IntColumn get userId => integer().nullable().references(Users, #id)();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isReversed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get expenseDate => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get imeiId => integer().nullable().references(Imeis, #id)();

  /// 'opening_stock', 'purchase_in', 'sale_out', 'sale_reversal_in', 'adjustment_in', 'adjustment_out'
  TextColumn get movementType => text()();
  IntColumn get quantityDelta => integer()();
  TextColumn get referenceTable => text().withDefault(const Constant(''))();
  IntColumn get referenceId => integer().nullable()();
  IntColumn get userId => integer().nullable().references(Users, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class AuditLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  IntColumn get userId => integer().nullable().references(Users, #id)();
  TextColumn get action => text()();
  TextColumn get entityTable => text()();
  TextColumn get entityId => text()();
  TextColumn get summary => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ApplicationSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {shopId, settingKey},
      ];
}
