import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/product_image_view.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/supplier.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_form_sheet.dart';
import '../widgets/supplier_form_sheet.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({
    super.key,
    this.existing,
    this.duplicateFrom,
  });

  final Product? existing;
  final Product? duplicateFrom;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _costController;
  late final TextEditingController _sellController;
  late final TextEditingController _qtyController;
  late final TextEditingController _reorderController;
  late final TextEditingController _locationController;
  late final TextEditingController _descController;

  String? _categoryId;
  String? _supplierId;
  String _unit = 'pcs';
  DateTime? _expiryDate;
  String? _imageData;
  bool _pickingImage = false;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final Product? seed = widget.existing ?? widget.duplicateFrom;
    final int defaultReorder =
        context.read<SettingsController>().settings.defaultReorderPoint;

    _nameController = TextEditingController(
      text: widget.duplicateFrom != null
          ? '${seed!.name} (Copy)'
          : (seed?.name ?? ''),
    );
    _skuController = TextEditingController(
      text: widget.duplicateFrom != null
          ? '${seed!.sku}-COPY'
          : (seed?.sku ?? ''),
    );
    _barcodeController = TextEditingController(
      text: widget.duplicateFrom != null ? '' : (seed?.barcode ?? ''),
    );
    _costController = TextEditingController(
      text: seed != null && seed.costPrice > 0
          ? seed.costPrice.toStringAsFixed(2)
          : '',
    );
    _sellController = TextEditingController(
      text: seed != null && seed.sellingPrice > 0
          ? seed.sellingPrice.toStringAsFixed(2)
          : '',
    );
    _qtyController = TextEditingController(
      text: seed != null ? '${seed.quantity}' : '1',
    );
    _reorderController = TextEditingController(
      text: seed != null ? '${seed.reorderPoint}' : '$defaultReorder',
    );
    _locationController = TextEditingController(text: seed?.location ?? '');
    _descController = TextEditingController(text: seed?.description ?? '');

    _categoryId = seed?.categoryId;
    _supplierId = seed?.supplierId;
    _unit = seed?.unit ?? 'pcs';
    _expiryDate = seed?.expiryDate;
    _imageData = seed?.imageData;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _costController.dispose();
    _sellController.dispose();
    _qtyController.dispose();
    _reorderController.dispose();
    _locationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _generateSku(String itemName) {
    final String letters = itemName
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final String prefix = letters.length >= 3
        ? letters.substring(0, 3)
        : letters.padRight(3, 'X');
    final String suffix =
        (DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    return 'STK-$prefix-$suffix';
  }

  Future<void> _showImageSourcePicker() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Upload Item Photo',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Photos are resized and stored offline inside Stocka.',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(sheetContext).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: Theme.of(sheetContext).colorScheme.primary,
                    ),
                  ),
                  title: const Text('Choose from Gallery'),
                  subtitle: const Text('Pick an existing photo from device'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(sheetContext).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.photo_camera_outlined,
                      color: Theme.of(sheetContext).colorScheme.primary,
                    ),
                  ),
                  title: const Text('Take Photo'),
                  subtitle: const Text('Capture using your camera'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    setState(() {
      _pickingImage = true;
      _error = null;
    });

    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 78,
      );
      if (file != null) {
        final Uint8List bytes = await file.readAsBytes();
        final String mime = file.mimeType ?? 'image/jpeg';
        if (mounted) {
          setState(() {
            _imageData = ProductImageView.encodeBytes(bytes, mimeType: mime);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not load selected image: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _pickingImage = false);
      }
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final InventoryController controller = context.read<InventoryController>();
    final int defaultReorder =
        context.read<SettingsController>().settings.defaultReorderPoint;
    final DateTime now = DateTime.now();

    final String name = _nameController.text.trim();
    final String sku = _skuController.text.trim().isNotEmpty
        ? _skuController.text.trim().toUpperCase()
        : (widget.existing?.sku ?? _generateSku(name));
    final double costPrice =
        double.tryParse(_costController.text.trim()) ?? 0.0;
    final double sellingPrice =
        double.tryParse(_sellController.text.trim()) ?? 0.0;
    final int reorderPoint =
        int.tryParse(_reorderController.text.trim()) ?? defaultReorder;

    try {
      final Product product = Product(
        id: widget.existing?.id ?? IdGenerator.next('prd'),
        name: name,
        sku: sku,
        barcode: _barcodeController.text.trim(),
        categoryId: _categoryId,
        supplierId: _supplierId,
        unit: _unit,
        costPrice: costPrice,
        sellingPrice: sellingPrice,
        quantity: _isEditing
            ? widget.existing!.quantity
            : int.parse(_qtyController.text.trim()),
        reorderPoint: reorderPoint,
        expiryDate: _expiryDate,
        imageData: _imageData,
        location: _locationController.text.trim(),
        description: _descController.text.trim(),
        createdAt: widget.existing?.createdAt ?? now,
        updatedAt: now,
      );

      if (_isEditing) {
        await controller.updateProduct(product);
      } else {
        await controller.createProduct(product);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Item updated.' : 'Item added to inventory.',
            ),
          ),
        );
      }
    } on AppException catch (e) {
      setState(() {
        _error = e.message;
        _saving = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to save item: $e';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final String symbol = context.watch<SettingsController>().currencySymbol;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final double cost = double.tryParse(_costController.text.trim()) ?? 0;
    final double sell = double.tryParse(_sellController.text.trim()) ?? 0;
    final double margin = sell <= 0 ? 0 : ((sell - cost) / sell) * 100;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Item' : 'Add Inventory Item'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // 1. Image Upload Card
                    FadeSlideIn(
                      child: AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Item Image', style: textTheme.titleMedium),
                            const SizedBox(height: 10),
                            InkWell(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusLg),
                              onTap:
                                  _pickingImage ? null : _showImageSourcePicker,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                height: _imageData != null ? 210 : 148,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.surfaceTintDark
                                      : AppColors.surfaceTintLight
                                          .withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusLg,
                                  ),
                                  border: Border.all(
                                    color: AppColors.sandal
                                        .withValues(alpha: 0.65),
                                    width: 1.4,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: _pickingImage
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : _imageData != null
                                        ? Stack(
                                            fit: StackFit.expand,
                                            children: <Widget>[
                                              ProductImageView(
                                                imageData: _imageData,
                                                fit: BoxFit.cover,
                                              ),
                                              Positioned(
                                                right: 10,
                                                top: 10,
                                                child: Row(
                                                  children: <Widget>[
                                                    FilledButton.tonalIcon(
                                                      style: FilledButton
                                                          .styleFrom(
                                                        minimumSize:
                                                            const Size(0, 36),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                        ),
                                                      ),
                                                      onPressed:
                                                          _showImageSourcePicker,
                                                      icon: const Icon(
                                                        Icons.edit_rounded,
                                                        size: 16,
                                                      ),
                                                      label:
                                                          const Text('Change'),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    IconButton.filled(
                                                      tooltip: 'Remove photo',
                                                      style:
                                                          IconButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors.danger,
                                                        foregroundColor:
                                                            Colors.white,
                                                        visualDensity:
                                                            VisualDensity
                                                                .compact,
                                                      ),
                                                      onPressed: () {
                                                        setState(() {
                                                          _imageData = null;
                                                        });
                                                      },
                                                      icon: const Icon(
                                                        Icons
                                                            .delete_outline_rounded,
                                                        size: 18,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              Container(
                                                width: 52,
                                                height: 52,
                                                decoration: BoxDecoration(
                                                  color:
                                                      scheme.primaryContainer,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .add_photo_alternate_rounded,
                                                  color: scheme.primary,
                                                  size: 26,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'Upload item photo',
                                                style: textTheme.titleSmall,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Tap to pick from Gallery or Camera',
                                                style: textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 2. Core Requested Item Fields Card
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 55),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Item Details', style: textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.md),

                            // Name
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Item name *',
                                hintText: 'e.g. Organic Honey Jar',
                                prefixIcon: Icon(Icons.inventory_2_outlined),
                              ),
                              validator: (String? v) =>
                                  Validators.required(v, 'Item name'),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // Category + inline Add Category button
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: DropdownButtonFormField<String?>(
                                    initialValue: controller.categories.any(
                                      (Category c) => c.id == _categoryId,
                                    )
                                        ? _categoryId
                                        : null,
                                    decoration: const InputDecoration(
                                      labelText: 'Category',
                                      prefixIcon:
                                          Icon(Icons.label_outline_rounded),
                                    ),
                                    isExpanded: true,
                                    items: <DropdownMenuItem<String?>>[
                                      const DropdownMenuItem<String?>(
                                        value: null,
                                        child: Text('Uncategorized'),
                                      ),
                                      ...controller.categories.map(
                                        (Category c) =>
                                            DropdownMenuItem<String?>(
                                          value: c.id,
                                          child: Text(c.name),
                                        ),
                                      ),
                                    ],
                                    onChanged: (String? v) =>
                                        setState(() => _categoryId = v),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'New category',
                                  onPressed: () async {
                                    await showCategoryFormSheet(
                                      context: context,
                                      controller: controller,
                                    );
                                  },
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // Quantity & Unit
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (!_isEditing) ...<Widget>[
                                  Expanded(
                                    flex: 3,
                                    child: TextFormField(
                                      controller: _qtyController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: <TextInputFormatter>[
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Quantity *',
                                        prefixIcon: Icon(Icons.numbers_rounded),
                                      ),
                                      validator: (String? v) =>
                                          Validators.nonNegativeInt(
                                        v,
                                        'Quantity',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                ],
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<String>(
                                    initialValue:
                                        AppConstants.defaultUnits.contains(_unit)
                                            ? _unit
                                            : 'pcs',
                                    decoration: const InputDecoration(
                                      labelText: 'Unit',
                                    ),
                                    items: AppConstants.defaultUnits
                                        .map(
                                          (String u) =>
                                              DropdownMenuItem<String>(
                                            value: u,
                                            child: Text(u),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (String? v) {
                                      if (v != null) setState(() => _unit = v);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            if (_isEditing) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                'Current stock: ${widget.existing!.quantity} ${widget.existing!.unit} (adjust via Stock Movements to keep your audit ledger accurate).',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.sm),

                            // Location
                            TextFormField(
                              controller: _locationController,
                              decoration: const InputDecoration(
                                labelText: 'Location',
                                hintText: 'e.g. Aisle A · Shelf 2',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // Expiry Date
                            InkWell(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              onTap: () async {
                                final DateTime now = DateTime.now();
                                final DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: _expiryDate ??
                                      now.add(const Duration(days: 90)),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(now.year + 15),
                                );
                                if (picked != null) {
                                  setState(() => _expiryDate = picked);
                                }
                              },
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Expiry date',
                                  prefixIcon:
                                      const Icon(Icons.event_busy_outlined),
                                  suffixIcon: _expiryDate != null
                                      ? IconButton(
                                          tooltip: 'Clear expiry date',
                                          onPressed: () => setState(
                                            () => _expiryDate = null,
                                          ),
                                          icon: const Icon(Icons.close_rounded),
                                        )
                                      : const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 18,
                                        ),
                                ),
                                child: Text(
                                  _expiryDate != null
                                      ? DateFormatter.shortDate(_expiryDate!)
                                      : 'Select expiry date (optional)',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: _expiryDate != null
                                        ? null
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 3. Optional Advanced Details (SKU, Pricing, Supplier, Notes)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 100),
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            initiallyExpanded: _isEditing,
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            leading: Icon(
                              Icons.tune_rounded,
                              color: scheme.primary,
                            ),
                            title: Text(
                              'SKU, Pricing & Supplier (Optional)',
                              style: textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              'SKU auto-generates if left empty',
                              style: textTheme.bodySmall,
                            ),
                            children: <Widget>[
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextFormField(
                                      controller: _skuController,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      decoration: const InputDecoration(
                                        labelText: 'SKU',
                                        hintText: 'Auto if blank',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _barcodeController,
                                      decoration: const InputDecoration(
                                        labelText: 'Barcode',
                                        hintText: 'EAN / UPC',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextFormField(
                                      controller: _costController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                      decoration: InputDecoration(
                                        labelText: 'Cost price',
                                        prefixText: '$symbol ',
                                      ),
                                      validator: (String? v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return null;
                                        }
                                        return Validators.nonNegativeNumber(
                                          v,
                                          'Cost price',
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _sellController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                      decoration: InputDecoration(
                                        labelText: 'Selling price',
                                        prefixText: '$symbol ',
                                      ),
                                      validator: (String? v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return null;
                                        }
                                        return Validators.nonNegativeNumber(
                                          v,
                                          'Selling price',
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              if (sell > 0) ...<Widget>[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Unit profit: ${CurrencyFormatter.format(sell - cost, symbol: symbol)}  ·  Margin: ${CurrencyFormatter.formatPercent(margin)}',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: margin >= 0
                                          ? AppColors.success
                                          : AppColors.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.sm),
                              TextFormField(
                                controller: _reorderController,
                                keyboardType: TextInputType.number,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Low-stock reorder point',
                                  prefixIcon: Icon(
                                    Icons.notifications_active_outlined,
                                  ),
                                ),
                                validator: (String? v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return null;
                                  }
                                  return Validators.nonNegativeInt(
                                    v,
                                    'Reorder point',
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: DropdownButtonFormField<String?>(
                                      initialValue: controller.suppliers.any(
                                        (Supplier s) => s.id == _supplierId,
                                      )
                                          ? _supplierId
                                          : null,
                                      decoration: const InputDecoration(
                                        labelText: 'Supplier',
                                      ),
                                      isExpanded: true,
                                      items: <DropdownMenuItem<String?>>[
                                        const DropdownMenuItem<String?>(
                                          value: null,
                                          child: Text('None'),
                                        ),
                                        ...controller.suppliers.map(
                                          (Supplier s) =>
                                              DropdownMenuItem<String?>(
                                            value: s.id,
                                            child: Text(s.name),
                                          ),
                                        ),
                                      ],
                                      onChanged: (String? v) =>
                                          setState(() => _supplierId = v),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'New supplier',
                                    onPressed: () async {
                                      await showSupplierFormSheet(
                                        context: context,
                                        controller: controller,
                                      );
                                    },
                                    icon:
                                        const Icon(Icons.add_circle_outline),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextFormField(
                                controller: _descController,
                                maxLines: 3,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: const InputDecoration(
                                  labelText: 'Description / notes',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    if (_error != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.dangerContainerDark
                              : AppColors.dangerContainerLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.danger.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _error!,
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? const Color(0xFFF28B82)
                                : AppColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(
                        _saving
                            ? 'Saving...'
                            : _isEditing
                                ? 'Save Changes'
                                : 'Add Item to Inventory',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
