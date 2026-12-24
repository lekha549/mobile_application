import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../data/stocka_controller.dart';
import '../models/supply_item.dart';
import '../screens/item_detail_screen.dart';

/// Shared dialogs for receiving, using, and moving supply quantities.
class StockMovementDialogs {
  StockMovementDialogs._();

  static Future<void> showReceive(
    BuildContext context,
    StockaController controller,
    SupplyItem item,
  ) async {
    final result = await showDialog<(int, String)>(
      context: context,
      builder: (_) => _QuantityMovementDialog(
        title: 'Receive stock',
        actionLabel: 'Receive',
        item: item,
        isIncoming: true,
        noteHint: 'Delivery source, donor, or PO reference',
      ),
    );
    if (result == null || !context.mounted) return;

    final updated = await controller.receiveStock(
      item.id,
      result.$1,
      note: result.$2.isEmpty ? null : result.$2,
    );
    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Received +${result.$1} ${item.unit}. '
            'Current quantity: ${updated.quantity} ${item.unit}.',
          ),
        ),
      );
    }
  }

  static Future<void> showUse(
    BuildContext context,
    StockaController controller,
    SupplyItem item,
  ) async {
    if (item.quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No stock available to use.')),
      );
      return;
    }

    final result = await showDialog<(int, String)>(
      context: context,
      builder: (_) => _QuantityMovementDialog(
        title: 'Use stock',
        actionLabel: 'Record use',
        item: item,
        isIncoming: false,
        noteHint: 'Incident, team, or recipient',
      ),
    );
    if (result == null || !context.mounted) return;

    final updated = await controller.useStock(
      item.id,
      result.$1,
      note: result.$2.isEmpty ? null : result.$2,
    );
    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Used ${result.$1} ${item.unit}. '
            'Current quantity: ${updated.quantity} ${item.unit}.',
          ),
        ),
      );
    }
  }

  static Future<void> showMove(
    BuildContext context,
    StockaController controller,
    SupplyItem item,
  ) async {
    final outcome = await showDialog<MoveItemResult>(
      context: context,
      builder: (_) => _MoveItemDialog(
        controller: controller,
        item: item,
      ),
    );
    if (outcome == null || !outcome.isSuccess || !context.mounted) return;

    final source = outcome.sourceItem!;
    final destination = outcome.destinationItem;
    final message = outcome.relocatedInPlace
        ? 'Moved to ${source.fullLocationLabel}. '
            'Current quantity: ${source.quantity} ${source.unit}.'
        : destination != null
            ? 'Moved ${outcome.movedQuantity} ${source.unit} to '
                '${destination.fullLocationLabel}. '
                'Remaining here: ${source.quantity} ${source.unit}.'
            : 'Moved ${outcome.movedQuantity} ${source.unit} out. '
                'Remaining here: ${source.quantity} ${source.unit}.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: destination != null
            ? SnackBarAction(
                label: 'View',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ItemDetailScreen(
                        controller: controller,
                        itemId: destination.id,
                      ),
                    ),
                  );
                },
              )
            : null,
      ),
    );
  }
}

class _QuantityMovementDialog extends StatefulWidget {
  const _QuantityMovementDialog({
    required this.title,
    required this.actionLabel,
    required this.item,
    required this.isIncoming,
    required this.noteHint,
  });

  final String title;
  final String actionLabel;
  final SupplyItem item;
  final bool isIncoming;
  final String noteHint;

  @override
  State<_QuantityMovementDialog> createState() =>
      _QuantityMovementDialogState();
}

class _QuantityMovementDialogState extends State<_QuantityMovementDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final qty = int.tryParse(_amountController.text.trim());
    if (qty == null || qty <= 0) {
      setState(() => _errorText = 'Enter a whole number greater than 0.');
      return;
    }
    if (!widget.isIncoming && qty > widget.item.quantity) {
      setState(
        () => _errorText =
            'Only ${widget.item.quantity} ${widget.item.unit} currently on hand.',
      );
      return;
    }
    Navigator.of(context).pop((qty, _noteController.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final parsed = int.tryParse(_amountController.text.trim());
    final previewQty = (parsed != null && parsed > 0)
        ? (widget.isIncoming
            ? widget.item.quantity + parsed
            : (widget.item.quantity - parsed).clamp(0, 1000000))
        : null;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Current quantity: ${widget.item.quantity} ${widget.item.unit}',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              onChanged: (_) => setState(() => _errorText = null),
              decoration: InputDecoration(
                labelText: 'Quantity (${widget.item.unit}) *',
                hintText: 'e.g. 5',
                errorText: _errorText,
              ),
            ),
            if (previewQty != null) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'New quantity: $previewQty ${widget.item.unit}',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Note (optional)',
                hintText: widget.noteHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.actionLabel),
        ),
      ],
    );
  }
}

class _MoveItemDialog extends StatefulWidget {
  const _MoveItemDialog({
    required this.controller,
    required this.item,
  });

  final StockaController controller;
  final SupplyItem item;

  @override
  State<_MoveItemDialog> createState() => _MoveItemDialogState();
}

class _MoveItemDialogState extends State<_MoveItemDialog> {
  late final TextEditingController _storageController;
  late final TextEditingController _locationController;
  late final TextEditingController _quantityController;
  final TextEditingController _noteController = TextEditingController();
  bool _transferToDestination = true;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _storageController = TextEditingController(text: widget.item.storage);
    _locationController = TextEditingController(text: widget.item.location);
    _quantityController = TextEditingController(text: '${widget.item.quantity}');
  }

  @override
  void dispose() {
    _storageController.dispose();
    _locationController.dispose();
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    int? moveQty;
    if (widget.item.quantity > 0) {
      moveQty = int.tryParse(_quantityController.text.trim());
      if (moveQty == null || moveQty <= 0) {
        setState(() => _errorText = 'Enter a whole number greater than 0.');
        return;
      }
      if (moveQty > widget.item.quantity) {
        setState(
          () => _errorText =
              'Cannot move more than ${widget.item.quantity} ${widget.item.unit}.',
        );
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final outcome = await widget.controller.moveItem(
      widget.item.id,
      newStorage: _storageController.text,
      newLocation: _locationController.text,
      moveQuantity: moveQty,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      transferToDestination: _transferToDestination,
    );

    if (!mounted) return;
    if (!outcome.isSuccess) {
      setState(() {
        _isSaving = false;
        _errorText = outcome.errorMessage;
      });
      return;
    }

    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final parsedQty = int.tryParse(_quantityController.text.trim());
    final isPartialMove = item.quantity > 0 &&
        parsedQty != null &&
        parsedQty > 0 &&
        parsedQty < item.quantity;
    final remainingHere =
        isPartialMove ? item.quantity - parsedQty : item.quantity;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: const Text('Move supply'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Current: ${item.quantity} ${item.unit} • ${item.fullLocationLabel}',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _storageController,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _errorText = null),
              decoration: const InputDecoration(
                labelText: 'New storage',
                hintText: 'e.g. Shelf 2, Wall Cabinet',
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
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      _storageController.text = storage;
                      _errorText = null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _errorText = null),
              decoration: const InputDecoration(
                labelText: 'New location',
                hintText: 'e.g. Main Hall, West Shelter',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            if (item.quantity > 0) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() => _errorText = null),
                decoration: InputDecoration(
                  labelText: 'Quantity to move (${item.unit})',
                  helperText: 'Keep ${item.quantity} to relocate entire record',
                ),
              ),
            ],
            if (isPartialMove) ...[
              const SizedBox(height: 4),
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
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isPartialMove
                    ? 'Current quantity here after move: $remainingHere ${item.unit}'
                        '${_transferToDestination ? ' • Destination: +$parsedQty ${item.unit}' : ''}'
                    : 'Current quantity after move: ${item.quantity} ${item.unit}',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Reason for relocating supplies',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: const Text('Move'),
        ),
      ],
    );
  }
}
