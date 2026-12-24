import 'package:flutter/material.dart';

import '../core/theme/status_colors.dart';
import '../core/utils/date_utils.dart';
import '../data/stocka_controller.dart';
import '../models/incident.dart';
import '../models/inventory_log_entry.dart';
import '../models/supply_item.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/metric_card.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/status_badge.dart';
import 'incidents_screen.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';
import 'organization_screen.dart';
import 'status_summary_screen.dart';

/// Main readiness dashboard with counts, alerts, summary shortcut, and activity.
class StatusScreen extends StatelessWidget {
  const StatusScreen({
    super.key,
    required this.controller,
    required this.onNavigateToInventory,
    required this.onNavigateToGuidance,
    required this.onNavigateToActivity,
  });

  final StockaController controller;
  final void Function({bool attentionOnly}) onNavigateToInventory;
  final VoidCallback onNavigateToGuidance;
  final VoidCallback onNavigateToActivity;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = StatusColors.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.items;
        final alerts = controller.alertItems;
        final recentLogs = controller.logs.take(3).toList();
        final readiness = controller.readinessPercentage;
        final doneSteps = controller.completedChecklistSteps;
        final totalSteps = controller.totalChecklistSteps;
        final currentUser = controller.currentUser;
        final activeIncidents = controller.activeIncidents;
        final lowStockTotal = controller.lowCount + controller.outOfStockCount;
        final expiringTotal =
            controller.expiringSoonCount + controller.expiredCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Stocka Status'),
            actions: [
              IconButton(
                tooltip: 'Copyable status summary',
                icon: const Icon(Icons.assignment_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          StatusSummaryScreen(controller: controller),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => SettingsSheet.show(context, controller),
              ),
            ],
          ),
          body: items.isEmpty
              ? EmptyStateView(
                  icon: Icons.inventory_2_outlined,
                  title: 'No supply records yet',
                  message:
                      'Start organizing water, food, medical, and lighting '
                      'supplies to track readiness before an incident.',
                  actionLabel: 'Add first item',
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ItemFormScreen(controller: controller),
                      ),
                    );
                  },
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    if (currentUser != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: colorScheme.primaryContainer,
                              foregroundColor: colorScheme.primary,
                              child: Text(
                                currentUser.initials,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Signed in as ${currentUser.fullName}',
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    currentUser.displaySubtitle,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            ActionChip(
                              avatar: Icon(
                                controller.currentOrganization == null
                                    ? Icons.vpn_key_outlined
                                    : Icons.corporate_fare_outlined,
                                size: 16,
                              ),
                              label: Text(
                                controller.currentOrganization == null
                                    ? 'Join Org'
                                    : 'Team',
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => OrganizationScreen(
                                      controller: controller,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                    _ReadinessHeroCard(
                      readinessPercentage: readiness,
                      totalItems: items.length,
                      totalUnits: controller.totalUnits,
                      attentionCount: controller.attentionCount,
                      doneSteps: doneSteps,
                      totalSteps: totalSteps,
                      onOpenSummary: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                StatusSummaryScreen(controller: controller),
                          ),
                        );
                      },
                      onOpenGuidance: onNavigateToGuidance,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Home Dashboard',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: MetricCard(
                            label: 'Total Supplies',
                            value: '${items.length}',
                            subtitle: '${controller.totalUnits} total units',
                            icon: Icons.inventory_2_outlined,
                            accentColor: colorScheme.primary,
                            accentBackground: colorScheme.primaryContainer,
                            onTap: () => onNavigateToInventory(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: MetricCard(
                            label: 'Low Stock Items',
                            value: '$lowStockTotal',
                            subtitle:
                                '${controller.outOfStockCount} out of stock',
                            icon: Icons.trending_down,
                            accentColor: statusColors.warning,
                            accentBackground: statusColors.warningContainer,
                            onTap: () =>
                                onNavigateToInventory(attentionOnly: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: MetricCard(
                            label: 'Expiring Items',
                            value: '$expiringTotal',
                            subtitle: '${controller.expiredCount} expired',
                            icon: Icons.schedule,
                            accentColor: controller.expiredCount > 0
                                ? statusColors.danger
                                : statusColors.warning,
                            accentBackground: controller.expiredCount > 0
                                ? statusColors.dangerContainer
                                : statusColors.warningContainer,
                            onTap: () =>
                                onNavigateToInventory(attentionOnly: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: MetricCard(
                            label: 'Active Incidents',
                            value: '${activeIncidents.length}',
                            subtitle:
                                '${controller.monitoringIncidentCount} monitoring',
                            icon: Icons.emergency_outlined,
                            accentColor: activeIncidents.isNotEmpty
                                ? statusColors.danger
                                : statusColors.ok,
                            accentBackground: activeIncidents.isNotEmpty
                                ? statusColors.dangerContainer
                                : statusColors.okContainer,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      IncidentsScreen(controller: controller),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Active Incidents',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => IncidentsScreen(
                                      controller: controller,
                                      openReportOnStart: true,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add_alert_outlined, size: 16),
                              label: const Text('Report'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        IncidentsScreen(controller: controller),
                                  ),
                                );
                              },
                              child: const Text('View all'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (activeIncidents.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                color: statusColors.ok,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'No active incidents right now. Tap Report '
                                  'to log an emergency or advisory.',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...activeIncidents.take(2).map(
                            (incident) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _ActiveIncidentTile(
                                incident: incident,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => IncidentsScreen(
                                        controller: controller,
                                      ),
                                    ),
                                  );
                                },
                                onResolve: () => controller
                                    .updateIncidentStatus(
                                  incident.id,
                                  IncidentStatus.resolved,
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Needs Attention',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (alerts.isNotEmpty)
                          TextButton(
                            onPressed: () =>
                                onNavigateToInventory(attentionOnly: true),
                            child: Text('View all (${alerts.length})'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (alerts.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                color: statusColors.ok,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'All supply records are healthy and within '
                                  'expiry dates.',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...alerts.take(4).map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _AlertTile(
                                item: item,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ItemDetailScreen(
                                        controller: controller,
                                        itemId: item.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Activity',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: onNavigateToActivity,
                          child: const Text('History'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (recentLogs.isEmpty)
                      Text(
                        'Updates will appear here as your team edits stock.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Card(
                        child: Column(
                          children: [
                            for (var i = 0; i < recentLogs.length; i++) ...[
                              _RecentLogRow(
                                entry: recentLogs[i],
                                onTap: controller.findItemById(
                                            recentLogs[i].itemId) !=
                                        null
                                    ? () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => ItemDetailScreen(
                                              controller: controller,
                                              itemId: recentLogs[i].itemId,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                              ),
                              if (i < recentLogs.length - 1) const Divider(),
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

class _ReadinessHeroCard extends StatelessWidget {
  const _ReadinessHeroCard({
    required this.readinessPercentage,
    required this.totalItems,
    required this.totalUnits,
    required this.attentionCount,
    required this.doneSteps,
    required this.totalSteps,
    required this.onOpenSummary,
    required this.onOpenGuidance,
  });

  final int readinessPercentage;
  final int totalItems;
  final int totalUnits;
  final int attentionCount;
  final int doneSteps;
  final int totalSteps;
  final VoidCallback onOpenSummary;
  final VoidCallback onOpenGuidance;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withAlpha(220),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Community Readiness',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary.withAlpha(220),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$readinessPercentage%',
                      style: textTheme.displaySmall?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalItems records • $totalUnits units • '
                      '$attentionCount need action',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimary.withAlpha(225),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: readinessPercentage / 100.0,
                      strokeWidth: 7,
                      backgroundColor: colorScheme.onPrimary.withAlpha(65),
                      color: colorScheme.onPrimary,
                    ),
                    Center(
                      child: Icon(
                        Icons.shield_outlined,
                        color: colorScheme.onPrimary,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onOpenSummary,
                  icon: const Icon(Icons.summarize_outlined, size: 18),
                  label: const Text('Status Summary'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenGuidance,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.onPrimary,
                    side: BorderSide(
                      color: colorScheme.onPrimary.withAlpha(160),
                    ),
                  ),
                  icon: const Icon(Icons.checklist_outlined, size: 18),
                  label: Text('Guides $doneSteps/$totalSteps'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveIncidentTile extends StatelessWidget {
  const _ActiveIncidentTile({
    required this.incident,
    required this.onTap,
    required this.onResolve,
  });

  final Incident incident;
  final VoidCallback onTap;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final statusColors = StatusColors.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: statusColors.dangerContainer,
          foregroundColor: statusColors.danger,
          child: Icon(incident.severity.icon, size: 20),
        ),
        title: Text(
          incident.title,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          incident.location.isEmpty
              ? '${incident.severity.label} severity'
              : '${incident.severity.label} • ${incident.location}',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: TextButton(
          onPressed: onResolve,
          child: const Text('Resolve'),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.item,
    required this.onTap,
  });

  final SupplyItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final status = item.status;

    final detailText = switch (status) {
      StockStatus.expired || StockStatus.expiringSoon when item.expiryDate != null =>
        '${item.quantity} ${item.unit} • '
            '${StockaDateUtils.formatRelativeExpiry(item.expiryDate!)}',
      _ =>
        '${item.quantity} ${item.unit} (minimum ${item.minThreshold})',
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(item.category.icon, color: colorScheme.primary),
        title: Text(
          item.name,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          detailText,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: StatusBadge(status: status, compact: true),
      ),
    );
  }
}

class _RecentLogRow extends StatelessWidget {
  const _RecentLogRow({
    required this.entry,
    this.onTap,
  });

  final InventoryLogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final deltaLabel = entry.delta > 0
        ? '+${entry.delta}'
        : entry.delta < 0
            ? '${entry.delta}'
            : entry.action == LogActionType.moved
                ? 'Moved'
                : 'Edit';

    return ListTile(
      dense: true,
      onTap: onTap,
      leading: Icon(entry.action.icon, size: 20, color: colorScheme.primary),
      title: Text(
        entry.itemName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${StockaDateUtils.formatDateTime(entry.timestamp)} • '
        'Qty ${entry.resultingQuantity}',
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        deltaLabel,
        style: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
