import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../inventory/domain/entities/inventory_summary.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';
import '../../../inventory/presentation/pages/categories_page.dart';
import '../../../inventory/presentation/pages/movements_page.dart';
import '../../../inventory/presentation/pages/reports_page.dart';
import '../../../inventory/presentation/pages/suppliers_page.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController auth = context.watch<AuthController>();
    final InventoryController inventory = context.watch<InventoryController>();
    final SettingsController settings = context.watch<SettingsController>();
    final InventorySummary summary = inventory.summary;
    final bool isWide = !Responsive.isCompact(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final String displayName = auth.currentUser?.fullName ?? 'Stocka Manager';
    final String displayEmail =
        auth.currentUser?.email ?? settings.settings.businessName;
    final String displayPhone = auth.currentUser?.phoneNumber ?? '';
    final String initials = auth.currentUser?.initials ?? 'SM';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: isWide ? AppSpacing.pageWide : AppSpacing.pageCompact,
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Editorial profile header card
                  FadeSlideIn(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color:
                                AppColors.primaryLight.withValues(alpha: 0.14),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: Image.asset(
                              AppAssets.bannerReports,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    const Color(0xFF24140B)
                                        .withValues(alpha: 0.90),
                                    const Color(0xFF5C3A21)
                                        .withValues(alpha: 0.72),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(22),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: AppColors.sandalSoftLight,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.sandal,
                                      width: 2.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initials,
                                    style: textTheme.headlineSmall?.copyWith(
                                      color: AppColors.primaryLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            textTheme.headlineSmall?.copyWith(
                                          color: const Color(0xFFFFFBF6),
                                          fontSize: 22,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        displayEmail,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: const Color(0xFFF3E2CB),
                                        ),
                                      ),
                                      if (displayPhone.isNotEmpty) ...<Widget>[
                                        const SizedBox(height: 2),
                                        Text(
                                          displayPhone,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: AppColors.sandal,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Account overview mini stats
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 55),
                    child: AppCard(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _MiniStat(
                              label: 'Total SKUs',
                              value: CurrencyFormatter.formatQuantity(
                                summary.totalSkus,
                              ),
                            ),
                          ),
                          const _StatDivider(),
                          Expanded(
                            child: _MiniStat(
                              label: 'Ledger Logs',
                              value: CurrencyFormatter.formatQuantity(
                                summary.totalMovementsCount,
                              ),
                            ),
                          ),
                          const _StatDivider(),
                          Expanded(
                            child: _MiniStat(
                              label: 'Suppliers',
                              value: CurrencyFormatter.formatQuantity(
                                summary.supplierCount,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Inventory Workspace', style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(Icons.receipt_long_rounded),
                            title: const Text('Stock Ledger'),
                            subtitle: Text(
                              '${summary.totalMovementsCount} recorded movements',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const MovementsPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(indent: 56),
                          ListTile(
                            leading: const Icon(Icons.local_shipping_rounded),
                            title: const Text('Suppliers Directory'),
                            subtitle: Text(
                              '${summary.supplierCount} active partners',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SuppliersPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(indent: 56),
                          ListTile(
                            leading: const Icon(Icons.label_rounded),
                            title: const Text('Categories'),
                            subtitle: Text(
                              '${summary.categoryCount} collections configured',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const CategoriesPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(indent: 56),
                          ListTile(
                            leading: const Icon(Icons.insights_rounded),
                            title: const Text('Reports & Analytics'),
                            subtitle: const Text(
                              'Valuation, margins & CSV exports',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ReportsPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Preferences & Account', style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 145),
                    child: AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(Icons.tune_rounded),
                            title: const Text('App Settings & Backup'),
                            subtitle: Text(
                              '${settings.settings.businessName} · ${settings.settings.currencyCode} · ${settings.settings.themeMode.label}',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsPage(),
                                ),
                              );
                            },
                          ),
                          if (auth.currentUser != null) ...<Widget>[
                            const Divider(indent: 56),
                            ListTile(
                              leading: Icon(
                                Icons.logout_rounded,
                                color: scheme.error,
                              ),
                              title: Text(
                                'Sign Out',
                                style: TextStyle(
                                  color: scheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: const Text(
                                'Your local inventory stays safe on this device',
                              ),
                              onTap: () async {
                                final bool ok = await showConfirmDialog(
                                  context: context,
                                  title: 'Sign out?',
                                  message:
                                      'Your local inventory stays safely stored on this device. You can sign back in anytime.',
                                  confirmLabel: 'Sign Out',
                                );
                                if (ok) {
                                  await auth.logout();
                                }
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Text(
                      '${AppConstants.appName} v${AppConstants.appVersion} · ${AppConstants.appTagline}',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
