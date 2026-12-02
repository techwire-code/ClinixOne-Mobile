import 'package:flutter/material.dart';

import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../data/database/app_database.dart';
import '../../l10n/generated/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.db,
    required this.shopId,
    required this.localeController,
  });

  final AppDatabase db;
  final String shopId;
  final LocaleController localeController;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _ownerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _hydrated = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) return;
    await widget.db.settingsDao.updateShopProfile(
      shopId: widget.shopId,
      name: _nameController.text,
      ownerName: _ownerController.text,
      phone: _phoneController.text,
      address: _addressController.text,
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.shopProfileSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return StreamBuilder<Shop>(
      stream: widget.db.settingsDao.watchShop(widget.shopId),
      builder: (context, snapshot) {
        final shop = snapshot.data;
        if (shop != null && !_hydrated) {
          _nameController.text = shop.name;
          _ownerController.text = shop.ownerName;
          _phoneController.text = shop.phone;
          _addressController.text = shop.address;
          _hydrated = true;
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.languageSection,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder<Locale>(
                      valueListenable: widget.localeController,
                      builder: (context, locale, _) {
                        return SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: 'en',
                              label: Text(l10n.languageEnglish),
                            ),
                            ButtonSegment(
                              value: 'ur',
                              label: Text(l10n.languageUrdu),
                            ),
                          ],
                          selected: {locale.languageCode},
                          onSelectionChanged: (selection) {
                            widget.localeController.setLocale(selection.first);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.languageNote,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              l10n.shopIdentitySection,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: l10n.shopNameLabel),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ownerController,
                      decoration:
                          InputDecoration(labelText: l10n.ownerNameLabel),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(labelText: l10n.phoneLabel),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressController,
                      maxLines: 2,
                      decoration: InputDecoration(labelText: l10n.addressLabel),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${l10n.shopIdLabel}: ${widget.shopId}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.offlineReadyLabel} · ${l10n.currencyLabel}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.primaryTeal,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _saveProfile,
                      child: Text(l10n.saveShopProfile),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
