import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pkr_formatter.dart';
import '../../data/database/app_database.dart';
import '../../data/database/daos/product_dao.dart';
import '../../data/repositories/product_repository.dart';
import '../../l10n/generated/app_localizations.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({
    super.key,
    required this.repository,
    required this.isUrdu,
    this.existingProduct,
    this.initialType = 'phone',
  });

  final ProductRepository repository;
  final bool isUrdu;
  final ProductWithDetails? existingProduct;
  final String initialType;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _productType;
  int? _selectedCategoryId;
  String _condition = 'new';
  String _ptaStatus = 'pta_approved';
  bool _trackImei = false;
  bool _isSaving = false;

  // Shared pricing controllers
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();

  // Phone controllers
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _ramController = TextEditingController();
  final _storageController = TextEditingController();
  final _colorController = TextEditingController();
  final _warrantyController = TextEditingController();
  final _imei1Controller = TextEditingController();
  final _imei2Controller = TextEditingController();

  // Accessory controllers
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _minStockController = TextEditingController(text: '5');

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    if (existing != null) {
      final p = existing.product;
      _productType = p.productType;
      _selectedCategoryId = p.categoryId;
      _condition = p.condition;
      _ptaStatus = p.ptaStatus;
      _trackImei = p.trackImei;

      _purchasePriceController.text = p.purchasePricePkr.toString();
      _sellingPriceController.text = p.sellingPricePkr.toString();

      _brandController.text = p.brand;
      _modelController.text = p.model;
      _ramController.text = p.ram;
      _storageController.text = p.storage;
      _colorController.text = p.color;
      _warrantyController.text = p.warranty;

      if (existing.imeis.isNotEmpty) {
        _imei1Controller.text = existing.imeis.first.imei1;
        _imei2Controller.text = existing.imeis.first.imei2 ?? '';
      }

      _nameController.text = p.name;
      _skuController.text = p.sku;
      _barcodeController.text = p.barcode;
      _quantityController.text = p.stockQuantity.toString();
      _minStockController.text = p.minStockLevel.toString();
    } else {
      _productType = widget.initialType;
      _warrantyController.text = '12 Months Official';
    }
  }

  @override
  void dispose() {
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _ramController.dispose();
    _storageController.dispose();
    _colorController.dispose();
    _warrantyController.dispose();
    _imei1Controller.dispose();
    _imei2Controller.dispose();
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  int get _estimatedMarginPkr {
    final buy = int.tryParse(_purchasePriceController.text.trim()) ?? 0;
    final sell = int.tryParse(_sellingPriceController.text.trim()) ?? 0;
    return sell - buy;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final purchasePrice =
          int.parse(_purchasePriceController.text.trim());
      final sellingPrice = int.parse(_sellingPriceController.text.trim());
      final existingId = widget.existingProduct?.product.id;

      if (_productType == 'phone') {
        await widget.repository.savePhone(
          existingProductId: existingId,
          categoryId: _selectedCategoryId!,
          brand: _brandController.text,
          model: _modelController.text,
          ram: _ramController.text,
          storage: _storageController.text,
          color: _colorController.text,
          ptaStatus: _ptaStatus,
          condition: _condition,
          warranty: _warrantyController.text,
          purchasePricePkr: purchasePrice,
          sellingPricePkr: sellingPrice,
          imei1: _imei1Controller.text,
          imei2: _imei2Controller.text,
        );
      } else {
        await widget.repository.saveAccessory(
          existingProductId: existingId,
          categoryId: _selectedCategoryId!,
          name: _nameController.text,
          brand: _brandController.text,
          sku: _skuController.text,
          barcode: _barcodeController.text,
          purchasePricePkr: purchasePrice,
          sellingPricePkr: sellingPrice,
          quantity: int.parse(_quantityController.text.trim()),
          minStockLevel: int.parse(_minStockController.text.trim()),
          trackImei: _trackImei,
          optionalImei1: _imei1Controller.text,
        );
      }

      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.productSaved)),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppTheme.dangerCrimson,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _archive() async {
    final existing = widget.existingProduct;
    if (existing == null) return;
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveConfirmTitle),
        content: Text(l10n.archiveConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.dangerCrimson,
            ),
            child: Text(l10n.deleteProduct),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.repository.archiveProduct(existing.product.id);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.existingProduct != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editProduct : l10n.addProduct),
        actions: [
          if (isEditing)
            IconButton(
              onPressed: _archive,
              icon: const Icon(Icons.archive_outlined),
              tooltip: l10n.deleteProduct,
            ),
        ],
      ),
      body: StreamBuilder<List<Category>>(
        stream: widget.repository.watchCategories(),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? const <Category>[];
          if (_selectedCategoryId == null && categories.isNotEmpty) {
            final matching = categories.where(
              (c) => c.typeHint == _productType || c.typeHint == 'both',
            );
            _selectedCategoryId =
                matching.isNotEmpty ? matching.first.id : categories.first.id;
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!isEditing) ...[
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'phone',
                        icon: const Icon(Icons.smartphone_rounded),
                        label: Text(l10n.productTypePhone),
                      ),
                      ButtonSegment(
                        value: 'accessory',
                        icon: const Icon(Icons.headphones_rounded),
                        label: Text(l10n.productTypeAccessory),
                      ),
                    ],
                    selected: {_productType},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _productType = selection.first;
                        final matching = categories.where(
                          (c) =>
                              c.typeHint == _productType ||
                              c.typeHint == 'both',
                        );
                        if (matching.isNotEmpty) {
                          _selectedCategoryId = matching.first.id;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Category dropdown
                if (categories.isNotEmpty)
                  DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    decoration: InputDecoration(labelText: l10n.fieldCategory),
                    items: categories.map((c) {
                      final label = widget.isUrdu && c.nameUr.isNotEmpty
                          ? c.nameUr
                          : c.name;
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(label),
                      );
                    }).toList(growable: false),
                    onChanged: (val) => setState(() => _selectedCategoryId = val),
                  ),
                const SizedBox(height: 12),

                if (_productType == 'phone') ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _brandController,
                          decoration: InputDecoration(
                            labelText: l10n.fieldBrand,
                            hintText: 'Samsung / Apple / Vivo',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? l10n.requiredField
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _modelController,
                          decoration: InputDecoration(
                            labelText: l10n.fieldModel,
                            hintText: 'Galaxy A55 5G',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? l10n.requiredField
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _condition,
                          decoration: InputDecoration(
                            labelText: l10n.fieldCondition,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'new',
                              child: Text(l10n.conditionNew),
                            ),
                            DropdownMenuItem(
                              value: 'used',
                              child: Text(l10n.conditionUsed),
                            ),
                            DropdownMenuItem(
                              value: 'refurbished',
                              child: Text(l10n.conditionRefurbished),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _condition = v ?? 'new'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _ptaStatus,
                          decoration: InputDecoration(
                            labelText: l10n.fieldPtaStatus,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'pta_approved',
                              child: Text(l10n.ptaApproved),
                            ),
                            DropdownMenuItem(
                              value: 'non_pta',
                              child: Text(l10n.ptaNonPta),
                            ),
                            DropdownMenuItem(
                              value: 'jv_patch',
                              child: Text(l10n.ptaJvPatch),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _ptaStatus = v ?? 'pta_approved'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ramController,
                          decoration: InputDecoration(
                            labelText: l10n.fieldRam,
                            hintText: '8 GB',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _storageController,
                          decoration: InputDecoration(
                            labelText: l10n.fieldStorage,
                            hintText: '256 GB',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _colorController,
                          decoration: InputDecoration(
                            labelText: l10n.fieldColor,
                            hintText: 'Awesome Navy',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imei1Controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.fieldImei1,
                      prefixIcon: const Icon(Icons.qr_code_2_rounded),
                    ),
                    validator: (v) {
                      final trimmed = v?.trim() ?? '';
                      if (trimmed.length != 15) {
                        return l10n.invalidImei;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imei2Controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.fieldImei2,
                      prefixIcon: const Icon(Icons.qr_code_rounded),
                    ),
                    validator: (v) {
                      final trimmed = v?.trim() ?? '';
                      if (trimmed.isNotEmpty && trimmed.length != 15) {
                        return l10n.invalidImei;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _warrantyController,
                    decoration: InputDecoration(labelText: l10n.fieldWarranty),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.fieldProductName,
                      hintText: 'Anker 20W PD Fast Charger',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.requiredField
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _brandController,
                    decoration: InputDecoration(
                      labelText: l10n.fieldBrand,
                      hintText: 'Anker / Baseus / Ronin',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _skuController,
                          decoration: InputDecoration(labelText: l10n.fieldSku),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _barcodeController,
                          decoration: InputDecoration(
                            labelText: l10n.fieldBarcode,
                            prefixIcon: const Icon(Icons.barcode_reader),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: l10n.fieldQuantity,
                          ),
                          validator: (v) => (int.tryParse(v ?? '') == null)
                              ? l10n.requiredField
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _minStockController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: l10n.fieldMinStock,
                          ),
                          validator: (v) => (int.tryParse(v ?? '') == null)
                              ? l10n.requiredField
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: _trackImei,
                    onChanged: (val) => setState(() => _trackImei = val),
                    title: Text(l10n.fieldTrackImei),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_trackImei) ...[
                    TextFormField(
                      controller: _imei1Controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(20),
                      ],
                      decoration: InputDecoration(labelText: l10n.fieldImei1),
                    ),
                  ],
                ],

                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchasePriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.fieldPurchasePrice,
                        ),
                        validator: (v) {
                          final val = int.tryParse(v?.trim() ?? '');
                          if (val == null || val < 0) {
                            return l10n.invalidPrice;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _sellingPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.fieldSellingPrice,
                        ),
                        validator: (v) {
                          final val = int.tryParse(v?.trim() ?? '');
                          if (val == null || val <= 0) {
                            return l10n.invalidPrice;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Estimated profit bar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.estimatedProfit,
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        Text(
                          PkrFormatter.format(_estimatedMarginPkr),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _estimatedMarginPkr >= 0
                                ? AppTheme.successEmerald
                                : AppTheme.dangerCrimson,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                FilledButton(
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? l10n.updateProduct : l10n.saveProduct),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
