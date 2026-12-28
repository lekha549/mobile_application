import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/kpi_stat_card.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../../core/widgets/stocka_logo_mark.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/inventory_summary.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_breakdown_chart.dart';
import '../widgets/movement_list_tile.dart';
import '../widgets/record_movement_sheet.dart';
import '../widgets/stock_trend_chart.dart';
import 'alerts_page.dart';
import 'movements_page.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';
import 'reports_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final SettingsController settings = context.watch<SettingsController>();
    final String symbol = settings.currencySymbol;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const StockaLogoMark(size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    settings.settings.businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Inventory Dashboard',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reports & Analytics',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ReportsPage(),
                ),
              );
            },
            icon: const Icon(Icons.insights_rounded),
          ),
          IconButton(
            tooltip: 'Stock Alerts',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AlertsPage(),
                ),
              );
            },
            icon: controller.summary.alertCount > 0
                ? Badge(
                    backgroundColor: AppColors.danger,
                    label: Text('${controller.summary.alertCount}'),
                    child: const Icon(Icons.notifications_outlined),
                  )
                : const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Builder(
        builder: (BuildContext context) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.errorMessage != null) {
            return AppErrorView(
              message: controller.errorMessage!,
              onRetry: controller.loadAll,
            );
          }
          if (!controller.hasAnyData) {
            return FadeSlideIn(
              child: AppEmptyState(
                icon: Icons.inventory_2_rounded,
                imageAsset: AppAssets.heroDashboard,
                title: 'Welcome to Stocka',
                message:
                    'Your offline inventory database is ready. Add your first product now, or load an editable starter catalog to see total stock, available items, low stock, expired items, and recent activities.',
                actionLabel: 'Add First Product',
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProductFormPage(),
                    ),
                  );
                },
                secondaryActionLabel: 'Load sample inventory',
                onSecondaryAction: () async {
                  await controller.loadStarterCatalog();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Starter catalog saved to local database. You can edit or delete any item.',
                        ),
                      ),
                    );
                  }
                },
              ),
            );
          }

          final InventorySummary summary = controller.summary;
          final bool isWide = !Responsive.isCompact(context);
          final List<Product> lowAlerts = controller.alertProducts;
          final List<Product> expiredAlerts = controller.expiredProducts;
          final List<StockMovement> recent =
              controller.movements.take(6).toList();

          return RefreshIndicator(
            onRefresh: controller.loadAll,
            child: ListView(
              padding: isWide ? AppSpacing.pageWide : AppSpacing.pageCompact,
              children: <Widget>[
                // Editorial hero banner showing total stock value & units
                FadeSlideIn(
                  child: PremiumBannerHeader(
                    imageAsset: AppAssets.heroDashboard,
                    badgeLabel: 'STOCKA OVERVIEW',
                    badgeIcon: Icons.auto_awesome_rounded,
                    title: CurrencyFormatter.format(
                      summary.totalRetailValue,
                      symbol: symbol,
                    ),
                    subtitle:
                        '${CurrencyFormatter.formatQuantity(summary.totalUnits)} total units · ${summary.availableItemsCount} available SKUs · ${CurrencyFormatter.formatPercent(summary.averageMarginPercent)} est. margin',
                    height: isWide ? 185 : 168,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Quick actions row
                FadeSlideIn(
                  delay: const Duration(milliseconds: 55),
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ProductFormPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Product'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: controller.products.isEmpty
                            ? null
                            : () => showRecordMovementSheet(
                                  context: context,
                                  controller: controller,
                                  currencySymbol: symbol,
                                  initialType: MovementType.stockIn,
                                ),
                        icon: const Icon(Icons.south_west_rounded, size: 18),
                        label: const Text('Stock In'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.products.isEmpty
                            ? null
                            : () => showRecordMovementSheet(
                                  context: context,
                                  controller: controller,
                                  currencySymbol: symbol,
                                  initialType: MovementType.sale,
                                ),
                        icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                        label: const Text('Record Sale'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Core 4 requested KPI cards: Total Stock, Available Items, Low Stock, Expired Items
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                      final int cols = constraints.maxWidth >= 900
                          ? 4
                          : constraints.maxWidth >= 420
                              ? 2
                              : 1;
                      final double ratio = cols == 4 ? 1.35 : 1.38;
                      return GridView.count(
                        crossAxisCount: cols,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisSpacing: AppSpacing.sm,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: ratio,
                        children: <Widget>[
                          KpiStatCard(
                            label: 'Total Stock',
                            value: CurrencyFormatter.formatQuantity(
                              summary.totalUnits,
                            ),
                            subtitle:
                                '${summary.totalSkus} SKU${summary.totalSkus == 1 ? '' : 's'} tracked',
                            icon: Icons.inventory_2_rounded,
                            accentColor: AppColors.primaryLight,
                            onTap: () => onNavigateTab(1),
                          ),
                          KpiStatCard(
                            label: 'Available Items',
                            value: CurrencyFormatter.formatQuantity(
                              summary.availableItemsCount,
                            ),
                            subtitle:
                                '${CurrencyFormatter.formatQuantity(summary.availableUnits)} safe units',
                            icon: Icons.check_circle_rounded,
                            accentColor: AppColors.success,
                            onTap: () {
                              controller.setStatusFilter(StockStatus.inStock);
                              onNavigateTab(1);
                            },
                          ),
                          KpiStatCard(
                            label: 'Low Stock',
                            value:
                                '${summary.lowStockCount + summary.outOfStockCount}',
                            subtitle: summary.outOfStockCount > 0
                                ? '${summary.outOfStockCount} out · ${summary.lowStockCount} low'
                                : summary.lowStockCount > 0
                                    ? 'Below reorder point'
                                    : 'All levels healthy',
                            icon: Icons.warning_amber_rounded,
                            accentColor: (summary.lowStockCount +
                                        summary.outOfStockCount) >
                                    0
                                ? AppColors.warning
                                : AppColors.success,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AlertsPage(
                                    initialFilter: AlertsFilter.lowStock,
                                  ),
                                ),
                              );
                            },
                          ),
                          KpiStatCard(
                            label: 'Expired Items',
                            value: '${summary.expiredCount}',
                            subtitle: summary.expiredCount > 0
                                ? '${CurrencyFormatter.formatQuantity(summary.expiredUnits)} expired units'
                                : summary.expiringSoonCount > 0
                                    ? '${summary.expiringSoonCount} expiring soon'
                                    : 'No expired stock',
                            icon: Icons.event_busy_rounded,
                            accentColor: summary.expiredCount > 0
                                ? AppColors.danger
                                : summary.expiringSoonCount > 0
                                    ? AppColors.warning
                                    : AppColors.success,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AlertsPage(
                                    initialFilter: AlertsFilter.expired,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Expired items urgent alert banner
                if (expiredAlerts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 140),
                    child: AppCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AlertsPage(
                              initialFilter: AlertsFilter.expired,
                            ),
                          ),
                        );
                      },
                      color: scheme.brightness == Brightness.dark
                          ? AppColors.dangerContainerDark
                              .withValues(alpha: 0.65)
                          : AppColors.dangerContainerLight,
                      borderColor: AppColors.danger.withValues(alpha: 0.38),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.event_busy_rounded,
                              color: AppColors.danger,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${expiredAlerts.length} expired item${expiredAlerts.length == 1 ? '' : 's'} require attention',
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  expiredAlerts
                                      .take(2)
                                      .map((Product p) =>
                                          '${p.name} (${p.quantity} ${p.unit})')
                                      .join(', '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ],

                // Low-stock banner if needed
                if (lowAlerts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 170),
                    child: AppCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AlertsPage(
                              initialFilter: AlertsFilter.lowStock,
                            ),
                          ),
                        );
                      },
                      color: scheme.brightness == Brightness.dark
                          ? AppColors.warningContainerDark
                              .withValues(alpha: 0.55)
                          : AppColors.warningContainerLight,
                      borderColor: AppColors.warning.withValues(alpha: 0.35),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.warning,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${lowAlerts.length} item${lowAlerts.length == 1 ? '' : 's'} need restocking',
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  lowAlerts
                                      .take(2)
                                      .map((Product p) =>
                                          '${p.name} (${p.quantity} ${p.unit})')
                                      .join(', '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.lg),

                // Recent Activities section
                AppSectionHeader(
                  title: 'Recent Activities',
                  subtitle: '${controller.movements.length} ledger entries',
                  actionLabel: 'View all',
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MovementsPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                if (recent.isEmpty)
                  AppCard(
                    child: Text(
                      'No recent stock activities yet. Record a Stock In, Sale, or Recount to see your live audit trail.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...recent.asMap().entries.map(
                        (MapEntry<int, StockMovement> entry) => FadeSlideIn(
                          delay:
                              Duration(milliseconds: 200 + (entry.key * 40)),
                          child: Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: MovementListTile(
                              movement: entry.value,
                              currencySymbol: symbol,
                              onTap: () {
                                final Product? p = controller
                                    .findProductById(entry.value.productId);
                                if (p == null) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        ProductDetailPage(productId: p.id),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                const SizedBox(height: AppSpacing.lg),

                // Responsive analytics row
                FadeSlideIn(
                  delay: const Duration(milliseconds: 260),
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                      final Widget trendCard = AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Stock Flow', style: textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.sm),
                            StockTrendChart(stats: summary.last7DaysStats),
                          ],
                        ),
                      );

                      final Widget breakdownCard = AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Category Value',
                                style: textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.sm),
                            CategoryBreakdownChart(
                              breakdowns: summary.categoryBreakdowns,
                              currencySymbol: symbol,
                            ),
                          ],
                        ),
                      );

                      if (constraints.maxWidth >= 820) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(flex: 6, child: trendCard),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(flex: 5, child: breakdownCard),
                          ],
                        );
                      }
                      return Column(
                        children: <Widget>[
                          trendCard,
                          const SizedBox(height: AppSpacing.md),
                          breakdownCard,
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
