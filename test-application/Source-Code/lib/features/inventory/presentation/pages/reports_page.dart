import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/export_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/kpi_stat_card.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/inventory_summary.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_breakdown_chart.dart';
import '../widgets/stock_trend_chart.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final String symbol = context.watch<SettingsController>().currencySymbol;
    final InventorySummary summary = controller.summary;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Export Inventory CSV',
            onPressed: controller.products.isEmpty
                ? null
                : () async {
                    final String csv = controller.generateInventoryCsv();
                    await ExportService.shareText(
                      content: csv,
                      subject: 'Stocka Inventory Report',
                      fileName: 'stocka_inventory_report.csv',
                      mimeType: 'text/csv',
                    );
                    if (context.mounted && kIsWeb) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Inventory CSV copied to clipboard.'),
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.download_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: <Widget>[
          FadeSlideIn(
            child: PremiumBannerHeader(
              imageAsset: AppAssets.bannerReports,
              badgeLabel: 'VALUATION INSIGHTS',
              badgeIcon: Icons.insights_rounded,
              title: 'Inventory Analytics',
              subtitle:
                  'Track cost valuation, retail margin, category share, and 7-day flow.',
              height: 140,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int cols = constraints.maxWidth >= 820 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: cols,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: cols == 4 ? 1.35 : 1.42,
                  children: <Widget>[
                    KpiStatCard(
                      label: 'Cost Valuation',
                      value: CurrencyFormatter.formatCompact(
                        summary.totalCostValue,
                        symbol: symbol,
                      ),
                      icon: Icons.payments_rounded,
                      accentColor: AppColors.bronze,
                    ),
                    KpiStatCard(
                      label: 'Retail Valuation',
                      value: CurrencyFormatter.formatCompact(
                        summary.totalRetailValue,
                        symbol: symbol,
                      ),
                      icon: Icons.storefront_rounded,
                      accentColor: AppColors.primaryLight,
                    ),
                    KpiStatCard(
                      label: 'Potential Profit',
                      value: CurrencyFormatter.formatCompact(
                        summary.potentialProfit,
                        symbol: symbol,
                      ),
                      subtitle:
                          '${CurrencyFormatter.formatPercent(summary.averageMarginPercent)} margin',
                      icon: Icons.trending_up_rounded,
                      accentColor: AppColors.success,
                    ),
                    KpiStatCard(
                      label: 'Total Units',
                      value:
                          CurrencyFormatter.formatQuantity(summary.totalUnits),
                      subtitle: '${summary.totalSkus} SKUs tracked',
                      icon: Icons.layers_rounded,
                      accentColor: AppColors.warning,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FadeSlideIn(
            delay: const Duration(milliseconds: 110),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Stock Health Breakdown', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  _HealthRow(
                    label: 'Healthy / In Stock',
                    count: summary.inStockCount,
                    total: summary.totalSkus,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 10),
                  _HealthRow(
                    label: 'Low Stock',
                    count: summary.lowStockCount,
                    total: summary.totalSkus,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 10),
                  _HealthRow(
                    label: 'Out of Stock',
                    count: summary.outOfStockCount,
                    total: summary.totalSkus,
                    color: AppColors.danger,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FadeSlideIn(
            delay: const Duration(milliseconds: 150),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('7-Day Movement Flow', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  StockTrendChart(stats: summary.last7DaysStats, height: 190),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FadeSlideIn(
            delay: const Duration(milliseconds: 190),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Valuation by Category', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  CategoryBreakdownChart(
                    breakdowns: summary.categoryBreakdowns,
                    currencySymbol: symbol,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.icon(
                onPressed: controller.products.isEmpty
                    ? null
                    : () async {
                        final String csv = controller.generateInventoryCsv();
                        await ExportService.shareText(
                          content: csv,
                          subject: 'Stocka Inventory Export',
                          fileName: 'stocka_inventory.csv',
                          mimeType: 'text/csv',
                        );
                        if (context.mounted && kIsWeb) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Inventory CSV copied to clipboard.'),
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Export Products CSV'),
              ),
              OutlinedButton.icon(
                onPressed: controller.movements.isEmpty
                    ? null
                    : () async {
                        final String csv = controller.generateMovementsCsv();
                        await ExportService.shareText(
                          content: csv,
                          subject: 'Stocka Movements Export',
                          fileName: 'stocka_movements.csv',
                          mimeType: 'text/csv',
                        );
                        if (context.mounted && kIsWeb) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Movements CSV copied to clipboard.'),
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.history_rounded),
                label: const Text('Export Ledger CSV'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  const _HealthRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double ratio = total <= 0 ? 0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label)),
            Text(
              '$count SKU${count == 1 ? '' : 's'} (${(ratio * 100).toStringAsFixed(0)}%)',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: ratio),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withValues(alpha: 0.55),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            );
          },
        ),
      ],
    );
  }
}
