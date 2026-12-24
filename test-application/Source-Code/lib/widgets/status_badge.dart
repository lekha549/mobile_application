import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/status_colors.dart';
import '../models/supply_item.dart';

/// Pill badge displaying the computed health status of a supply item.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final StockStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.of(context);
    final (fg, bg, icon) = switch (status) {
      StockStatus.ok => (
          colors.ok,
          colors.okContainer,
          Icons.check_circle_outline,
        ),
      StockStatus.low => (
          colors.warning,
          colors.warningContainer,
          Icons.trending_down,
        ),
      StockStatus.expiringSoon => (
          colors.warning,
          colors.warningContainer,
          Icons.schedule,
        ),
      StockStatus.outOfStock => (
          colors.danger,
          colors.dangerContainer,
          Icons.error_outline,
        ),
      StockStatus.expired => (
          colors.danger,
          colors.dangerContainer,
          Icons.event_busy_outlined,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 13 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper to map a [StockStatus] to its semantic foreground color.
Color statusAccentColor(BuildContext context, StockStatus status) {
  final colors = StatusColors.of(context);
  return switch (status) {
    StockStatus.ok => colors.ok,
    StockStatus.low || StockStatus.expiringSoon => colors.warning,
    StockStatus.outOfStock || StockStatus.expired => colors.danger,
  };
}

/// Quick footer label referencing [AppConstants.appName] for accessibility.
String statusSemanticsLabel(SupplyItem item) {
  return '${item.name}, ${item.quantity} ${item.unit}, ${item.status.label}, '
      'tracked in ${AppConstants.appName}';
}
