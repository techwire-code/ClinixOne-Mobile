import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/product_repository.dart';
import '../../l10n/generated/app_localizations.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.repository,
    required this.isUrdu,
  });

  final ProductRepository repository;
  final bool isUrdu;

  Future<void> _showAddDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    final nameUrController = TextEditingController();
    String typeHint = 'both';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(l10n.addCategory),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(labelText: l10n.categoryName),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameUrController,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(
                      labelText: 'Urdu Name (اختیاری)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: typeHint,
                    items: [
                      DropdownMenuItem(
                        value: 'both',
                        child: Text(l10n.filterAll),
                      ),
                      DropdownMenuItem(
                        value: 'phone',
                        child: Text(l10n.productTypePhone),
                      ),
                      DropdownMenuItem(
                        value: 'accessory',
                        child: Text(l10n.productTypeAccessory),
                      ),
                    ],
                    onChanged: (v) => setState(() => typeHint = v ?? 'both'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) return;
                    await repository.createCategory(
                      name: nameController.text,
                      nameUr: nameUrController.text,
                      typeHint: typeHint,
                    );
                    if (context.mounted) Navigator.of(context).pop(true);
                  },
                  child: Text(l10n.addCategory),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.categorySaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: StreamBuilder<List<Category>>(
        stream: repository.watchCategories(),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? const <Category>[];
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final title =
                  isUrdu && cat.nameUr.isNotEmpty ? cat.nameUr : cat.name;
              return Card(
                child: ListTile(
                  leading: Icon(
                    cat.typeHint == 'phone'
                        ? Icons.smartphone_rounded
                        : cat.typeHint == 'accessory'
                            ? Icons.headphones_rounded
                            : Icons.category_outlined,
                    color: AppTheme.primaryTeal,
                  ),
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: cat.nameUr.isNotEmpty && !isUrdu
                      ? Text(cat.nameUr)
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addCategory),
      ),
    );
  }
}
