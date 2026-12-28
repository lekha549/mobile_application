import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/inventory_summary.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/product_grid_card.dart';
import '../widgets/product_list_tile.dart';
import '../widgets/record_movement_sheet.dart';
import 'categories_page.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  bool? _gridViewOverride;

  @override
  void initState() {
    super.initState();
    final String existing = context.read<InventoryController>().searchQuery;
    _searchController.text = existing;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _countForStatus(InventorySummary summary, StockStatus status) {
    return switch (status) {
      StockStatus.inStock => summary.inStockCount,
      StockStatus.lowStock => summary.lowStockCount,
      StockStatus.outOfStock => summary.outOfStockCount,
    };
  }

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final SettingsController settings = context.watch<SettingsController>();
    final String symbol = settings.currencySymbol;
    final bool isWide = !Responsive.isCompact(context);
    final List<Product> products = controller.filteredProducts;
    final InventorySummary summary = controller.summary;
    final Map<String, Category> catMap = controller.categoryById;
    final bool hasFilters = controller.searchQuery.isNotEmpty ||
        controller.selectedCategoryId != null ||
        controller.selectedStatus != null;
    final double padH = isWide ? 24 : 16;
    final bool activeGridView =
        _gridViewOverride ?? (MediaQuery.sizeOf(context).width >= 820);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Manage Categories',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoriesPage(),
                ),
              );
            },
            icon: const Icon(Icons.label_outline_rounded),
          ),
          IconButton(
            tooltip: activeGridView ? 'List view' : 'Grid view',
            onPressed: () =>
                setState(() => _gridViewOverride = !activeGridView),
            icon: Icon(
              activeGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
          ),
          PopupMenuButton<ProductSortOption>(
            tooltip: 'Sort products',
            initialValue: controller.sortBy,
            icon: const Icon(Icons.sort_rounded),
            onSelected: controller.setSortOption,
            itemBuilder: (BuildContext context) => ProductSortOption.values
                .map(
                  (ProductSortOption opt) => PopupMenuItem<ProductSortOption>(
                    value: opt,
                    child: Text(opt.label),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(padH, 6, padH, 10),
            child: FadeSlideIn(
              child: PremiumBannerHeader(
                imageAsset: AppAssets.bannerProducts,
                badgeLabel: '${controller.products.length} ITEMS',
                badgeIcon: Icons.inventory_2_rounded,
                title: 'Inventory Items',
                subtitle:
                    'View photos, item names, quantities & live stock status.',
                height: isWide ? 148 : 152,
                footer: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: <Widget>[
                    _BannerStatusPill(
                      dotColor: const Color(0xFF86EFAC),
                      label: '${summary.inStockCount} In Stock',
                    ),
                    _BannerStatusPill(
                      dotColor: const Color(0xFFFCD34D),
                      label: '${summary.lowStockCount} Low',
                    ),
                    _BannerStatusPill(
                      dotColor: const Color(0xFFFCA5A5),
                      label: '${summary.outOfStockCount} Out',
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(padH, 0, padH, 8),
            child: AppSearchBar(
              controller: _searchController,
              hintText: 'Search name, SKU, barcode, supplier…',
              onChanged: controller.setSearchQuery,
            ),
          ),
          // Status & category filter chips with live item counts
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: padH),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('All (${controller.products.length})'),
                    selected: controller.selectedStatus == null &&
                        controller.selectedCategoryId == null,
                    onSelected: (_) => controller.clearProductFilters(),
                  ),
                ),
                ...StockStatus.values.map((StockStatus s) {
                  final bool selected = controller.selectedStatus == s;
                  final int count = _countForStatus(summary, s);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text('${s.label} ($count)'),
                      selected: selected,
                      onSelected: (bool val) =>
                          controller.setStatusFilter(val ? s : null),
                    ),
                  );
                }),
                ...controller.categories.map((Category c) {
                  final bool selected = controller.selectedCategoryId == c.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: CircleAvatar(
                        backgroundColor: Color(c.colorValue),
                        radius: 6,
                      ),
                      label: Text(c.name),
                      selected: selected,
                      onSelected: (bool val) =>
                          controller.setCategoryFilter(val ? c.id : null),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: products.isEmpty
                ? AppEmptyState(
                    icon: hasFilters
                        ? Icons.filter_alt_off_outlined
                        : Icons.inventory_2_outlined,
                    imageAsset: hasFilters ? null : AppAssets.bannerProducts,
                    title: hasFilters
                        ? 'No matching products'
                        : 'No products in inventory',
                    message: hasFilters
                        ? 'Try clearing your search or changing the active filters.'
                        : 'Add your first product with photo, quantity, and reorder threshold.',
                    actionLabel: hasFilters ? 'Clear Filters' : 'Add Product',
                    onAction: () {
                      if (hasFilters) {
                        _searchController.clear();
                        controller.clearProductFilters();
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProductFormPage(),
                          ),
                        );
                      }
                    },
                  )
                : RefreshIndicator(
                    onRefresh: controller.loadAll,
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                        final bool useGrid =
                            _gridViewOverride ?? (constraints.maxWidth >= 820);
                        if (useGrid) {
                          final int cols =
                              Responsive.gridColumns(constraints.maxWidth);
                          return GridView.builder(
                            padding: isWide
                                ? AppSpacing.pageWide
                                : AppSpacing.pageCompact,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols < 2 ? 2 : cols,
                              crossAxisSpacing: AppSpacing.sm,
                              mainAxisSpacing: AppSpacing.sm,
                              mainAxisExtent: 288,
                            ),
                            itemCount: products.length,
                            itemBuilder: (BuildContext context, int index) {
                              final Product p = products[index];
                              return FadeSlideIn(
                                delay: Duration(
                                    milliseconds: 40 * (index % 8)),
                                child: ProductGridCard(
                                  product: p,
                                  category: p.categoryId != null
                                      ? catMap[p.categoryId!]
                                      : null,
                                  currencySymbol: symbol,
                                  onTap: () => _openDetail(context, p.id),
                                  onQuickAdjust: () => _openAdjust(
                                    context,
                                    controller,
                                    p,
                                    symbol,
                                  ),
                                ),
                              );
                            },
                          );
                        }

                        return ListView.separated(
                          padding: isWide
                              ? AppSpacing.pageWide
                              : AppSpacing.pageCompact,
                          itemCount: products.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final Product p = products[index];
                            return FadeSlideIn(
                              delay:
                                  Duration(milliseconds: 35 * (index % 8)),
                              child: ProductListTile(
                                product: p,
                                category: p.categoryId != null
                                    ? catMap[p.categoryId!]
                                    : null,
                                currencySymbol: symbol,
                                compact: settings.settings.compactCards,
                                onTap: () => _openDetail(context, p.id),
                                onQuickAdjust: () => _openAdjust(
                                  context,
                                  controller,
                                  p,
                                  symbol,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, String productId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailPage(productId: productId),
      ),
    );
  }

  Future<void> _openAdjust(
    BuildContext context,
    InventoryController controller,
    Product product,
    String symbol,
  ) async {
    final bool saved = await showRecordMovementSheet(
      context: context,
      controller: controller,
      currencySymbol: symbol,
      initialProduct: product,
    );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated stock for ${product.name}')),
      );
    }
  }
}

class _BannerStatusPill extends StatelessWidget {
  const _BannerStatusPill({
    required this.dotColor,
    required this.label,
  });

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: const Color(0xFFFFFBF6).withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFFFFBF6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
