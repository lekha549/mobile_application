import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/category_artwork.dart';
import '../../../../core/widgets/product_image_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/stock_level_bar.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';

class ProductListTile extends StatelessWidget {
  const ProductListTile({
    super.key,
    required this.product,
    required this.currencySymbol,
    this.category,
    this.compact = false,
    required this.onTap,
    required this.onQuickAdjust,
  });

  final Product product;
  final Category? category;
  final String currencySymbol;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onQuickAdjust;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color catColor =
        category != null ? Color(category!.colorValue) : scheme.primary;
    final double thumbSize = compact ? 64 : 78;

    final Widget artworkFallback = CategoryArtwork(
      imageKey: category?.imageKey,
      categoryName: category?.name ?? product.name,
      accentColor: catColor,
      compact: true,
    );

    return AppCard(
      onTap: onTap,
      padding: compact
          ? AppSpacing.cardPaddingCompact
          : const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Hero(
            tag: 'product_avatar_${product.id}',
            child: Container(
              width: thumbSize,
              height: thumbSize,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.9),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: product.hasImage
                  ? ProductImageView(
                      imageData: product.imageData,
                      fit: BoxFit.cover,
                      placeholder: artworkFallback,
                    )
                  : artworkFallback,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(height: 1.25),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: product.status, compact: true),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  <String>[
                    product.sku,
                    if (category != null) category!.name,
                    if (product.location.isNotEmpty) product.location,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: compact ? 6 : 8),
                StockLevelBar(
                  quantity: product.quantity,
                  reorderPoint: product.reorderPoint,
                  height: 6,
                ),
                SizedBox(height: compact ? 6 : 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            'Qty: ${CurrencyFormatter.formatQuantity(product.quantity)} ${product.unit}',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if (product.isExpired)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.dangerContainerDark
                                    : AppColors.dangerContainerLight,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Expired',
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFFFCA5A5)
                                      : AppColors.danger,
                                ),
                              ),
                            )
                          else if (product.sellingPrice > 0)
                            Text(
                              '· ${CurrencyFormatter.format(product.sellingPrice, symbol: currencySymbol)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      tooltip: 'Adjust stock',
                      visualDensity: VisualDensity.compact,
                      onPressed: onQuickAdjust,
                      icon: const Icon(Icons.swap_vert_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
