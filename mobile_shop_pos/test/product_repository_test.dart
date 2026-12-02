import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_shop_pos/data/database/app_database.dart';
import 'package:mobile_shop_pos/data/repositories/dashboard_repository.dart';
import 'package:mobile_shop_pos/data/repositories/product_repository.dart';

void main() {
  late AppDatabase db;
  late String shopId;
  late ProductRepository productRepo;
  late DashboardRepository dashboardRepo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    shopId = await db.ensureInitialized();
    productRepo = ProductRepository(db, shopId);
    dashboardRepo = DashboardRepository(db, shopId);
  });

  tearDown(() async {
    await db.close();
  });

  test('initializes unique shop and default categories', () async {
    final categories = await productRepo.watchCategories().first;
    expect(shopId, isNotEmpty);
    expect(categories.length, greaterThanOrEqualTo(5));
  });

  test('saves mobile phone with IMEI and updates dashboard valuation', () async {
    final categories = await productRepo.watchCategories().first;
    final phoneCategory = categories.firstWhere((c) => c.typeHint == 'phone');

    await productRepo.savePhone(
      categoryId: phoneCategory.id,
      brand: 'Samsung',
      model: 'Galaxy A55 5G',
      ram: '8 GB',
      storage: '256 GB',
      color: 'Awesome Navy',
      ptaStatus: 'pta_approved',
      condition: 'new',
      warranty: '12 Months Official',
      purchasePricePkr: 118000,
      sellingPricePkr: 129000,
      imei1: '356938035643809',
    );

    final products = await productRepo.watchProducts().first;
    expect(products.length, 1);
    expect(products.first.imeis.first.imei1, '356938035643809');
    expect(products.first.inStockCount, 1);

    final summary = await dashboardRepo.watchSummary().first;
    expect(summary.totalProducts, 1);
    expect(summary.totalStockValuePkr, 118000);
  });

  test('saves accessory and detects low-stock threshold', () async {
    final categories = await productRepo.watchCategories().first;
    final accCategory = categories.firstWhere((c) => c.typeHint == 'accessory');

    await productRepo.saveAccessory(
      categoryId: accCategory.id,
      name: 'Anker 20W PD Charger',
      brand: 'Anker',
      sku: 'ANK-20W',
      barcode: '848061012345',
      purchasePricePkr: 2400,
      sellingPricePkr: 3200,
      quantity: 2,
      minStockLevel: 5,
      trackImei: false,
    );

    final summary = await dashboardRepo.watchSummary().first;
    expect(summary.totalStockValuePkr, 4800);
    expect(summary.lowStockProducts.length, 1);
  });
}
