import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pkr_formatter.dart';
import '../../data/database/daos/dashboard_dao.dart';
import '../../data/database/daos/product_dao.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../l10n/generated/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.repository,
    required this.isUrdu,
    required this.onAddPhone,
    required this.onAddAccessory,
    required this.onOpenProduct,
  });

  final DashboardRepository repository;
  final bool isUrdu;
  final VoidCallback onAddPhone;
  final VoidCallback onAddAccessory;
  final void Function(ProductWithDetails item) onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return StreamBuilder<DashboardSummary>(
      stream: repository.watchSummary(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final summary = snapshot.data!;
        final width = MediaQuery.sizeOf(context).width;
        final crossAxisCount = width >= 900 ? 3 : 2;

        return RefreshIndicator(
          onRefresh: () async {},
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.dashboardWelcome,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),

              // Quick Actions for Shopkeeper
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onAddPhone,
                      icon: const Icon(Icons.smartphone_rounded),
                      label: Text(l10n.addMobilePhone),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onAddAccessory,
                      icon: const Icon(Icons.headphones_rounded),
                      label: Text(l10n.addAccessory),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Primary KPI Grid
              GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: width >= 900 ? 1.8 : 1.45,
                children: [
                  _KpiCard(
                    title: l10n.todaysSales,
                    value: PkrFormatter.format(summary.todaysSalesPkr),
                    accentColor: AppTheme.primaryTeal,
                    icon: Icons.point_of_sale_rounded,
                  ),
                  _KpiCard(
                    title: l10n.todaysGrossProfit,
                    value: PkrFormatter.format(summary.todaysEstimatedProfitPkr),
                    accentColor: AppTheme.successEmerald,
                    icon: Icons.trending_up_rounded,
                  ),
                  _KpiCard(
                    title: l10n.totalProducts,
                    value: summary.totalProducts.toString(),
                    accentColor: AppTheme.textPrimary,
                    icon: Icons.inventory_2_outlined,
                  ),
                  _KpiCard(
                    title: l10n.totalStockValue,
                    value: PkrFormatter.compact(summary.totalStockValuePkr),
                    accentColor: AppTheme.primaryTealDark,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                  _KpiCard(
                    title: l10n.customerOutstanding,
                    value: PkrFormatter.format(summary.customerOutstandingPkr),
                    accentColor: AppTheme.warningAmber,
                    icon: Icons.person_outline_rounded,
                  ),
                  _KpiCard(
                    title: l10n.supplierOutstanding,
                    value: PkrFormatter.format(summary.supplierOutstandingPkr),
                    accentColor: AppTheme.dangerCrimson,
                    icon: Icons.local_shipping_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Category Stock Breakdown Chart
              if (summary.categoryBreakdown.isNotEmpty) ...[
                _SectionHeader(title: l10n.stockByCategory),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _CategoryStockBars(
                      items: summary.categoryBreakdown,
                      isUrdu: isUrdu,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Low-Stock Alerts
              _SectionHeader(
                title: l10n.lowStockProducts,
                trailing: summary.lowStockProducts.length.toString(),
              ),
              const SizedBox(height: 8),
              Card(
                child: summary.lowStockProducts.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: AppTheme.successEmerald,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(l10n.noLowStock)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: summary.lowStockProducts.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = summary.lowStockProducts[index];
                          return ListTile(
                            onTap: () => onOpenProduct(item),
                            leading: Icon(
                              item.product.productType == 'phone'
                                  ? Icons.smartphone_rounded
                                  : Icons.cable_rounded,
                              color: AppTheme.warningAmber,
                            ),
                            title: Text(
                              item.product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              isUrdu && item.category.nameUr.isNotEmpty
                                  ? item.category.nameUr
                                  : item.category.name,
                            ),
                            trailing: Text(
                              l10n.inStockUnits(item.inStockCount),
                              style: const TextStyle(
                                color: AppTheme.dangerCrimson,
                                fontWeight: FontWeight.w600,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),

              // Recent Transactions
              _SectionHeader(title: l10n.recentTransactions),
              const SizedBox(height: 8),
              Card(
                child: summary.recentSales.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.noTransactionsYet,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.noTransactionsHint,
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: summary.recentSales.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final sale = summary.recentSales[index];
                          return ListTile(
                            leading: const Icon(Icons.receipt_long_outlined),
                            title: Text(sale.invoiceNumber),
                            subtitle: Text(sale.paymentMethod),
                            trailing: Text(
                              PkrFormatter.format(sale.totalPkr),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.icon,
  });

  final String title;
  final String value;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, size: 20, color: accentColor),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: accentColor,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
      ],
    );
  }
}

class _CategoryStockBars extends StatelessWidget {
  const _CategoryStockBars({
    required this.items,
    required this.isUrdu,
  });

  final List<CategoryStockSummary> items;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final maxValue = items.fold<int>(
      1,
      (prev, e) => e.totalValuePkr > prev ? e.totalValuePkr : prev,
    );

    return Column(
      children: items.take(5).map((item) {
        final ratio = (item.totalValuePkr / maxValue).clamp(0.0, 1.0);
        final label = isUrdu && item.categoryNameUr.isNotEmpty
            ? item.categoryNameUr
            : item.categoryName;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    PkrFormatter.format(item.totalValuePkr),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: AppTheme.borderSubtle,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}
