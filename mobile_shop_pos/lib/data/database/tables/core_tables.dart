import 'package:drift/drift.dart';

class Shops extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get ownerName => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get currencyCode => text().withDefault(const Constant('PKR'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get shopId => text().references(Shops, #id)();
  TextColumn get fullName => text().withLength(min: 1, max: 100)();
  TextColumn get username => text().withLength(min: 2, max: 50)();
  TextColumn get pinHash => text()();
  TextColumn get role => text().withDefault(const Constant('owner'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {shopId, username},
      ];
}
