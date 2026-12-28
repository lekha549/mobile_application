import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../domain/entities/category.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_form_sheet.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final List<Category> categories = controller.categories;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryFormSheet(
          context: context,
          controller: controller,
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Category'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: <Widget>[
          FadeSlideIn(
            child: PremiumBannerHeader(
              imageAsset: AppAssets.bannerAlerts,
              badgeLabel: '${categories.length} COLLECTIONS',
              badgeIcon: Icons.label_rounded,
              title: 'Categories',
              subtitle:
                  'Group items into refined collections with warm color tags.',
              height: 126,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (categories.isEmpty)
            AppEmptyState(
              icon: Icons.label_outline_rounded,
              title: 'No categories yet',
              message:
                  'Group your inventory with color-coded categories for faster filtering and reporting.',
              actionLabel: 'Add Category',
              onAction: () => showCategoryFormSheet(
                context: context,
                controller: controller,
              ),
            )
          else
            ...categories.asMap().entries.map(
              (MapEntry<int, Category> entry) {
                final Category c = entry.value;
                final int count = controller.productCountForCategory(c.id);
                final Color tone = Color(c.colorValue);

                return FadeSlideIn(
                  delay: Duration(milliseconds: 40 * (entry.key % 8)),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AppCard(
                      onTap: () => showCategoryFormSheet(
                        context: context,
                        controller: controller,
                        existing: c,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: tone.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.label_rounded, color: tone),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(c.name, style: textTheme.titleSmall),
                                Text(
                                  c.description.isNotEmpty
                                      ? c.description
                                      : '$count product${count == 1 ? '' : 's'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text('$count'),
                            visualDensity: VisualDensity.compact,
                          ),
                          IconButton(
                            tooltip: 'Delete category',
                            onPressed: () async {
                              final bool ok = await showConfirmDialog(
                                context: context,
                                title: 'Delete category?',
                                message:
                                    'Remove "${c.name}"? Products in this category will become Uncategorized.',
                                confirmLabel: 'Delete',
                                isDestructive: true,
                              );
                              if (ok) {
                                await controller.deleteCategory(c.id);
                              }
                            },
                            icon: const Icon(Icons.delete_outline_rounded),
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
