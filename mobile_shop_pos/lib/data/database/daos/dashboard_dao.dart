import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/inventory_tables.dart';
import '../tables/transaction_tables.dart';
import 'product_dao.dart';

part 'dashboard_dao.g.dart';

class CategoryStockSummary {
  const CategoryStockSummary({
    required this.categoryName,
    required this.categoryNameUr,
    required this.totalValuePkr,
    required this.unitCount,
  });

  final String categoryName;
  final String categoryNameUr;
  final int totalValuePkr;
  final int unitCount;
}

class DashboardSummary {
  const DashboardSummary({
    required this.todaysSalesPkr,
    required this.todaysEstimatedProfitPkr,
    required this.totalProducts,
    required this.totalStockValuePkr,
    required this.lowStockProducts,
    required this.customerOutstandingPkr,
    required this.supplierOutstandingPkr,
    required this.recentSales,
    required this.categoryBreakdown,
  });

  final int todaysSalesPkr;
  final int todaysEstimatedProfitPkr;
  final int totalProducts;
  final int totalStockValuePkr;
  final List<ProductWithDetails> lowStockProducts;
  final int customerOutstandingPkr;
  final int supplierOutstandingPkr;
  final List<Sale> recentSales;
  final List<CategoryStockSummary> categoryBreakdown;
}

@DriftAccessor(
  tables: [Products, Categories, Imeis, Sales, SaleItems, Customers, Suppliers],
)
class DashboardDao extends DatabaseAccessor<AppDatabase> with _$DashboardDaoMixin {
  DashboardDao(super.db);

  Stream<DashboardSummary> watchDashboardSummary(String shopId) {
    final triggerQuery = customSelect(
      'SELECT 1',
      readsFrom: {
        products,
        categories,
        imeis,
        sales,
        saleItems,
        customers,
        suppliers,
      },
    );

    return triggerQuery.watch().asyncMap((_) => _loadSummary(shopId));
  }

  Future<DashboardSummary> _loadSummary(String shopId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final todaysSalesRows = await (select(sales)
          ..where((s) =>
              s.shopId.equals(shopId) &
              s.soldAt.isBiggerOrEqualValue(startOfDay) &
              s.status.isNotIn(['cancelled', 'reversed'])))
        .get();

    final todaysSalesPkr =
        todaysSalesRows.fold<int>(0, (sum, s) => sum + s.totalPkr);

    final todaysSaleIds =
        todaysSalesRows.map((s) => s.id).toList(growable: false);
    int todaysEstimatedProfitPkr = 0;
    if (todaysSaleIds.isNotEmpty) {
      final items = await (select(saleItems)
            ..where((i) =>
                i.shopId.equals(shopId) & i.saleId.isIn(todaysSaleIds)))
          .get();
      for (final item in items) {
        todaysEstimatedProfitPkr +=
            item.lineTotalPkr - (item.unitCostPkr * item.quantity);
      }
    }

    final productRows = await (select(products).join([
      innerJoin(categories, categories.id.equalsExp(products.categoryId)),
    ])
          ..where(
              products.shopId.equals(shopId) & products.isActive.equals(true)))
        .get();

    final imeiRows = await (select(imeis)
          ..where(
              (i) => i.shopId.equals(shopId) & i.status.equals('in_stock')))
        .get();
    final imeiMap = <int, List<Imei>>{};
    for (final i in imeiRows) {
      imeiMap.putIfAbsent(i.productId, () => <Imei>[]).add(i);
    }

    final details = productRows.map((row) {
      final product = row.readTable(products);
      final category = row.readTable(categories);
      return ProductWithDetails(
        product: product,
        category: category,
        imeis: imeiMap[product.id] ?? const <Imei>[],
      );
    }).toList(growable: false);

    int totalStockValuePkr = 0;
    final lowStock = <ProductWithDetails>[];
    final breakdownMap = <int, CategoryStockSummary>{};

    for (final item in details) {
      final val = item.stockValuationPkr;
      final units = item.inStockCount;
      totalStockValuePkr += val;
      if (item.isLowStock) {
        lowStock.add(item);
      }
      final existing = breakdownMap[item.category.id];
      breakdownMap[item.category.id] = CategoryStockSummary(
        categoryName: item.category.name,
        categoryNameUr: item.category.nameUr,
        totalValuePkr: (existing?.totalValuePkr ?? 0) + val,
        unitCount: (existing?.unitCount ?? 0) + units,
      );
    }

    final activeCustomers = await (select(customers)
          ..where((c) => c.shopId.equals(shopId) & c.isActive.equals(true)))
        .get();
    final customerOutstandingPkr = activeCustomers.fold<int>(
      0,
      (sum, c) => sum + c.outstandingBalancePkr,
    );

    final activeSuppliers = await (select(suppliers)
          ..where((s) => s.shopId.equals(shopId) & s.isActive.equals(true)))
        .get();
    final supplierOutstandingPkr = activeSuppliers.fold<int>(
      0,
      (sum, s) => sum + s.outstandingBalancePkr,
    );

    final recentSales = await (select(sales)
          ..where((s) => s.shopId.equals(shopId))
          ..orderBy([(s) => OrderingTerm.desc(s.soldAt)])
          ..limit(8))
        .get();

    final breakdown = breakdownMap.values.toList()
      ..sort((a, b) => b.totalValuePkr.compareTo(a.totalValuePkr));

    return DashboardSummary(
      todaysSalesPkr: todaysSalesPkr,
      todaysEstimatedProfitPkr: todaysEstimatedProfitPkr,
      totalProducts: details.length,
      totalStockValuePkr: totalStockValuePkr,
      lowStockProducts: lowStock,
      customerOutstandingPkr: customerOutstandingPkr,
      supplierOutstandingPkr: supplierOutstandingPkr,
      recentSales: recentSales,
      categoryBreakdown: breakdown,
    );
  }
}
