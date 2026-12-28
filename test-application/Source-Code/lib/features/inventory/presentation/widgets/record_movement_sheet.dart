import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';

Future<bool> showRecordMovementSheet({
  required BuildContext context,
  required InventoryController controller,
  required String currencySymbol,
  Product? initialProduct,
  MovementType initialType = MovementType.stockIn,
}) async {
  final bool? saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return _RecordMovementSheet(
        controller: controller,
        currencySymbol: currencySymbol,
        initialProduct: initialProduct,
        initialType: initialType,
      );
    },
  );
  return saved ?? false;
}

class _RecordMovementSheet extends StatefulWidget {
  const _RecordMovementSheet({
    required this.controller,
    required this.currencySymbol,
    this.initialProduct,
    required this.initialType,
  });

  final InventoryController controller;
  final String currencySymbol;
  final Product? initialProduct;
  final MovementType initialType;

  @override
  State<_RecordMovementSheet> createState() => _RecordMovementSheetState();
}

class _RecordMovementSheetState extends State<_RecordMovementSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyController;
  late final TextEditingController _priceController;
  late final TextEditingController _refController;
  late final TextEditingController _noteController;

  late MovementType _type;
  String? _selectedProductId;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    final List<Product> products = widget.controller.products;
    _selectedProductId = widget.initialProduct?.id ??
        (products.isNotEmpty ? products.first.id : null);

    _qtyController = TextEditingController(
      text: _type == MovementType.adjustment && _selectedProduct != null
          ? '${_selectedProduct!.quantity}'
          : '1',
    );
    _priceController = TextEditingController(
      text: _defaultPriceText(),
    );
    _refController = TextEditingController();
    _noteController = TextEditingController();
  }

  Product? get _selectedProduct {
    if (_selectedProductId == null) return null;
    return widget.controller.findProductById(_selectedProductId!);
  }

  String _defaultPriceText() {
    final Product? p = _selectedProduct;
    if (p == null) return '';
    final double price =
        (_type == MovementType.sale || _type == MovementType.customerReturn)
            ? p.sellingPrice
            : p.costPrice;
    return price.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    _refController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? _previewNewQty() {
    final Product? p = _selectedProduct;
    final int? qty = int.tryParse(_qtyController.text.trim());
    if (p == null || qty == null) return null;
    if (_type == MovementType.adjustment) return qty;
    if (_type.direction > 0) return p.quantity + qty;
    return p.quantity - qty;
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_selectedProductId == null) {
      setState(() => _error = 'Please select a product.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final int qty = int.parse(_qtyController.text.trim());
      final double? unitPrice = double.tryParse(_priceController.text.trim());

      await widget.controller.recordMovement(
        productId: _selectedProductId!,
        type: _type,
        quantity: qty,
        unitPrice: unitPrice,
        reference: _refController.text,
        note: _noteController.text,
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on AppException catch (e) {
      setState(() {
        _error = e.message;
        _submitting = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not save movement: $e';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Product? product = _selectedProduct;
    final int? previewQty = _previewNewQty();

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: 4,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Record Stock Movement', style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Updates product stock and logs an immutable ledger entry.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _selectedProductId,
                decoration: const InputDecoration(
                  labelText: 'Product',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                isExpanded: true,
                items: widget.controller.products
                    .map(
                      (Product p) => DropdownMenuItem<String>(
                        value: p.id,
                        child: Text(
                          '${p.name} (${p.quantity} ${p.unit})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: widget.initialProduct != null
                    ? null
                    : (String? value) {
                        setState(() {
                          _selectedProductId = value;
                          _priceController.text = _defaultPriceText();
                          if (_type == MovementType.adjustment &&
                              _selectedProduct != null) {
                            _qtyController.text =
                                '${_selectedProduct!.quantity}';
                          }
                        });
                      },
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Movement Type', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MovementType.values.map((MovementType t) {
                  final bool selected = t == _type;
                  return ChoiceChip(
                    label: Text(t.label),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _type = t;
                        _priceController.text = _defaultPriceText();
                        if (t == MovementType.adjustment && product != null) {
                          _qtyController.text = '${product.quantity}';
                        } else if (_qtyController.text == '0') {
                          _qtyController.text = '1';
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: _type == MovementType.adjustment
                            ? 'New Stock Qty'
                            : 'Quantity',
                        suffixText: product?.unit,
                      ),
                      validator: (String? value) =>
                          _type == MovementType.adjustment
                              ? Validators.nonNegativeInt(value, 'Quantity')
                              : Validators.positiveInt(value, 'Quantity'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Unit Price',
                        prefixText: '${widget.currencySymbol} ',
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) return null;
                        return Validators.nonNegativeNumber(
                          value,
                          'Unit price',
                        );
                      },
                    ),
                  ),
                ],
              ),
              if (product != null && previewQty != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: previewQty < 0
                        ? scheme.errorContainer
                        : scheme.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        previewQty < 0
                            ? Icons.error_outline_rounded
                            : Icons.balance_rounded,
                        size: 18,
                        color: previewQty < 0
                            ? scheme.onErrorContainer
                            : scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        previewQty < 0
                            ? 'Exceeds available stock (${product.quantity} ${product.unit})'
                            : 'New balance: ${product.quantity} → $previewQty ${product.unit}',
                        style: textTheme.labelLarge?.copyWith(
                          color: previewQty < 0
                              ? scheme.onErrorContainer
                              : scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _refController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Reference # (optional)',
                  hintText: 'e.g. PO-1052, INV-2104',
                  prefixIcon: Icon(Icons.tag_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Supplier delivery, damaged goods, recount…',
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: textTheme.bodySmall?.copyWith(color: scheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_submitting ? 'Saving...' : 'Save Movement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
