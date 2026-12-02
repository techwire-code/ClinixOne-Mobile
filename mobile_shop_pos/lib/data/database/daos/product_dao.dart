import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/inventory_tables.dart';
import '../tables/operations_tables.dart';

part 'product_dao.g.dart';

class ProductWithDetails {
  const ProductWithDetails({
    required this.product,
    required this.category,
    required this.imeis,
  });

  final Product product;
  final Category category;
  final List<Imei> imeis;

  int get inStockCount {
    if (product.productType == 'phone') {
      return imeis.where((i) => i.status == 'in_stock').length;
    }
    return product.stockQuantity;
  }

  bool get isLowStock {
    if (product.productType == 'phone') {
      return inStockCount <= 1;
    }
    return product.stockQuantity <= product.minStockLevel;
  }

  int get stockValuationPkr {
    if (product.productType == 'phone') {
      return imeis
          .where((i) => i.status == 'in_stock')
          .fold<int>(0, (sum, i) => sum + i.purchasePricePkr);
    }
    return product.stockQuantity * product.purchasePricePkr;
  }
}

@DriftAccessor(tables: [Products, Categories, Imeis, StockMovements, AuditLogs])
class ProductDao extends DatabaseAccessor<AppDatabase> with _$ProductDaoMixin {
  ProductDao(super.db);

  Stream<List<Category>> watchCategories(String shopId) {
    return (select(categories)
          ..where((c) => c.shopId.equals(shopId) & c.isActive.equals(true))
          ..orderBy([
            (c) => OrderingTerm.asc(c.sortOrder),
            (c) => OrderingTerm.asc(c.name),
          ]))
        .watch();
  }

  Future<int> insertCategory({
    required String shopId,
    required String name,
    String nameUr = '',
    String typeHint = 'both',
  }) async {
    return transaction(() async {
      final id = await into(categories).insert(
        CategoriesCompanion.insert(
          shopId: shopId,
          name: name.trim(),
          nameUr: Value(nameUr.trim()),
          typeHint: Value(typeHint),
        ),
      );
      await into(auditLogs).insert(
        AuditLogsCompanion.insert(
          shopId: shopId,
          action: 'category_created',
          entityTable: 'categories',
          entityId: id.toString(),
          summary: 'Created category "$name".',
        ),
      );
      return id;
    });
  }

  Stream<List<ProductWithDetails>> watchProductsWithDetails(String shopId) {
    final query = select(products).join([
      innerJoin(categories, categories.id.equalsExp(products.categoryId)),
    ])
      ..where(products.shopId.equals(shopId) & products.isActive.equals(true))
      ..orderBy([OrderingTerm.desc(products.updatedAt)]);

    return query.watch().asyncMap((rows) async {
      final productIds =
          rows.map((r) => r.readTable(products).id).toList(growable: false);
      final allImeis = productIds.isEmpty
          ? <Imei>[]
          : await (select(imeis)
                ..where(
                  (i) => i.shopId.equals(shopId) & i.productId.isIn(productIds),
                ))
              .get();

      final imeiMap = <int, List<Imei>>{};
      for (final item in allImeis) {
        imeiMap.putIfAbsent(item.productId, () => <Imei>[]).add(item);
      }

      return rows.map((row) {
        final product = row.readTable(products);
        final category = row.readTable(categories);
        return ProductWithDetails(
          product: product,
          category: category,
          imeis: imeiMap[product.id] ?? const <Imei>[],
        );
      }).toList(growable: false);
    });
  }

  Future<ProductWithDetails?> getProductById(String shopId, int productId) async {
    final query = select(products).join([
      innerJoin(categories, categories.id.equalsExp(products.categoryId)),
    ])
      ..where(products.shopId.equals(shopId) & products.id.equals(productId));

    final row = await query.getSingleOrNull();
    if (row == null) return null;

    final product = row.readTable(products);
    final category = row.readTable(categories);
    final productImeis = await (select(imeis)
          ..where((i) => i.shopId.equals(shopId) & i.productId.equals(productId)))
        .get();

    return ProductWithDetails(
      product: product,
      category: category,
      imeis: productImeis,
    );
  }

  Future<int> savePhoneProduct({
    required String shopId,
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
  }) async {
    return transaction(() async {
      final displayName = '$brand $model'.trim();
      final now = DateTime.now();

      if (existingProductId == null) {
        final productId = await into(products).insert(
          ProductsCompanion.insert(
            shopId: shopId,
            categoryId: categoryId,
            productType: 'phone',
            name: displayName,
            brand: Value(brand.trim()),
            model: Value(model.trim()),
            ram: Value(ram.trim()),
            storage: Value(storage.trim()),
            color: Value(color.trim()),
            ptaStatus: Value(ptaStatus),
            condition: Value(condition),
            warranty: Value(warranty.trim()),
            purchasePricePkr: Value(purchasePricePkr),
            sellingPricePkr: Value(sellingPricePkr),
            stockQuantity: const Value(1),
            minStockLevel: const Value(1),
            trackImei: const Value(true),
            updatedAt: Value(now),
          ),
        );

        final imeiId = await into(imeis).insert(
          ImeisCompanion.insert(
            shopId: shopId,
            productId: productId,
            imei1: imei1.trim(),
            imei2: Value(imei2?.trim().isEmpty ?? true ? null : imei2!.trim()),
            status: const Value('in_stock'),
            purchasePricePkr: Value(purchasePricePkr),
            sellingPricePkr: Value(sellingPricePkr),
          ),
        );

        await into(stockMovements).insert(
          StockMovementsCompanion.insert(
            shopId: shopId,
            productId: productId,
            imeiId: Value(imeiId),
            movementType: 'opening_stock',
            quantityDelta: 1,
            referenceTable: const Value('products'),
            referenceId: Value(productId),
            note: Value('Phone registered with IMEI $imei1'),
          ),
        );

        await into(auditLogs).insert(
          AuditLogsCompanion.insert(
            shopId: shopId,
            action: 'phone_created',
            entityTable: 'products',
            entityId: productId.toString(),
            summary: 'Added phone $displayName (IMEI $imei1).',
          ),
        );

        return productId;
      } else {
        await (update(products)
              ..where((p) => p.shopId.equals(shopId) & p.id.equals(existingProductId)))
            .write(
          ProductsCompanion(
            categoryId: Value(categoryId),
            name: Value(displayName),
            brand: Value(brand.trim()),
            model: Value(model.trim()),
            ram: Value(ram.trim()),
            storage: Value(storage.trim()),
            color: Value(color.trim()),
            ptaStatus: Value(ptaStatus),
            condition: Value(condition),
            warranty: Value(warranty.trim()),
            purchasePricePkr: Value(purchasePricePkr),
            sellingPricePkr: Value(sellingPricePkr),
            updatedAt: Value(now),
          ),
        );

        final existingImeis = await (select(imeis)
              ..where((i) =>
                  i.shopId.equals(shopId) &
                  i.productId.equals(existingProductId) &
                  i.status.equals('in_stock')))
            .get();

        if (existingImeis.isNotEmpty) {
          await (update(imeis)
                ..where((i) => i.id.equals(existingImeis.first.id)))
              .write(
            ImeisCompanion(
              imei1: Value(imei1.trim()),
              imei2: Value(imei2?.trim().isEmpty ?? true ? null : imei2!.trim()),
              purchasePricePkr: Value(purchasePricePkr),
              sellingPricePkr: Value(sellingPricePkr),
              updatedAt: Value(now),
            ),
          );
        }

        await into(auditLogs).insert(
          AuditLogsCompanion.insert(
            shopId: shopId,
            action: 'phone_updated',
            entityTable: 'products',
            entityId: existingProductId.toString(),
            summary: 'Updated phone $displayName.',
          ),
        );

        return existingProductId;
      }
    });
  }

  Future<int> saveAccessoryProduct({
    required String shopId,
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
  }) async {
    return transaction(() async {
      final now = DateTime.now();

      if (existingProductId == null) {
        final productId = await into(products).insert(
          ProductsCompanion.insert(
            shopId: shopId,
            categoryId: categoryId,
            productType: 'accessory',
            name: name.trim(),
            brand: Value(brand.trim()),
            sku: Value(sku.trim()),
            barcode: Value(barcode.trim()),
            purchasePricePkr: Value(purchasePricePkr),
            sellingPricePkr: Value(sellingPricePkr),
            stockQuantity: Value(quantity),
            minStockLevel: Value(minStockLevel),
            trackImei: Value(trackImei),
            updatedAt: Value(now),
          ),
        );

        int? createdImeiId;
        if (trackImei && optionalImei1 != null && optionalImei1.trim().isNotEmpty) {
          createdImeiId = await into(imeis).insert(
            ImeisCompanion.insert(
              shopId: shopId,
              productId: productId,
              imei1: optionalImei1.trim(),
              status: const Value('in_stock'),
              purchasePricePkr: Value(purchasePricePkr),
              sellingPricePkr: Value(sellingPricePkr),
            ),
          );
        }

        if (quantity != 0) {
          await into(stockMovements).insert(
            StockMovementsCompanion.insert(
              shopId: shopId,
              productId: productId,
              imeiId: Value(createdImeiId),
              movementType: 'opening_stock',
              quantityDelta: quantity,
              referenceTable: const Value('products'),
              referenceId: Value(productId),
              note: const Value('Opening accessory inventory'),
            ),
          );
        }

        await into(auditLogs).insert(
          AuditLogsCompanion.insert(
            shopId: shopId,
            action: 'accessory_created',
            entityTable: 'products',
            entityId: productId.toString(),
            summary: 'Added accessory "$name" (Qty: $quantity).',
          ),
        );

        return productId;
      } else {
        final current = await (select(products)
              ..where((p) =>
                  p.shopId.equals(shopId) & p.id.equals(existingProductId)))
            .getSingle();

        final delta = quantity - current.stockQuantity;

        await (update(products)
              ..where((p) =>
                  p.shopId.equals(shopId) & p.id.equals(existingProductId)))
            .write(
          ProductsCompanion(
            categoryId: Value(categoryId),
            name: Value(name.trim()),
            brand: Value(brand.trim()),
            sku: Value(sku.trim()),
            barcode: Value(barcode.trim()),
            purchasePricePkr: Value(purchasePricePkr),
            sellingPricePkr: Value(sellingPricePkr),
            stockQuantity: Value(quantity),
            minStockLevel: Value(minStockLevel),
            trackImei: Value(trackImei),
            updatedAt: Value(now),
          ),
        );

        if (delta != 0) {
          await into(stockMovements).insert(
            StockMovementsCompanion.insert(
              shopId: shopId,
              productId: existingProductId,
              movementType: delta > 0 ? 'adjustment_in' : 'adjustment_out',
              quantityDelta: delta,
              referenceTable: const Value('products'),
              referenceId: Value(existingProductId),
              note: const Value('Manual stock adjustment from product editor'),
            ),
          );
        }

        await into(auditLogs).insert(
          AuditLogsCompanion.insert(
            shopId: shopId,
            action: 'accessory_updated',
            entityTable: 'products',
            entityId: existingProductId.toString(),
            summary: 'Updated accessory "$name".',
          ),
        );

        return existingProductId;
      }
    });
  }

  Future<void> archiveProduct(String shopId, int productId) async {
    await transaction(() async {
      await (update(products)
            ..where((p) => p.shopId.equals(shopId) & p.id.equals(productId)))
          .write(
        ProductsCompanion(
          isActive: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await into(auditLogs).insert(
        AuditLogsCompanion.insert(
          shopId: shopId,
          action: 'product_archived',
          entityTable: 'products',
          entityId: productId.toString(),
          summary: 'Archived product #$productId.',
        ),
      );
    });
  }
}
