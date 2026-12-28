import 'package:flutter/material.dart';

import '../constants/app_enums.dart';
import '../theme/app_colors.dart';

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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final ({Color bg, Color fg, IconData icon}) style = switch (status) {
      StockStatus.inStock => (
          bg: isDark
              ? AppColors.successContainerDark
              : AppColors.successContainerLight,
          fg: isDark ? const Color(0xFF86EFAC) : AppColors.success,
          icon: Icons.check_circle_rounded,
        ),
      StockStatus.lowStock => (
          bg: isDark
              ? AppColors.warningContainerDark
              : AppColors.warningContainerLight,
          fg: isDark ? const Color(0xFFFCD34D) : AppColors.warning,
          icon: Icons.warning_amber_rounded,
        ),
      StockStatus.outOfStock => (
          bg: isDark
              ? AppColors.dangerContainerDark
              : AppColors.dangerContainerLight,
          fg: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
          icon: Icons.cancel_rounded,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(style.icon, size: compact ? 12 : 14, color: style.fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: style.fg,
            ),
          ),
        ],
      ),
    );
  }
}
