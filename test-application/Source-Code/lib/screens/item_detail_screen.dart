import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/status_colors.dart';
import '../core/utils/date_utils.dart';
import '../data/stocka_controller.dart';
import '../models/inventory_log_entry.dart';
import '../models/supply_item.dart';
import '../widgets/status_badge.dart';
import 'item_form_screen.dart';

enum _HistoryFilter {
  all('All'),
  received('Received'),
  used('Used'),
  moved('Moved');

  const _HistoryFilter(this.label);

  final String label;

  bool matches(LogActionType action) {
    return switch (this) {
      _HistoryFilter.all => true,
      _HistoryFilter.received =>
        action == LogActionType.received ||
            action == LogActionType.restocked ||
            action == LogActionType.added,
      _HistoryFilter.used => action == LogActionType.used,
      _HistoryFilter.moved => action == LogActionType.moved,
    };
  }
}

/// Detailed view for a single supply record showing live current quantity,
/// Receive / Use / Move actions, movement totals, and per-item history.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.controller,
    required this.itemId,
  });

  final StockaController controller;
  final String itemId;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  _HistoryFilter _historyFilter = _HistoryFilter.all;

  Future<void> _confirmDelete(BuildContext context, SupplyItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove supply record?'),
        content: Text(
          'Delete "${item.name}" (${item.quantity} ${item.unit}) from '
          'inventory? A removal entry will remain in the Activity log.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await widget.controller.deleteItem(item.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${item.name}".')),
        );
      }
    }
  }

  Future<void> _showReceiveDialog(BuildContext context, SupplyItem item) async {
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

    final updated = await widget.controller.receiveStock(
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

  Future<void> _showUseDialog(BuildContext context, SupplyItem item) async {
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

    final updated = await widget.controller.useStock(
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

  Future<void> _showMoveDialog(BuildContext context, SupplyItem item) async {
    final outcome = await showDialog<MoveItemResult>(
      context: context,
      builder: (_) => _MoveItemDialog(
        controller: widget.controller,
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
                        controller: widget.controller,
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = StatusColors.of(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final item = widget.controller.findItemById(widget.itemId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Supply Detail')),
            body: const Center(child: Text('This item is no longer available.')),
          );
        }

        final itemLogs = widget.controller.logsForItem(item.id);
        final filteredLogs = itemLogs
            .where((entry) => _historyFilter.matches(entry.action))
            .toList();

        var totalReceived = 0;
        var totalUsed = 0;
        var moveCount = 0;
        for (final entry in itemLogs) {
          if ((entry.action == LogActionType.received ||
                  entry.action == LogActionType.restocked ||
                  entry.action == LogActionType.added) &&
              entry.delta > 0) {
            totalReceived += entry.delta;
          } else if (entry.action == LogActionType.moved && entry.delta > 0) {
            totalReceived += entry.delta;
            moveCount++;
          } else if (entry.action == LogActionType.used && entry.delta < 0) {
            totalUsed += entry.delta.abs();
          } else if (entry.action == LogActionType.moved) {
            moveCount++;
          }
        }

        final status = item.status;
        final accent = statusAccentColor(context, status);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Supply Detail'),
            actions: [
              IconButton(
                tooltip: 'Edit record',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ItemFormScreen(
                        controller: widget.controller,
                        existingItem: item,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Remove record',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, item),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer.withAlpha(150),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              item.category.icon,
                              color: colorScheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  item.category.label,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge(status: status),
                          Chip(
                            avatar: const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                            ),
                            label: Text(item.fullLocationLabel),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'CURRENT QUANTITY',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${item.quantity}',
                            style: textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: accent,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '${item.unit} on hand (min ${item.minThreshold})',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: item.fillRatio,
                          minHeight: 8,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _showReceiveDialog(context, item),
                              icon: const Icon(
                                Icons.move_to_inbox_outlined,
                                size: 18,
                              ),
                              label: const Text('Receive'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: item.quantity > 0
                                  ? () => _showUseDialog(context, item)
                                  : null,
                              icon: const Icon(Icons.trending_down, size: 18),
                              label: const Text('Use'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showMoveDialog(context, item),
                              icon: const Icon(
                                Icons.swap_horiz_outlined,
                                size: 18,
                              ),
                              label: const Text('Move'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: item.quantity > 0
                                  ? () => widget.controller.useStock(item.id, 1)
                                  : null,
                              icon: const Icon(Icons.remove, size: 18),
                              label: const Text('Use 1'),
                            ),
                          ),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () =>
                                  widget.controller.receiveStock(item.id, 1),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Receive 1'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MovementStat(
                          label: 'Received',
                          value: '+$totalReceived',
                          subtitle: item.unit,
                          color: statusColors.ok,
                          icon: Icons.move_to_inbox_outlined,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 44,
                        color: colorScheme.outlineVariant,
                      ),
                      Expanded(
                        child: _MovementStat(
                          label: 'Used',
                          value: '-$totalUsed',
                          subtitle: item.unit,
                          color: statusColors.warning,
                          icon: Icons.trending_down,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 44,
                        color: colorScheme.outlineVariant,
                      ),
                      Expanded(
                        child: _MovementStat(
                          label: 'Moved',
                          value: '$moveCount',
                          subtitle: moveCount == 1 ? 'move' : 'moves',
                          color: colorScheme.secondary,
                          icon: Icons.swap_horiz_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.shelves),
                      title: const Text('Storage'),
                      subtitle: Text(
                        item.storage.isEmpty ? 'Not specified' : item.storage,
                      ),
                      trailing: TextButton(
                        onPressed: () => _showMoveDialog(context, item),
                        child: const Text('Move'),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: const Text('Location'),
                      subtitle: Text(
                        item.location.isEmpty ? 'Not specified' : item.location,
                      ),
                      trailing: TextButton(
                        onPressed: () => _showMoveDialog(context, item),
                        child: const Text('Move'),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.event_outlined),
                      title: const Text('Expiry date'),
                      subtitle: Text(
                        item.expiryDate == null
                            ? 'No expiry tracked'
                            : '${StockaDateUtils.formatShortDate(item.expiryDate!)} '
                                '(${StockaDateUtils.formatRelativeExpiry(item.expiryDate!)})',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.notes_outlined),
                      title: const Text('Handling notes'),
                      subtitle: Text(
                        item.notes.isEmpty ? 'No notes recorded.' : item.notes,
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.update_outlined),
                      title: const Text('Last updated'),
                      subtitle: Text(
                        StockaDateUtils.formatDateTime(item.updatedAt),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quantity & Movement History',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${filteredLogs.length}',
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _HistoryFilter.values.map((filter) {
                  return ChoiceChip(
                    label: Text(filter.label),
                    selected: _historyFilter == filter,
                    onSelected: (_) {
                      setState(() => _historyFilter = filter);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (filteredLogs.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _historyFilter == _HistoryFilter.all
                          ? 'No changes logged for this item yet.'
                          : 'No ${_historyFilter.label.toLowerCase()} records '
                              'for this item yet.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < filteredLogs.length; i++) ...[
                        _ItemHistoryRow(
                          entry: filteredLogs[i],
                          unit: item.unit,
                        ),
                        if (i < filteredLogs.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MovementStat extends StatelessWidget {
  const _MovementStat({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          '$label ($subtitle)',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ItemHistoryRow extends StatelessWidget {
  const _ItemHistoryRow({
    required this.entry,
    required this.unit,
  });

  final InventoryLogEntry entry;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final statusColors = StatusColors.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (fg, bg) = switch (entry.action) {
      LogActionType.added ||
      LogActionType.received ||
      LogActionType.restocked => (
          statusColors.ok,
          statusColors.okContainer,
        ),
      LogActionType.used => (
          statusColors.warning,
          statusColors.warningContainer,
        ),
      LogActionType.moved => (
          colorScheme.secondary,
          colorScheme.secondaryContainer,
        ),
      LogActionType.removed => (
          statusColors.danger,
          statusColors.dangerContainer,
        ),
      LogActionType.edited => (
          colorScheme.primary,
          colorScheme.primaryContainer,
        ),
    };

    final deltaText = entry.delta > 0
        ? '+${entry.delta}'
        : entry.delta < 0
            ? '${entry.delta}'
            : entry.action == LogActionType.moved
                ? 'Moved'
                : 'Edit';

    final metaLine = entry.actorName.isNotEmpty
        ? '${StockaDateUtils.formatDateTime(entry.timestamp)}'
            ' • ${entry.actorName}'
            '${entry.actorRole.isNotEmpty ? ' (${entry.actorRole})' : ''}'
        : StockaDateUtils.formatDateTime(entry.timestamp);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: bg,
            foregroundColor: fg,
            child: Icon(entry.action.icon, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.action.label,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (entry.hasLocationChange) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${entry.fromLocation.isEmpty ? 'Unspecified' : entry.fromLocation}'
                    ' → '
                    '${entry.toLocation.isEmpty ? 'Unspecified' : entry.toLocation}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  entry.note,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  metaLine,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                deltaText,
                style: textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Qty ${entry.resultingQuantity} $unit',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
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
