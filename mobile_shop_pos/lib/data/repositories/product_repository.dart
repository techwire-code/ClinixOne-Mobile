import '../database/app_database.dart';
import '../database/daos/product_dao.dart';

class ProductRepository {
  ProductRepository(this._db, this._shopId);

  final AppDatabase _db;
  final String _shopId;

  Stream<List<Category>> watchCategories() {
    return _db.productDao.watchCategories(_shopId);
  }

  Future<int> createCategory({
    required String name,
    String nameUr = '',
    String typeHint = 'both',
  }) {
    return _db.productDao.insertCategory(
      shopId: _shopId,
      name: name,
      nameUr: nameUr,
      typeHint: typeHint,
    );
  }

  Stream<List<ProductWithDetails>> watchProducts() {
    return _db.productDao.watchProductsWithDetails(_shopId);
  }

  Future<ProductWithDetails?> findById(int productId) {
    return _db.productDao.getProductById(_shopId, productId);
  }

  Future<int> savePhone({
    int? existingProductId,
    required int categoryId,
    required String brand,
    required String model,
    required String ram,
    required String storage,
    required String color,
    required String ptaStatus,
    required String condition,
    required String warranty,
    required int purchasePricePkr,
    required int sellingPricePkr,
    required String imei1,
    String? imei2,
  }) {
    return _db.productDao.savePhoneProduct(
      shopId: _shopId,
      existingProductId: existingProductId,
      categoryId: categoryId,
      brand: brand,
      model: model,
      ram: ram,
      storage: storage,
      color: color,
      ptaStatus: ptaStatus,
      condition: condition,
      warranty: warranty,
      purchasePricePkr: purchasePricePkr,
      sellingPricePkr: sellingPricePkr,
      imei1: imei1,
      imei2: imei2,
    );
  }

  Future<int> saveAccessory({
    int? existingProductId,
    required int categoryId,
    required String name,
    required String brand,
    required String sku,
    required String barcode,
    required int purchasePricePkr,
    required int sellingPricePkr,
    required int quantity,
    required int minStockLevel,
    required bool trackImei,
    String? optionalImei1,
  }) {
    return _db.productDao.saveAccessoryProduct(
      shopId: _shopId,
      existingProductId: existingProductId,
      categoryId: categoryId,
      name: name,
      brand: brand,
      sku: sku,
      barcode: barcode,
      purchasePricePkr: purchasePricePkr,
      sellingPricePkr: sellingPricePkr,
      quantity: quantity,
      minStockLevel: minStockLevel,
      trackImei: trackImei,
      optionalImei1: optionalImei1,
    );
  }

  Future<void> archiveProduct(int productId) {
    return _db.productDao.archiveProduct(_shopId, productId);
  }
}
