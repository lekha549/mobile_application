import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/status_colors.dart';
import '../core/utils/date_utils.dart';
import '../data/stocka_controller.dart';
import '../models/inventory_log_entry.dart';
import '../models/supply_item.dart';
import 'item_detail_screen.dart';

enum _EditQuantityMode {
  received('Received', Icons.move_to_inbox_outlined),
  used('Used', Icons.trending_down),
  moved('Moved', Icons.swap_horiz_outlined),
  setExact('Set Qty', Icons.edit_outlined);

  const _EditQuantityMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Form screen for adding a new supply record or editing an existing one,
/// including structured quantity adjustments when items are received, used, or
/// moved.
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
  late final TextEditingController _adjustmentController;
  late final TextEditingController _adjustmentNoteController;
  late final TextEditingController _unitController;
  late final TextEditingController _minThresholdController;
  late final TextEditingController _storageController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late SupplyCategory _category;
  DateTime? _expiryDate;
  bool _isSaving = false;
  _EditQuantityMode _quantityMode = _EditQuantityMode.setExact;
  bool _transferToDestination = true;
  String? _moveError;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null ? '${item.quantity}' : '0',
    );
    _adjustmentController = TextEditingController();
    _adjustmentNoteController = TextEditingController();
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
    _adjustmentController.dispose();
    _adjustmentNoteController.dispose();
    _unitController.dispose();
    _minThresholdController.dispose();
    _storageController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _selectQuantityMode(_EditQuantityMode mode) {
    if (_quantityMode == mode) return;
    setState(() {
      _quantityMode = mode;
      _moveError = null;
      if (mode == _EditQuantityMode.moved && widget.existingItem != null) {
        _adjustmentController.text = '${widget.existingItem!.quantity}';
      } else if (mode == _EditQuantityMode.received ||
          mode == _EditQuantityMode.used) {
        _adjustmentController.clear();
      }
    });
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
    if (_isSaving) return;
    setState(() => _moveError = null);

    if (!_formKey.currentState!.validate()) return;

    final minThreshold = int.parse(_minThresholdController.text.trim());

    if (!_isEditing) {
      setState(() => _isSaving = true);
      final qty = int.parse(_quantityController.text.trim());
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
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Supply record added.')),
        );
      }
      return;
    }

    final existing = widget.existingItem!;
    final currentQty = existing.quantity;
    final unitLabel =
        _unitController.text.trim().isEmpty ? 'units' : _unitController.text.trim();
    final adjustmentNote = _adjustmentNoteController.text.trim();
    final effectiveNote = adjustmentNote.isEmpty ? null : adjustmentNote;

    if (_quantityMode == _EditQuantityMode.moved) {
      final newStorage = _storageController.text.trim();
      final newLocation = _locationController.text.trim();
      if (newStorage.isEmpty && newLocation.isEmpty) {
        setState(
          () => _moveError = 'Enter a destination storage or location below.',
        );
        return;
      }
      final sameStorage =
          newStorage.toLowerCase() == existing.storage.trim().toLowerCase();
      final sameLocation =
          newLocation.toLowerCase() == existing.location.trim().toLowerCase();
      if (sameStorage && sameLocation) {
        setState(
          () => _moveError =
              'Update Storage or Location below to move this item.',
        );
        return;
      }

      final moveQty = currentQty == 0
          ? 0
          : (int.tryParse(_adjustmentController.text.trim()) ?? currentQty);
      final isFullMove = currentQty == 0 || moveQty == currentQty;

      setState(() => _isSaving = true);

      if (isFullMove) {
        final updated = existing.copyWith(
          name: _nameController.text,
          category: _category,
          quantity: currentQty,
          unit: _unitController.text,
          minThreshold: minThreshold,
          storage: newStorage,
          location: newLocation,
          expiryDate: _expiryDate,
          clearExpiryDate: _expiryDate == null,
          notes: _notesController.text,
        );
        await widget.controller.updateItem(
          updated,
          note: effectiveNote,
          actionOverride: LogActionType.moved,
        );
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Moved to ${updated.fullLocationLabel}. '
                'Current quantity: $currentQty $unitLabel.',
              ),
            ),
          );
        }
        return;
      }

      // Partial move: update non-location metadata silently first, then execute move.
      final metadataChanged =
          _nameController.text.trim() != existing.name.trim() ||
              _category != existing.category ||
              unitLabel != existing.unit.trim() ||
              minThreshold != existing.minThreshold ||
              _expiryDate != existing.expiryDate ||
              _notesController.text.trim() != existing.notes.trim();
      if (metadataChanged) {
        final metadataUpdated = existing.copyWith(
          name: _nameController.text,
          category: _category,
          unit: _unitController.text,
          minThreshold: minThreshold,
          expiryDate: _expiryDate,
          clearExpiryDate: _expiryDate == null,
          notes: _notesController.text,
        );
        await widget.controller.updateItem(metadataUpdated, logChange: false);
      }

      final outcome = await widget.controller.moveItem(
        existing.id,
        newStorage: newStorage,
        newLocation: newLocation,
        moveQuantity: moveQty,
        note: effectiveNote,
        transferToDestination: _transferToDestination,
      );

      if (!mounted) return;
      if (!outcome.isSuccess) {
        setState(() {
          _isSaving = false;
          _moveError = outcome.errorMessage;
        });
        return;
      }

      final dest = outcome.destinationItem;
      final source = outcome.sourceItem!;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            dest != null
                ? 'Moved ${outcome.movedQuantity} $unitLabel to '
                    '${dest.fullLocationLabel}. '
                    'Remaining here: ${source.quantity} $unitLabel.'
                : 'Moved ${outcome.movedQuantity} $unitLabel out. '
                    'Remaining here: ${source.quantity} $unitLabel.',
          ),
          action: dest != null
              ? SnackBarAction(
                  label: 'View',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ItemDetailScreen(
                          controller: widget.controller,
                          itemId: dest.id,
                        ),
                      ),
                    );
                  },
                )
              : null,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    int nextQty = currentQty;
    LogActionType action = LogActionType.edited;

    switch (_quantityMode) {
      case _EditQuantityMode.setExact:
        nextQty = int.parse(_quantityController.text.trim());
        action = LogActionType.edited;
      case _EditQuantityMode.received:
        final delta = int.tryParse(_adjustmentController.text.trim()) ?? 0;
        nextQty = (currentQty + delta).clamp(0, 1000000);
        action = delta > 0 ? LogActionType.received : LogActionType.edited;
      case _EditQuantityMode.used:
        final delta = int.tryParse(_adjustmentController.text.trim()) ?? 0;
        nextQty = (currentQty - delta).clamp(0, 1000000);
        action = delta > 0 ? LogActionType.used : LogActionType.edited;
      case _EditQuantityMode.moved:
        break;
    }

    final updated = existing.copyWith(
      name: _nameController.text,
      category: _category,
      quantity: nextQty,
      unit: _unitController.text,
      minThreshold: minThreshold,
      storage: _storageController.text,
      location: _locationController.text,
      expiryDate: _expiryDate,
      clearExpiryDate: _expiryDate == null,
      notes: _notesController.text,
    );
    await widget.controller.updateItem(
      updated,
      note: effectiveNote,
      actionOverride: action,
    );

    if (mounted) {
      Navigator.of(context).pop();
      final msg = switch (action) {
        LogActionType.received =>
          'Received +${nextQty - currentQty} $unitLabel. Current quantity: $nextQty $unitLabel.',
        LogActionType.used =>
          'Used ${currentQty - nextQty} $unitLabel. Current quantity: $nextQty $unitLabel.',
        _ => 'Supply record updated.',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Widget _buildEditQuantitySection(BuildContext context) {
    final existing = widget.existingItem!;
    final currentQty = existing.quantity;
    final unitLabel =
        _unitController.text.trim().isEmpty ? existing.unit : _unitController.text.trim();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = StatusColors.of(context);

    final parsedAdjust = int.tryParse(_adjustmentController.text.trim()) ?? 0;
    final parsedExact =
        int.tryParse(_quantityController.text.trim()) ?? currentQty;

    String previewText;
    Color previewBg;
    Color previewFg;

    switch (_quantityMode) {
      case _EditQuantityMode.received:
        final next = (currentQty + (parsedAdjust > 0 ? parsedAdjust : 0))
            .clamp(0, 1000000);
        previewText = parsedAdjust > 0
            ? 'New quantity: $currentQty + $parsedAdjust = $next $unitLabel'
            : 'Current quantity: $currentQty $unitLabel';
        previewBg = statusColors.okContainer;
        previewFg = statusColors.ok;
      case _EditQuantityMode.used:
        final clampedUsed =
            parsedAdjust > 0 ? parsedAdjust.clamp(0, currentQty) : 0;
        final next = currentQty - clampedUsed;
        previewText = parsedAdjust > 0 && parsedAdjust <= currentQty
            ? 'New quantity: $currentQty − $parsedAdjust = $next $unitLabel'
            : parsedAdjust > currentQty
                ? 'Only $currentQty $unitLabel currently on hand'
                : 'Current quantity: $currentQty $unitLabel';
        previewBg = parsedAdjust > currentQty
            ? statusColors.dangerContainer
            : statusColors.warningContainer;
        previewFg = parsedAdjust > currentQty
            ? statusColors.danger
            : statusColors.warning;
      case _EditQuantityMode.moved:
        final isPartial =
            currentQty > 0 && parsedAdjust > 0 && parsedAdjust < currentQty;
        final remaining = isPartial ? currentQty - parsedAdjust : currentQty;
        previewText = currentQty == 0
            ? 'Relocating empty record (0 $unitLabel)'
            : isPartial
                ? 'Remaining here: $remaining $unitLabel'
                    '${_transferToDestination ? ' • Destination: +$parsedAdjust $unitLabel' : ''}'
                : 'Current quantity after move: $currentQty $unitLabel';
        previewBg = colorScheme.secondaryContainer;
        previewFg = colorScheme.onSecondaryContainer;
      case _EditQuantityMode.setExact:
        final delta = parsedExact - currentQty;
        final deltaLabel = delta > 0
            ? '+$delta'
            : delta < 0
                ? '$delta'
                : 'no change';
        previewText = 'New quantity: $parsedExact $unitLabel ($deltaLabel)';
        previewBg = colorScheme.surfaceContainerHighest;
        previewFg = colorScheme.onSurface;
    }

    final isPartialMove = _quantityMode == _EditQuantityMode.moved &&
        currentQty > 0 &&
        parsedAdjust > 0 &&
        parsedAdjust < currentQty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Quantity Adjustment',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Current: $currentQty $unitLabel',
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _EditQuantityMode.values.map((mode) {
                return ChoiceChip(
                  avatar: Icon(mode.icon, size: 16),
                  label: Text(mode.label),
                  selected: _quantityMode == mode,
                  onSelected: (_) => _selectQuantityMode(mode),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            if (_quantityMode == _EditQuantityMode.setExact)
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'New quantity ($unitLabel) *',
                ),
                validator: (value) {
                  final parsed = int.tryParse((value ?? '').trim());
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or more.';
                  }
                  return null;
                },
              )
            else if (_quantityMode == _EditQuantityMode.received)
              TextFormField(
                controller: _adjustmentController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Quantity received ($unitLabel)',
                  hintText: 'Leave blank if only editing details',
                  prefixIcon: const Icon(Icons.add),
                ),
                validator: (value) {
                  final raw = (value ?? '').trim();
                  if (raw.isEmpty) return null;
                  final parsed = int.tryParse(raw);
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or more.';
                  }
                  return null;
                },
              )
            else if (_quantityMode == _EditQuantityMode.used)
              TextFormField(
                controller: _adjustmentController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Quantity used ($unitLabel)',
                  hintText: 'Leave blank if only editing details',
                  prefixIcon: const Icon(Icons.remove),
                ),
                validator: (value) {
                  final raw = (value ?? '').trim();
                  if (raw.isEmpty) return null;
                  final parsed = int.tryParse(raw);
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or more.';
                  }
                  if (parsed > currentQty) {
                    return 'Only $currentQty $unitLabel currently on hand.';
                  }
                  return null;
                },
              )
            else if (currentQty > 0) ...[
              TextFormField(
                controller: _adjustmentController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() => _moveError = null),
                decoration: InputDecoration(
                  labelText: 'Quantity to move ($unitLabel)',
                  helperText:
                      'Keep $currentQty to relocate entire record. Update Storage/Location below.',
                  prefixIcon: const Icon(Icons.swap_horiz_outlined),
                ),
                validator: (value) {
                  final parsed = int.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a whole number greater than 0.';
                  }
                  if (parsed > currentQty) {
                    return 'Cannot move more than $currentQty $unitLabel.';
                  }
                  return null;
                },
              ),
              if (isPartialMove)
                CheckboxListTile(
                  value: _transferToDestination,
                  onChanged: (value) {
                    setState(() => _transferToDestination = value ?? true);
                  },
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Create or update record at destination',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
            ] else
              Text(
                'Update Storage or Location below to assign this empty record.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                previewText,
                style: textTheme.labelLarge?.copyWith(
                  color: previewFg,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (_moveError != null) ...[
              const SizedBox(height: 8),
              Text(
                _moveError!,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextFormField(
              controller: _adjustmentNoteController,
              decoration: InputDecoration(
                labelText: 'Adjustment note (optional)',
                hintText: switch (_quantityMode) {
                  _EditQuantityMode.received => 'Delivery source or donor',
                  _EditQuantityMode.used => 'Incident, team, or recipient',
                  _EditQuantityMode.moved => 'Reason for relocating supplies',
                  _EditQuantityMode.setExact => 'Reason for count correction',
                },
              ),
            ),
          ],
        ),
      ),
    );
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
                style:
                    textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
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
              if (_isEditing) ...[
                _buildEditQuantitySection(context),
                const SizedBox(height: 16),
                TextFormField(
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
              ] else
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
                onChanged: (_) => setState(() {}),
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
                onChanged: (_) => setState(() => _moveError = null),
                decoration: InputDecoration(
                  labelText: _isEditing &&
                          _quantityMode == _EditQuantityMode.moved
                      ? 'Destination storage'
                      : 'Storage',
                  hintText: 'e.g. Shelf 2, Wall Cabinet, Blue Tote',
                  prefixIcon: const Icon(Icons.shelves),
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
                      setState(() {
                        _storageController.text = storage;
                        _moveError = null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() => _moveError = null),
                decoration: InputDecoration(
                  labelText: _isEditing &&
                          _quantityMode == _EditQuantityMode.moved
                      ? 'Destination location'
                      : 'Location',
                  hintText: 'e.g. Storage Room A, Main Hall',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading:
                      Icon(Icons.event_outlined, color: colorScheme.primary),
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
                  hintText:
                      'Rotation schedule, special handling, or contact info',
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
