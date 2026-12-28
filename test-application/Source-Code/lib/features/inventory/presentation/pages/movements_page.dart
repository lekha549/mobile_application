import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/export_service.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/inventory_summary.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/movement_list_tile.dart';
import '../widgets/record_movement_sheet.dart';
import 'product_detail_page.dart';

class MovementsPage extends StatelessWidget {
  const MovementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final String symbol = context.watch<SettingsController>().currencySymbol;
    final bool isWide = !Responsive.isCompact(context);
    final List<StockMovement> items = controller.filteredMovements;
    final InventorySummary summary = controller.summary;
    final double padH = isWide ? 24 : 16;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Ledger'),
        actions: <Widget>[
          if (controller.movements.isNotEmpty)
            IconButton(
              tooltip: 'Export Ledger CSV',
              onPressed: () async {
                final String csv = controller.generateMovementsCsv();
                await ExportService.shareText(
                  content: csv,
                  subject: 'Stocka Stock Movements Ledger',
                  fileName: 'stocka_movements.csv',
                  mimeType: 'text/csv',
                );
                if (context.mounted && kIsWeb) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ledger CSV copied to clipboard.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.download_outlined),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(padH, 6, padH, 10),
            child: FadeSlideIn(
              child: PremiumBannerHeader(
                imageAsset: AppAssets.bannerLedger,
                badgeLabel: '${controller.movements.length} ENTRIES',
                badgeIcon: Icons.receipt_long_rounded,
                title: 'Movement Ledger',
                subtitle:
                    'Immutable audit trail for every restock, sale, return, and recount.',
                height: isWide ? 132 : 120,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(padH, 0, padH, 10),
            child: FadeSlideIn(
              delay: const Duration(milliseconds: 55),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.south_west_rounded,
                              color: AppColors.success,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Total In',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                Text(
                                  '+${CurrencyFormatter.formatQuantity(summary.totalInUnits)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.north_east_rounded,
                              color: AppColors.danger,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Total Out',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                Text(
                                  '-${CurrencyFormatter.formatQuantity(summary.totalOutUnits)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppColors.danger,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: padH),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: controller.movementTypeFilter == null,
                    onSelected: (_) => controller.setMovementTypeFilter(null),
                  ),
                ),
                ...MovementType.values.map((MovementType t) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(t.label),
                      selected: controller.movementTypeFilter == t,
                      onSelected: (bool val) =>
                          controller.setMovementTypeFilter(val ? t : null),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: items.isEmpty
                ? AppEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: controller.products.isEmpty
                        ? 'No stock movements yet'
                        : 'No matching entries',
                    message: controller.products.isEmpty
                        ? 'Add products first, then record stock-in, sales, returns, or recounts.'
                        : 'Record a movement or clear the type filter.',
                    actionLabel: controller.products.isNotEmpty
                        ? 'Record Movement'
                        : null,
                    onAction: controller.products.isNotEmpty
                        ? () => showRecordMovementSheet(
                              context: context,
                              controller: controller,
                              currencySymbol: symbol,
                            )
                        : null,
                  )
                : RefreshIndicator(
                    onRefresh: controller.loadAll,
                    child: ListView.separated(
                      padding:
                          isWide ? AppSpacing.pageWide : AppSpacing.pageCompact,
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (BuildContext context, int index) {
                        final StockMovement m = items[index];
                        return FadeSlideIn(
                          delay: Duration(milliseconds: 35 * (index % 8)),
                          child: MovementListTile(
                            movement: m,
                            currencySymbol: symbol,
                            onTap: () {
                              final Product? p =
                                  controller.findProductById(m.productId);
                              if (p == null) return;
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ProductDetailPage(productId: p.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
