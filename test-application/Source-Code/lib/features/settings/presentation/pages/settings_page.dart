import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/export_service.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';
import '../../../inventory/presentation/pages/categories_page.dart';
import '../../../inventory/presentation/pages/reports_page.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = context.watch<SettingsController>();
    final InventoryController inventory = context.watch<InventoryController>();
    final AuthController auth = context.watch<AuthController>();
    final bool isWide = !Responsive.isCompact(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: isWide ? AppSpacing.pageWide : AppSpacing.pageCompact,
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  FadeSlideIn(
                    child: PremiumBannerHeader(
                      imageAsset: AppAssets.bannerReports,
                      badgeLabel: 'STOCKA v${AppConstants.appVersion}',
                      badgeIcon: Icons.workspace_premium_rounded,
                      title: settings.settings.businessName,
                      subtitle: AppConstants.appTagline,
                      height: isWide ? 140 : 128,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 55),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Business & Preferences',
                            style: textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: <Widget>[
                              ListTile(
                                leading: const Icon(Icons.storefront_rounded),
                                title: const Text('Business Name'),
                                subtitle: Text(settings.settings.businessName),
                                trailing:
                                    const Icon(Icons.edit_outlined, size: 18),
                                onTap: () =>
                                    _editBusinessName(context, settings),
                              ),
                              const Divider(indent: 56),
                              ListTile(
                                leading: const Icon(
                                    Icons.currency_exchange_rounded),
                                title: const Text('Currency'),
                                subtitle: Text(
                                  '${settings.settings.currencyCode} (${settings.settings.currencySymbol})',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () => _pickCurrency(context, settings),
                              ),
                              const Divider(indent: 56),
                              ListTile(
                                leading: const Icon(
                                    Icons.notifications_active_rounded),
                                title: const Text('Default Reorder Threshold'),
                                subtitle: Text(
                                  '${settings.settings.defaultReorderPoint} units for new products',
                                ),
                                trailing:
                                    const Icon(Icons.edit_outlined, size: 18),
                                onTap: () =>
                                    _editReorderDefault(context, settings),
                              ),
                              const Divider(indent: 56),
                              SwitchListTile(
                                secondary:
                                    const Icon(Icons.view_agenda_rounded),
                                title: const Text('Compact Product Cards'),
                                subtitle:
                                    const Text('Show tighter spacing on lists'),
                                value: settings.settings.compactCards,
                                onChanged: settings.setCompactCards,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Appearance', style: textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Theme Mode',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Switch between Warm Ivory Light and Rich Espresso Dark.',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SegmentedButton<AppThemeMode>(
                                segments: AppThemeMode.values
                                    .map(
                                      (AppThemeMode m) =>
                                          ButtonSegment<AppThemeMode>(
                                        value: m,
                                        label: Text(m.label),
                                        icon: Icon(
                                          switch (m) {
                                            AppThemeMode.system =>
                                              Icons.brightness_auto_rounded,
                                            AppThemeMode.light =>
                                              Icons.light_mode_rounded,
                                            AppThemeMode.dark =>
                                              Icons.dark_mode_rounded,
                                          },
                                        ),
                                      ),
                                    )
                                    .toList(),
                                selected: <AppThemeMode>{
                                  settings.settings.themeMode
                                },
                                onSelectionChanged:
                                    (Set<AppThemeMode> selection) {
                                  settings.setThemeMode(selection.first);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Catalog & Analytics',
                            style: textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: <Widget>[
                              ListTile(
                                leading: const Icon(Icons.label_rounded),
                                title: const Text('Manage Categories'),
                                subtitle: Text(
                                  '${inventory.categories.length} categories configured',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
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
                                title: const Text('Reports & Valuation'),
                                subtitle: const Text(
                                  'Margins, stock health, and CSV exports',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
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
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Data & Backup (Offline-First)',
                            style: textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: <Widget>[
                              ListTile(
                                leading: const Icon(Icons.download_rounded),
                                title: const Text('Export Products CSV'),
                                subtitle:
                                    const Text('Spreadsheet-ready stock list'),
                                onTap: inventory.products.isEmpty
                                    ? null
                                    : () async {
                                        final String csv =
                                            inventory.generateInventoryCsv();
                                        await ExportService.shareText(
                                          content: csv,
                                          subject: 'Stocka Products CSV',
                                          fileName: 'stocka_products.csv',
                                          mimeType: 'text/csv',
                                        );
                                        if (context.mounted && kIsWeb) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Products CSV copied to clipboard.',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                              ),
                              const Divider(indent: 56),
                              ListTile(
                                leading: const Icon(Icons.backup_rounded),
                                title: const Text('Export JSON Backup'),
                                subtitle: const Text(
                                  'Full snapshot of products, suppliers & ledger',
                                ),
                                onTap: () async {
                                  final String json =
                                      await inventory.exportBackup();
                                  await ExportService.shareText(
                                    content: json,
                                    subject: 'Stocka Full Backup JSON',
                                    fileName: 'stocka_backup.json',
                                    mimeType: 'application/json',
                                  );
                                  if (context.mounted && kIsWeb) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'JSON backup copied to clipboard.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                              const Divider(indent: 56),
                              ListTile(
                                leading: const Icon(Icons.restore_rounded),
                                title: const Text('Restore from JSON Backup'),
                                subtitle: const Text(
                                  'Paste a Stocka JSON backup to restore data',
                                ),
                                onTap: () =>
                                    _restoreBackupDialog(context, inventory),
                              ),
                              const Divider(indent: 56),
                              ListTile(
                                leading:
                                    const Icon(Icons.playlist_add_rounded),
                                title: const Text('Load Starter Catalog'),
                                subtitle: const Text(
                                  'Populates editable sample items into local storage',
                                ),
                                onTap: () async {
                                  final bool ok = await showConfirmDialog(
                                    context: context,
                                    title: 'Load starter catalog?',
                                    message:
                                        'This will replace current inventory with the editable starter catalog.',
                                    confirmLabel: 'Load Catalog',
                                  );
                                  if (!ok) return;
                                  await inventory.loadStarterCatalog();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('Starter catalog loaded.'),
                                      ),
                                    );
                                  }
                                },
                              ),
                              const Divider(indent: 56),
                              ListTile(
                                leading: Icon(
                                  Icons.delete_forever_rounded,
                                  color: scheme.error,
                                ),
                                title: Text(
                                  'Clear All Inventory Data',
                                  style: TextStyle(color: scheme.error),
                                ),
                                subtitle: const Text(
                                  'Permanently deletes all local records',
                                ),
                                onTap: () async {
                                  final bool ok = await showConfirmDialog(
                                    context: context,
                                    title: 'Clear all data?',
                                    message:
                                        'This permanently removes all products, categories, suppliers, and stock movements from this device.',
                                    confirmLabel: 'Delete Everything',
                                    isDestructive: true,
                                  );
                                  if (!ok) return;
                                  await inventory.clearAllData();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('All local data cleared.'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (auth.currentUser != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 210),
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            foregroundColor: scheme.primary,
                            child: Text(
                              auth.currentUser!.initials,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          title: Text(auth.currentUser!.fullName),
                          subtitle: Text(
                            auth.currentUser!.phoneNumber.isNotEmpty
                                ? '${auth.currentUser!.email}\n${auth.currentUser!.phoneNumber}'
                                : auth.currentUser!.email,
                          ),
                          isThreeLine:
                              auth.currentUser!.phoneNumber.isNotEmpty,
                          trailing: TextButton.icon(
                            onPressed: () async {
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
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Sign Out'),
                          ),
                        ),
                      ),
                    ),
                  ],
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

  Future<void> _editBusinessName(
    BuildContext context,
    SettingsController settings,
  ) async {
    final TextEditingController ctrl =
        TextEditingController(text: settings.settings.businessName);
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Business Name'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Enter store name'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(ctrl.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (result != null) {
      await settings.setBusinessName(result);
    }
    ctrl.dispose();
  }

  Future<void> _editReorderDefault(
    BuildContext context,
    SettingsController settings,
  ) async {
    final TextEditingController ctrl = TextEditingController(
      text: '${settings.settings.defaultReorderPoint}',
    );
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Default Reorder Point'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(suffixText: 'units'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(ctrl.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (result != null) {
      final int parsed = int.tryParse(result.trim()) ?? 5;
      await settings.setDefaultReorderPoint(parsed);
    }
    ctrl.dispose();
  }

  Future<void> _pickCurrency(
    BuildContext context,
    SettingsController settings,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return ListView(
          shrinkWrap: true,
          children: AppConstants.supportedCurrencies.map((CurrencyOption opt) {
            final bool selected = opt.code == settings.settings.currencyCode;
            return ListTile(
              leading: CircleAvatar(
                child: Text(opt.symbol),
              ),
              title: Text('${opt.label} (${opt.code})'),
              trailing: selected ? const Icon(Icons.check_rounded) : null,
              onTap: () {
                settings.setCurrency(code: opt.code, symbol: opt.symbol);
                Navigator.of(sheetContext).pop();
              },
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _restoreBackupDialog(
    BuildContext context,
    InventoryController inventory,
  ) async {
    final TextEditingController ctrl = TextEditingController();
    final String? json = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Restore JSON Backup'),
          content: SizedBox(
            width: 420,
            child: TextField(
              controller: ctrl,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Paste exported Stocka JSON backup here…',
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(ctrl.text),
              child: const Text('Restore'),
            ),
          ],
        );
      },
    );
    ctrl.dispose();

    if (json == null || json.trim().isEmpty) return;

    try {
      await inventory.importBackup(json.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup restored successfully.')),
        );
      }
    } on AppException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    }
  }
}
