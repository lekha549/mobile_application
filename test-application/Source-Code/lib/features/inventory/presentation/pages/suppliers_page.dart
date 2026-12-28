import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../domain/entities/supplier.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/supplier_form_sheet.dart';

class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final InventoryController controller = context.watch<InventoryController>();
    final bool isWide = !Responsive.isCompact(context);
    final List<Supplier> suppliers = controller.suppliers;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers'),
      ),
      body: ListView(
        padding: isWide ? AppSpacing.pageWide : AppSpacing.pageCompact,
        children: <Widget>[
          FadeSlideIn(
            child: PremiumBannerHeader(
              imageAsset: AppAssets.bannerSuppliers,
              badgeLabel: '${suppliers.length} PARTNERS',
              badgeIcon: Icons.local_shipping_rounded,
              title: 'Trusted Suppliers',
              subtitle:
                  'Keep vendor contacts, lead times, and terms organized in one place.',
              height: isWide ? 132 : 120,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (suppliers.isEmpty)
            AppEmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'No suppliers added',
              message:
                  'Track vendor contacts, lead times, and linked products for faster replenishment.',
              actionLabel: 'Add Supplier',
              onAction: () => showSupplierFormSheet(
                context: context,
                controller: controller,
              ),
            )
          else
            ...suppliers.asMap().entries.map(
              (MapEntry<int, Supplier> entry) {
                final Supplier s = entry.value;
                final int linkedCount =
                    controller.productCountForSupplier(s.id);

                return FadeSlideIn(
                  delay: Duration(milliseconds: 45 * (entry.key % 8)),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AppCard(
                      onTap: () => showSupplierFormSheet(
                        context: context,
                        controller: controller,
                        existing: s,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: <Color>[
                                      AppColors.primaryLight,
                                      AppColors.sandal,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  s.name.isNotEmpty
                                      ? s.name.substring(0, 1).toUpperCase()
                                      : '?',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: const Color(0xFFFFFBF6),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(s.name, style: textTheme.titleSmall),
                                    Text(
                                      <String>[
                                        if (s.contactPerson.isNotEmpty)
                                          s.contactPerson,
                                        '${s.leadTimeDays}d lead time',
                                        '$linkedCount SKU${linkedCount == 1 ? '' : 's'}',
                                      ].join(' · '),
                                      style: textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (String action) async {
                                  if (action == 'edit') {
                                    await showSupplierFormSheet(
                                      context: context,
                                      controller: controller,
                                      existing: s,
                                    );
                                  } else if (action == 'delete') {
                                    final bool ok = await showConfirmDialog(
                                      context: context,
                                      title: 'Delete supplier?',
                                      message:
                                          'Remove "${s.name}"? Linked products will remain in inventory with no supplier assigned.',
                                      confirmLabel: 'Delete',
                                      isDestructive: true,
                                    );
                                    if (ok) {
                                      await controller.deleteSupplier(s.id);
                                    }
                                  }
                                },
                                itemBuilder: (_) =>
                                    const <PopupMenuEntry<String>>[
                                  PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (s.phone.isNotEmpty ||
                              s.email.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                if (s.phone.isNotEmpty)
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.phone_outlined,
                                      size: 16,
                                    ),
                                    label: Text(s.phone),
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(text: s.phone),
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text('Phone number copied.'),
                                        ),
                                      );
                                    },
                                  ),
                                if (s.email.isNotEmpty)
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.email_outlined,
                                      size: 16,
                                    ),
                                    label: Text(s.email),
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(text: s.email),
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Email copied.'),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ],
                          if (s.notes.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              s.notes,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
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
