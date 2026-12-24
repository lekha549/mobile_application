import 'package:flutter/material.dart';

import '../core/theme/status_colors.dart';
import '../core/utils/date_utils.dart';
import '../data/stocka_controller.dart';
import '../models/inventory_log_entry.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/settings_sheet.dart';
import 'item_detail_screen.dart';

/// Chronological audit trail of inventory updates with action filter chips.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.controller,
  });

  final StockaController controller;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  LogActionType? _selectedAction;

  @override
  Widget build(BuildContext context) {
    final statusColors = StatusColors.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final logs = widget.controller.logs.where((entry) {
          if (_selectedAction == null) return true;
          return entry.action == _selectedAction;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Activity Log'),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => SettingsSheet.show(context, widget.controller),
              ),
            ],
          ),
          body: Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedAction == null,
                        onSelected: (_) =>
                            setState(() => _selectedAction = null),
                      ),
                    ),
                    ...LogActionType.values.map(
                      (action) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(action.icon, size: 16),
                          label: Text(action.label),
                          selected: _selectedAction == action,
                          onSelected: (selected) {
                            setState(
                              () => _selectedAction = selected ? action : null,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: logs.isEmpty
                    ? EmptyStateView(
                        icon: Icons.history_outlined,
                        title: _selectedAction == null
                            ? 'No activity recorded yet'
                            : 'No matching activity',
                        message: _selectedAction == null
                            ? 'Every item added, restocked, used, or edited '
                                'will be logged here automatically.'
                            : 'Try clearing the action filter to view all entries.',
                        actionLabel:
                            _selectedAction == null ? null : 'Show all',
                        onAction: _selectedAction == null
                            ? null
                            : () => setState(() => _selectedAction = null),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: logs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final entry = logs[index];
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
                          final itemExists =
                              widget.controller.findItemById(entry.itemId) !=
                                  null;
                          final routeLine = entry.hasLocationChange
                              ? '\n${entry.fromLocation.isEmpty ? 'Unspecified' : entry.fromLocation}'
                                  ' → '
                                  '${entry.toLocation.isEmpty ? 'Unspecified' : entry.toLocation}'
                              : '';

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              onTap: itemExists
                                  ? () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => ItemDetailScreen(
                                            controller: widget.controller,
                                            itemId: entry.itemId,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                              leading: CircleAvatar(
                                backgroundColor: bg,
                                foregroundColor: fg,
                                child: Icon(entry.action.icon, size: 20),
                              ),
                              title: Text(
                                entry.itemName,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                entry.actorName.isNotEmpty
                                    ? '${entry.note}$routeLine\n'
                                        '${StockaDateUtils.formatDateTime(entry.timestamp)}'
                                        ' • ${entry.actorName}'
                                        '${entry.actorRole.isNotEmpty ? ' (${entry.actorRole})' : ''}'
                                    : '${entry.note}$routeLine\n'
                                        '${StockaDateUtils.formatDateTime(entry.timestamp)}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              isThreeLine: true,
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    deltaText,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: fg,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'Qty ${entry.resultingQuantity}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
