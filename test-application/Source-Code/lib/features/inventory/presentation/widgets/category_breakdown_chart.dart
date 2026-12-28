import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/inventory_summary.dart';

class CategoryBreakdownChart extends StatelessWidget {
  const CategoryBreakdownChart({
    super.key,
    required this.breakdowns,
    required this.currencySymbol,
  });

  final List<CategoryBreakdown> breakdowns;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (breakdowns.isEmpty) {
      return Text(
        'Add products to see category valuation.',
        style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      );
    }

    final double total = breakdowns.fold<double>(
      0,
      (double sum, CategoryBreakdown b) => sum + b.inventoryValue,
    );

    return Column(
      children: breakdowns.map((CategoryBreakdown b) {
        final double share = total <= 0 ? 0 : b.inventoryValue / total;
        final Color tone = Color(b.colorValue);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: tone,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      b.categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    '${CurrencyFormatter.format(b.inventoryValue, symbol: currencySymbol)} (${(share * 100).toStringAsFixed(0)}%)',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: share),
                duration: const Duration(milliseconds: 680),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double value, Widget? _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor:
                          scheme.primaryContainer.withValues(alpha: 0.55),
                      valueColor: AlwaysStoppedAnimation<Color>(tone),
                    ),
                  );
                },
              ),
              const SizedBox(height: 3),
              Text(
                '${b.productCount} SKUs · ${CurrencyFormatter.formatQuantity(b.totalUnits)} units',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
