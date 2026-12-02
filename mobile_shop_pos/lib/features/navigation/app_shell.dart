import 'package:flutter/material.dart';

import '../../core/localization/locale_controller.dart';
import '../../data/database/app_database.dart';
import '../../data/database/daos/product_dao.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../products/add_edit_product_screen.dart';
import '../products/product_list_screen.dart';
import '../settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.db,
    required this.shopId,
    required this.localeController,
  });

  final AppDatabase db;
  final String shopId;
  final LocaleController localeController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  late final ProductRepository _productRepository;
  late final DashboardRepository _dashboardRepository;

  @override
  void initState() {
    super.initState();
    _productRepository = ProductRepository(widget.db, widget.shopId);
    _dashboardRepository = DashboardRepository(widget.db, widget.shopId);
  }

  Future<void> _openAddEditProduct({
    ProductWithDetails? existing,
    String initialType = 'phone',
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddEditProductScreen(
          repository: _productRepository,
          isUrdu: widget.localeController.isUrdu,
          existingProduct: existing,
          initialType: initialType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUrdu = widget.localeController.isUrdu;
    final isWide = MediaQuery.sizeOf(context).width >= 800;

    final titles = <String>[
      l10n.appTitle,
      l10n.productsTitle,
      l10n.categoriesTitle,
      l10n.settingsTitle,
    ];

    final pages = <Widget>[
      DashboardScreen(
        repository: _dashboardRepository,
        isUrdu: isUrdu,
        onAddPhone: () => _openAddEditProduct(initialType: 'phone'),
        onAddAccessory: () => _openAddEditProduct(initialType: 'accessory'),
        onOpenProduct: (item) => _openAddEditProduct(existing: item),
      ),
      ProductListScreen(
        repository: _productRepository,
        isUrdu: isUrdu,
        onAddProduct: () => _openAddEditProduct(initialType: 'phone'),
        onEditProduct: (item) => _openAddEditProduct(existing: item),
      ),
      CategoriesScreen(
        repository: _productRepository,
        isUrdu: isUrdu,
      ),
      SettingsScreen(
        db: widget.db,
        shopId: widget.shopId,
        localeController: widget.localeController,
      ),
    ];

    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard_rounded),
        label: l10n.navDashboard,
      ),
      NavigationDestination(
        icon: const Icon(Icons.inventory_2_outlined),
        selectedIcon: const Icon(Icons.inventory_2_rounded),
        label: l10n.navProducts,
      ),
      NavigationDestination(
        icon: const Icon(Icons.category_outlined),
        selectedIcon: const Icon(Icons.category_rounded),
        label: l10n.navCategories,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings_rounded),
        label: l10n.navSettings,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          TextButton.icon(
            onPressed: () {
              widget.localeController.setLocale(isUrdu ? 'en' : 'ur');
            },
            icon: const Icon(Icons.translate_rounded, size: 18),
            label: Text(isUrdu ? 'EN' : 'اردو'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.dashboard_outlined),
                      selectedIcon: const Icon(Icons.dashboard_rounded),
                      label: Text(l10n.navDashboard),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.inventory_2_outlined),
                      selectedIcon: const Icon(Icons.inventory_2_rounded),
                      label: Text(l10n.navProducts),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.category_outlined),
                      selectedIcon: const Icon(Icons.category_rounded),
                      label: Text(l10n.navCategories),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings_rounded),
                      label: Text(l10n.navSettings),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages[_selectedIndex]),
              ],
            )
          : pages[_selectedIndex],
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: destinations,
            ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () => _openAddEditProduct(initialType: 'phone'),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addProduct),
            )
          : null,
    );
  }
}
