import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../../core/widgets/product_image_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/stock_level_bar.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/entities/supplier.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/movement_list_tile.dart';
import '../widgets/record_movement_sheet.dart';
import 'product_form_page.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final String symbol = context.watch<SettingsController>().currencySymbol;
    final Product? product = controller.findProductById(productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: const Center(child: Text('This product has been removed.')),
      );
    }

    final Category? category = product.categoryId != null
        ? controller.categoryById[product.categoryId!]
        : null;
    final Supplier? supplier = product.supplierId != null
        ? controller.supplierById[product.supplierId!]
        : null;
    final List<StockMovement> history =
        controller.movementsForProduct(product.id);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color catColor =
        category != null ? Color(category.colorValue) : scheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.sku),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit product',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductFormPage(existing: product),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (String action) async {
              if (action == 'duplicate') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductFormPage(
                      duplicateFrom: product,
                    ),
                  ),
                );
              } else if (action == 'delete') {
                final bool confirm = await showConfirmDialog(
                  context: context,
                  title: 'Delete product?',
                  message:
                      'Remove "${product.name}" from inventory? Historical stock ledger entries will be kept for auditing.',
                  confirmLabel: 'Delete',
                  isDestructive: true,
                );
                if (confirm) {
                  await controller.deleteProduct(product.id);
                  if (context.mounted) Navigator.of(context).pop();
                }
              }
            },
            itemBuilder: (_) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'duplicate',
                child: Text('Duplicate as new SKU'),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text('Delete product'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: <Widget>[
          // Editorial product banner with Hero avatar (uses real uploaded photo when set)
          FadeSlideIn(
            child: product.hasImage
                ? Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primaryLight.withValues(alpha: 0.16),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Hero(
                          tag: 'product_avatar_${product.id}',
                          child: ProductImageView(
                            imageData: product.imageData,
                            fit: BoxFit.cover,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Colors.transparent,
                                const Color(0xFF23140B).withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      product.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.headlineSmall?.copyWith(
                                        color: const Color(0xFFFFFBF6),
                                      ),
                                    ),
                                    Text(
                                      'SKU: ${product.sku}${category != null ? ' · ${category.name}' : ''}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: const Color(0xFFF3E2CB),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                status: product.status,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : PremiumBannerHeader(
                    imageAsset: AppAssets.bannerProducts,
                    badgeLabel: category?.name ?? 'UNCATEGORIZED',
                    badgeIcon: Icons.label_rounded,
                    title: product.name,
                    subtitle:
                        'SKU: ${product.sku}${product.barcode.isNotEmpty ? ' · Barcode: ${product.barcode}' : ''}',
                    height: 158,
                    footer: Row(
                      children: <Widget>[
                        Hero(
                          tag: 'product_avatar_${product.id}',
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.inventory_2_rounded,
                              color: catColor,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        StatusBadge(status: product.status, compact: true),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Stock level & quick actions
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (product.description.isNotEmpty) ...<Widget>[
                    Text(
                      product.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Row(
                    children: <Widget>[
                      Text(
                        CurrencyFormatter.formatQuantity(product.quantity),
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        product.unit,
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Reorder at ${product.reorderPoint}',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  StockLevelBar(
                    quantity: product.quantity,
                    reorderPoint: product.reorderPoint,
                    height: 8,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => showRecordMovementSheet(
                          context: context,
                          controller: controller,
                          currencySymbol: symbol,
                          initialProduct: product,
                          initialType: MovementType.stockIn,
                        ),
                        icon: const Icon(Icons.south_west_rounded, size: 18),
                        label: const Text('Stock In'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: product.quantity <= 0
                            ? null
                            : () => showRecordMovementSheet(
                                  context: context,
                                  controller: controller,
                                  currencySymbol: symbol,
                                  initialProduct: product,
                                  initialType: MovementType.sale,
                                ),
                        icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                        label: const Text('Sale'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showRecordMovementSheet(
                          context: context,
                          controller: controller,
                          currencySymbol: symbol,
                          initialProduct: product,
                          initialType: MovementType.adjustment,
                        ),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Recount'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Pricing & Valuation
          FadeSlideIn(
            delay: const Duration(milliseconds: 110),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Pricing & Valuation', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _MetricTile(
                          label: 'Cost Price',
                          value: CurrencyFormatter.format(
                            product.costPrice,
                            symbol: symbol,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _MetricTile(
                          label: 'Selling Price',
                          value: CurrencyFormatter.format(
                            product.sellingPrice,
                            symbol: symbol,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _MetricTile(
                          label: 'Margin',
                          value: CurrencyFormatter.formatPercent(
                            product.marginPercent,
                          ),
                          color: product.marginPercent >= 0
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _MetricTile(
                          label: 'Stock Cost Value',
                          value: CurrencyFormatter.format(
                            product.costValue,
                            symbol: symbol,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _MetricTile(
                          label: 'Stock Retail Value',
                          value: CurrencyFormatter.format(
                            product.retailValue,
                            symbol: symbol,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _MetricTile(
                          label: 'Est. Profit',
                          value: CurrencyFormatter.format(
                            product.potentialProfit,
                            symbol: symbol,
                          ),
                          color: product.potentialProfit >= 0
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Metadata
          FadeSlideIn(
            delay: const Duration(milliseconds: 150),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Details', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(
                    label: 'Category',
                    value: category?.name ?? 'Uncategorized',
                  ),
                  _DetailRow(
                    label: 'Supplier',
                    value: supplier?.name ?? 'None assigned',
                  ),
                  _DetailRow(
                    label: 'Location',
                    value: product.location.isNotEmpty
                        ? product.location
                        : 'Not set',
                  ),
                  _DetailRow(
                    label: 'Expiry Date',
                    value: product.expiryDate != null
                        ? '${DateFormatter.shortDate(product.expiryDate!)}${product.isExpired ? ' (Expired)' : product.isExpiringSoon ? ' (Expiring soon)' : ''}'
                        : 'No expiry date',
                  ),
                  _DetailRow(
                    label: 'Last Updated',
                    value: DateFormatter.dateTime(product.updatedAt),
                  ),
                  _DetailRow(
                    label: 'Created',
                    value: DateFormatter.shortDate(product.createdAt),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          AppSectionHeader(
            title: 'Movement History',
            subtitle: '${history.length} ledger records',
          ),
          const SizedBox(height: AppSpacing.xs),
          if (history.isEmpty)
            AppCard(
              child: Text(
                'No movements recorded for this product yet.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            ...history.map(
              (StockMovement m) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: MovementListTile(
                  movement: m,
                  currencySymbol: symbol,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
