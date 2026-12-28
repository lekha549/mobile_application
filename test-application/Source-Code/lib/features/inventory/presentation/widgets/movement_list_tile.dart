import 'package:flutter/material.dart';

import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/stock_movement.dart';

class MovementListTile extends StatelessWidget {
  const MovementListTile({
    super.key,
    required this.movement,
    required this.currencySymbol,
    this.onTap,
  });

  final StockMovement movement;
  final String currencySymbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isPositive = movement.quantityDelta > 0;
    final bool isZero = movement.quantityDelta == 0;

    final Color tone = isZero
        ? scheme.onSurfaceVariant
        : isPositive
            ? AppColors.success
            : AppColors.danger;

    final IconData icon = switch (movement.type) {
      MovementType.stockIn => Icons.south_west_rounded,
      MovementType.customerReturn => Icons.assignment_return_outlined,
      MovementType.sale => Icons.point_of_sale_rounded,
      MovementType.stockOut => Icons.north_east_rounded,
      MovementType.adjustment => Icons.tune_rounded,
    };

    final String deltaText = isPositive
        ? '+${movement.quantityDelta}'
        : '${movement.quantityDelta}';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: tone),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  movement.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  <String>[
                    movement.type.label,
                    if (movement.reference.isNotEmpty) movement.reference,
                    DateFormatter.relative(movement.createdAt),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (movement.note.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    movement.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                deltaText,
                style: textTheme.titleMedium?.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              Text(
                '${movement.previousQuantity} → ${movement.newQuantity}',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.format(
                  movement.totalValue,
                  symbol: currencySymbol,
                ),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
