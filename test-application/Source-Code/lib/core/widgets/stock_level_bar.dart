import 'package:flutter/material.dart';

import '../constants/app_enums.dart';
import '../theme/app_colors.dart';

class StockLevelBar extends StatelessWidget {
  const StockLevelBar({
    super.key,
    required this.quantity,
    required this.reorderPoint,
    this.height = 6,
  });

  final int quantity;
  final int reorderPoint;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final StockStatus status = quantity <= 0
        ? StockStatus.outOfStock
        : quantity <= reorderPoint
            ? StockStatus.lowStock
            : StockStatus.inStock;

    final int ceiling = (reorderPoint <= 0 ? 10 : reorderPoint * 3);
    final double targetRatio =
        quantity <= 0 ? 0.0 : (quantity / ceiling).clamp(0.0, 1.0);
    final Color fill = switch (status) {
      StockStatus.inStock => AppColors.success,
      StockStatus.lowStock => AppColors.warning,
      StockStatus.outOfStock => AppColors.danger,
    };

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: targetRatio),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: value,
            minHeight: height,
            backgroundColor: scheme.primaryContainer.withValues(alpha: 0.55),
            valueColor: AlwaysStoppedAnimation<Color>(fill),
          ),
        );
      },
    );
  }
}
