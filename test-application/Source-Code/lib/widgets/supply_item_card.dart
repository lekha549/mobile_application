import 'package:flutter/material.dart';

import '../core/utils/date_utils.dart';
import '../models/supply_item.dart';
import 'status_badge.dart';

/// Actions available from a supply card quick menu.
enum SupplyCardAction { edit, receive, use, move }

/// Card representing one supply inventory record with status and stock bar.
class SupplyItemCard extends StatelessWidget {
  const SupplyItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onDecrement,
    this.onIncrement,
    this.onAction,
  });

  final SupplyItem item;
  final VoidCallback onTap;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final ValueChanged<SupplyCardAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = item.status;
    final accent = statusAccentColor(context, status);

    return Semantics(
      label: statusSemanticsLabel(item),
      button: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withAlpha(140),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.category.icon,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              item.category.label,
                              if (item.storage.trim().isNotEmpty)
                                item.storage.trim(),
                              if (item.location.trim().isNotEmpty)
                                item.location.trim(),
                            ].join(' • '),
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: status, compact: true),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: item.fillRatio,
                    minHeight: 6,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${item.quantity} ${item.unit}',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            'Min ${item.minThreshold}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (item.expiryDate != null)
                            Text(
                              StockaDateUtils.formatRelativeExpiry(
                                item.expiryDate!,
                              ),
                              style: textTheme.bodySmall?.copyWith(
                                color: status == StockStatus.expired ||
                                        status == StockStatus.expiringSoon
                                    ? accent
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: status == StockStatus.expired ||
                                        status == StockStatus.expiringSoon
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (onDecrement != null && onIncrement != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _QuickAdjustButton(
                            icon: Icons.remove,
                            tooltip: 'Decrease quantity',
                            onPressed: item.quantity > 0 ? onDecrement : null,
                          ),
                          const SizedBox(width: 6),
                          _QuickAdjustButton(
                            icon: Icons.add,
                            tooltip: 'Increase quantity',
                            onPressed: onIncrement,
                          ),
                          if (onAction != null)
                            PopupMenuButton<SupplyCardAction>(
                              tooltip: 'Edit or adjust stock',
                              icon: const Icon(Icons.more_vert, size: 20),
                              onSelected: onAction,
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: SupplyCardAction.edit,
                                  child: ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(Icons.edit_outlined),
                                    title: Text('Edit record'),
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: SupplyCardAction.receive,
                                  child: ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(Icons.move_to_inbox_outlined),
                                    title: Text('Receive stock'),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: SupplyCardAction.use,
                                  enabled: item.quantity > 0,
                                  child: const ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(Icons.trending_down),
                                    title: Text('Use stock'),
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: SupplyCardAction.move,
                                  child: ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(Icons.swap_horiz_outlined),
                                    title: Text('Move supply'),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAdjustButton extends StatelessWidget {
  const _QuickAdjustButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton.outlined(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      style: IconButton.styleFrom(
        side: BorderSide(color: colorScheme.outlineVariant),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
