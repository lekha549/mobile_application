import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/stock_level_bar.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/record_movement_sheet.dart';
import 'product_detail_page.dart';

enum AlertsFilter { all, lowStock, expired }

class AlertsPage extends StatefulWidget {
  const AlertsPage({
    super.key,
    this.initialFilter = AlertsFilter.all,
  });

  final AlertsFilter initialFilter;

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  late AlertsFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final String symbol = context.watch<SettingsController>().currencySymbol;
    final List<Product> lowAlerts = controller.alertProducts;
    final List<Product> expiredAlerts = controller.expiredProducts;

    final List<Product> displayed = switch (_filter) {
      AlertsFilter.lowStock => lowAlerts,
      AlertsFilter.expired => expiredAlerts,
      AlertsFilter.all => <Product>{...expiredAlerts, ...lowAlerts}.toList(),
    };

    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Alerts'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: <Widget>[
          FadeSlideIn(
            child: PremiumBannerHeader(
              imageAsset: AppAssets.bannerAlerts,
              badgeLabel: '${displayed.length} NEED ATTENTION',
              badgeIcon: Icons.warning_amber_rounded,
              title: _filter == AlertsFilter.expired
                  ? 'Expired Stock'
                  : _filter == AlertsFilter.lowStock
                      ? 'Low & Out of Stock'
                      : 'Stock Alerts',
              subtitle:
                  'Monitor low-stock replenishment needs and expired batches.',
              height: 132,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<AlertsFilter>(
            segments: <ButtonSegment<AlertsFilter>>[
              ButtonSegment<AlertsFilter>(
                value: AlertsFilter.all,
                label: Text(
                  'All (${<Product>{...expiredAlerts, ...lowAlerts}.length})',
                ),
              ),
              ButtonSegment<AlertsFilter>(
                value: AlertsFilter.lowStock,
                label: Text('Low (${lowAlerts.length})'),
              ),
              ButtonSegment<AlertsFilter>(
                value: AlertsFilter.expired,
                label: Text('Expired (${expiredAlerts.length})'),
              ),
            ],
            selected: <AlertsFilter>{_filter},
            onSelectionChanged: (Set<AlertsFilter> selection) {
              setState(() => _filter = selection.first);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          if (displayed.isEmpty)
            AppEmptyState(
              icon: Icons.verified_rounded,
              title: _filter == AlertsFilter.expired
                  ? 'No expired items'
                  : 'All stock levels are healthy',
              message: _filter == AlertsFilter.expired
                  ? 'None of your products have passed their expiry date.'
                  : 'No products are currently at or below their reorder threshold.',
            )
          else
            ...displayed.asMap().entries.map(
              (MapEntry<int, Product> entry) {
                final Product p = entry.value;
                final int deficit = (p.reorderPoint * 2) - p.quantity;
                return FadeSlideIn(
                  delay: Duration(milliseconds: 45 * (entry.key % 8)),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AppCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProductDetailPage(productId: p.id),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              if (p.isExpired)
                                Container(
                                  margin: const EdgeInsets.only(right: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.dangerContainerLight,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Expired',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              StatusBadge(status: p.status, compact: true),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            <String>[
                              p.sku,
                              'On hand: ${p.quantity} ${p.unit}',
                              'Reorder at: ${p.reorderPoint} ${p.unit}',
                              if (p.expiryDate != null)
                                'Exp: ${DateFormatter.shortDate(p.expiryDate!)}',
                            ].join(' · '),
                            style: textTheme.bodySmall?.copyWith(
                              color: p.isExpired
                                  ? AppColors.danger
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          StockLevelBar(
                            quantity: p.quantity,
                            reorderPoint: p.reorderPoint,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Text(
                                p.isExpired
                                    ? 'Inspect & write off or replace'
                                    : 'Suggested order: ${deficit > 0 ? deficit : p.reorderPoint} ${p.unit}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              FilledButton.tonalIcon(
                                onPressed: () async {
                                  final bool saved =
                                      await showRecordMovementSheet(
                                    context: context,
                                    controller: controller,
                                    currencySymbol: symbol,
                                    initialProduct: p,
                                    initialType: p.isExpired
                                        ? MovementType.stockOut
                                        : MovementType.stockIn,
                                  );
                                  if (saved && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          p.isExpired
                                              ? 'Updated expired stock for ${p.name}'
                                              : 'Restocked ${p.name}',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: Icon(
                                  p.isExpired
                                      ? Icons.delete_sweep_outlined
                                      : Icons.add_shopping_cart_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  p.isExpired ? 'Adjust' : 'Restock',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
