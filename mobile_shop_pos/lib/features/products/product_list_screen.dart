import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pkr_formatter.dart';
import '../../data/database/daos/product_dao.dart';
import '../../data/repositories/product_repository.dart';
import '../../l10n/generated/app_localizations.dart';

enum ProductFilterMode { all, phones, accessories, lowStock }

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.repository,
    required this.isUrdu,
    required this.onAddProduct,
    required this.onEditProduct,
  });

  final ProductRepository repository;
  final bool isUrdu;
  final VoidCallback onAddProduct;
  final void Function(ProductWithDetails item) onEditProduct;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  ProductFilterMode _filterMode = ProductFilterMode.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductWithDetails> _applyFilters(List<ProductWithDetails> items) {
    final query = _searchQuery.trim().toLowerCase();
    return items.where((item) {
      switch (_filterMode) {
        case ProductFilterMode.phones:
          if (item.product.productType != 'phone') return false;
        case ProductFilterMode.accessories:
          if (item.product.productType != 'accessory') return false;
        case ProductFilterMode.lowStock:
          if (!item.isLowStock) return false;
        case ProductFilterMode.all:
          break;
      }

      if (query.isEmpty) return true;

      final p = item.product;
      final matchesProduct = p.name.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query) ||
          p.model.toLowerCase().contains(query) ||
          p.sku.toLowerCase().contains(query) ||
          p.barcode.toLowerCase().contains(query);

      if (matchesProduct) return true;

      return item.imeis.any(
        (imei) =>
            imei.imei1.toLowerCase().contains(query) ||
            (imei.imei2?.toLowerCase().contains(query) ?? false),
      );
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: l10n.searchProductsHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<ProductFilterMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ProductFilterMode.all,
                      label: Text(l10n.filterAll),
                    ),
                    ButtonSegment(
                      value: ProductFilterMode.phones,
                      label: Text(l10n.filterPhones),
                    ),
                    ButtonSegment(
                      value: ProductFilterMode.accessories,
                      label: Text(l10n.filterAccessories),
                    ),
                    ButtonSegment(
                      value: ProductFilterMode.lowStock,
                      label: Text(l10n.filterLowStock),
                    ),
                  ],
                  selected: {_filterMode},
                  onSelectionChanged: (selection) {
                    setState(() => _filterMode = selection.first);
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ProductWithDetails>>(
            stream: widget.repository.watchProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final filtered = _applyFilters(snapshot.data ?? const []);
              if (filtered.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noProductsFound,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.addFirstProductHint,
                          style: const TextStyle(color: AppTheme.textMuted),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: widget.onAddProduct,
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.addProduct),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return _ProductCard(
                    item: item,
                    isUrdu: widget.isUrdu,
                    onTap: () => widget.onEditProduct(item),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.item,
    required this.isUrdu,
    required this.onTap,
  });

  final ProductWithDetails item;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = item.product;
    final isPhone = p.productType == 'phone';
    final categoryLabel = isUrdu && item.category.nameUr.isNotEmpty
        ? item.category.nameUr
        : item.category.name;

    final primaryImei = item.imeis.isNotEmpty ? item.imeis.first.imei1 : null;

    final metaParts = <String>[
      categoryLabel,
      if (isPhone && p.ram.isNotEmpty && p.storage.isNotEmpty)
        '${p.ram}/${p.storage}',
      if (isPhone && p.color.isNotEmpty) p.color,
      if (isPhone) _ptaLabel(l10n, p.ptaStatus),
      if (!isPhone && p.sku.isNotEmpty) 'SKU: ${p.sku}',
    ];

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTeal.withAlpha(26),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isPhone
                          ? Icons.smartphone_rounded
                          : Icons.headphones_rounded,
                      color: AppTheme.primaryTeal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          metaParts.join(' · '),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (primaryImei != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'IMEI: $primaryImei',
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'monospace',
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        PkrFormatter.format(p.sellingPricePkr),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryTeal,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.inStockUnits(item.inStockCount),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: item.isLowStock
                              ? AppTheme.dangerCrimson
                              : AppTheme.successEmerald,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ptaLabel(AppLocalizations l10n, String code) {
    switch (code) {
      case 'non_pta':
        return l10n.ptaNonPta;
      case 'jv_patch':
        return l10n.ptaJvPatch;
      default:
        return l10n.ptaApproved;
    }
  }
}
