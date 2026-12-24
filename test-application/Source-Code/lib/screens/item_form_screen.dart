import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../data/stocka_controller.dart';
import '../models/supply_item.dart';

/// Form screen for adding a new supply record or editing an existing one.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({
    super.key,
    required this.controller,
    this.existingItem,
  });

  final StockaController controller;
  final SupplyItem? existingItem;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitController;
  late final TextEditingController _minThresholdController;
  late final TextEditingController _storageController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late SupplyCategory _category;
  DateTime? _expiryDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null ? '${item.quantity}' : '0',
    );
    _unitController = TextEditingController(text: item?.unit ?? 'units');
    _minThresholdController = TextEditingController(
      text: item != null ? '${item.minThreshold}' : '1',
    );
    _storageController = TextEditingController(text: item?.storage ?? '');
    _locationController = TextEditingController(text: item?.location ?? '');
    _notesController = TextEditingController(text: item?.notes ?? '');
    _category = item?.category ?? SupplyCategory.water;
    _expiryDate = item?.expiryDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _minThresholdController.dispose();
    _storageController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 90)),
      firstDate: now.subtract(const Duration(days: 365 * 2)),
      lastDate: now.add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    final qty = int.parse(_quantityController.text.trim());
    final minThreshold = int.parse(_minThresholdController.text.trim());

    if (_isEditing) {
      final updated = widget.existingItem!.copyWith(
        name: _nameController.text,
        category: _category,
        quantity: qty,
        unit: _unitController.text,
        minThreshold: minThreshold,
        storage: _storageController.text,
        location: _locationController.text,
        expiryDate: _expiryDate,
        clearExpiryDate: _expiryDate == null,
        notes: _notesController.text,
      );
      await widget.controller.updateItem(updated);
    } else {
      await widget.controller.addItem(
        name: _nameController.text,
        category: _category,
        quantity: qty,
        unit: _unitController.text,
        minThreshold: minThreshold,
        storage: _storageController.text,
        location: _locationController.text,
        expiryDate: _expiryDate,
        notes: _notesController.text,
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Supply record updated.' : 'Supply record added.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Supply' : 'Add Supply'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Supply name *',
                hintText: 'e.g. Drinking Water (5L)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a supply name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Category',
              style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SupplyCategory.values.map((category) {
                return ChoiceChip(
                  avatar: Icon(category.icon, size: 16),
                  label: Text(category.label),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantity *',
                    ),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter 0 or more.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _minThresholdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Min threshold *',
                    ),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter 0 or more.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _unitController,
              decoration: const InputDecoration(
                labelText: 'Unit *',
                hintText: 'bottles, cans, kits, packs...',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a unit.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: AppConstants.commonUnits.map((unit) {
                return ActionChip(
                  label: Text(unit),
                  onPressed: () {
                    setState(() => _unitController.text = unit);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _storageController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Storage',
                hintText: 'e.g. Shelf 2, Wall Cabinet, Blue Tote',
                prefixIcon: Icon(Icons.shelves),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: AppConstants.commonStorageTypes.map((storage) {
                return ActionChip(
                  label: Text(storage),
                  onPressed: () {
                    setState(() => _storageController.text = storage);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Location',
                hintText: 'e.g. Storage Room A, Main Hall',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: Icon(Icons.event_outlined, color: colorScheme.primary),
                title: const Text('Expiry date (optional)'),
                subtitle: Text(
                  _expiryDate == null
                      ? 'Not tracked'
                      : StockaDateUtils.formatShortDate(_expiryDate!),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_expiryDate != null)
                      IconButton(
                        tooltip: 'Clear expiry date',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _expiryDate = null),
                      ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                onTap: _pickExpiryDate,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Safety / handling notes',
                hintText: 'Rotation schedule, special handling, or contact info',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: Icon(_isEditing ? Icons.save_outlined : Icons.add),
              label: Text(_isEditing ? 'Save Changes' : 'Add to Inventory'),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
