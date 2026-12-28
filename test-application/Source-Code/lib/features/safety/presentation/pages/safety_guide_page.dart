import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/premium_banner_header.dart';

class _SafetyProtocol {
  const _SafetyProtocol({
    required this.category,
    required this.title,
    required this.summary,
    required this.icon,
    required this.accentColor,
    required this.steps,
  });

  final String category;
  final String title;
  final String summary;
  final IconData icon;
  final Color accentColor;
  final List<String> steps;
}

class SafetyGuidePage extends StatefulWidget {
  const SafetyGuidePage({super.key});

  @override
  State<SafetyGuidePage> createState() => _SafetyGuidePageState();
}

class _SafetyGuidePageState extends State<SafetyGuidePage> {
  static const String _checklistKey = 'stocka_safety_checklist_v1';

  static const List<String> _checklistItems = <String>[
    'Inspect shelves for expired or near-expiry batches',
    'Verify heavy cartons are stored on lower racks',
    'Keep storage aisles, exits & fire extinguishers clear',
    'Check temperature, humidity & seal integrity',
    'Label damaged or quarantined stock immediately',
    'Reconcile physical count with Stocka Ledger',
  ];

  static const List<_SafetyProtocol> _protocols = <_SafetyProtocol>[
    _SafetyProtocol(
      category: 'Expiry & FEFO',
      title: 'First-Expired, First-Out Rotation',
      summary: 'Prevent expired goods from reaching customers or communities.',
      icon: Icons.event_repeat_rounded,
      accentColor: AppColors.primaryLight,
      steps: <String>[
        'Place newer deliveries behind earlier-expiring batches on the same shelf.',
        'Record every product expiry date inside Stocka when creating or restocking SKUs.',
        'Review the Alerts → Expired tab daily and quarantine any batch past its date.',
        'Log removed expired items as Stock Out with note "Expired write-off" for audit clarity.',
      ],
    ),
    _SafetyProtocol(
      category: 'Storage',
      title: 'Safe Shelving & Load Limits',
      summary: 'Reduce collapse, fall, and moisture-damage hazards.',
      icon: Icons.shelves,
      accentColor: AppColors.bronze,
      steps: <String>[
        'Stack heaviest boxes on waist-to-floor levels and lighter packs on top shelves.',
        'Maintain at least 18 inches of clearance below fire sprinklers and ceiling lights.',
        'Store dry goods, paper, and electronics off the floor using pallets or sealed bins.',
        'Do not overhang cartons past shelf edges or block aisle walkways.',
      ],
    ),
    _SafetyProtocol(
      category: 'Handling',
      title: 'Damaged & Recalled Stock Protocol',
      summary: 'Isolate defective items quickly to keep communities safe.',
      icon: Icons.health_and_safety_rounded,
      accentColor: AppColors.danger,
      steps: <String>[
        'Immediately move leaking, punctured, or recalled items to a labeled quarantine zone.',
        'Update Stocka quantity using Adjustment so recalled units cannot be sold.',
        'Contact the assigned supplier from the Suppliers directory with SKU and batch notes.',
        'Document disposal or vendor return references inside the Stock Ledger.',
      ],
    ),
    _SafetyProtocol(
      category: 'Hygiene',
      title: 'Cleanliness & Pest Prevention',
      summary: 'Protect consumables, packaging, and stored essentials.',
      icon: Icons.cleaning_services_rounded,
      accentColor: AppColors.success,
      steps: <String>[
        'Wipe spills immediately and inspect nearby cartons for dampness or odor.',
        'Keep food, medical, and chemical supplies strictly separated by zone.',
        'Seal open bulk packs in airtight containers and label the opening date.',
        'Run a quick visual sweep at opening and closing shifts.',
      ],
    ),
    _SafetyProtocol(
      category: 'Audit',
      title: 'Weekly Safety & Stock Audit',
      summary: 'Keep records accurate and ready for inspections.',
      icon: Icons.fact_check_rounded,
      accentColor: AppColors.warning,
      steps: <String>[
        'Spot-check top-moving and low-stock SKUs against live Stocka balances.',
        'Export Products CSV and JSON Backup from Settings for off-device safekeeping.',
        'Verify contact numbers for suppliers and emergency services are current.',
      ],
    ),
  ];

  Set<int> _completed = <int>{};
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadChecklist();
  }

  Future<void> _loadChecklist() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> saved =
        prefs.getStringList(_checklistKey) ?? <String>[];
    if (!mounted) return;
    setState(() {
      _completed = saved.map(int.tryParse).whereType<int>().toSet();
    });
  }

  Future<void> _toggleCheck(int index) async {
    setState(() {
      if (_completed.contains(index)) {
        _completed.remove(index);
      } else {
        _completed.add(index);
      }
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _checklistKey,
      _completed.map((int e) => '$e').toList(),
    );
  }

  Future<void> _resetChecklist() async {
    setState(() => _completed.clear());
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_checklistKey);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = !Responsive.isCompact(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<String> categories = <String>[
      'All',
      ..._protocols.map((_SafetyProtocol p) => p.category),
    ];

    final List<_SafetyProtocol> visible = _selectedCategory == 'All'
        ? _protocols
        : _protocols
            .where((_SafetyProtocol p) => p.category == _selectedCategory)
            .toList();

    final double progress = _checklistItems.isEmpty
        ? 0
        : _completed.length / _checklistItems.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Guide'),
      ),
      body: ListView(
        padding: isWide ? AppSpacing.pageWide : AppSpacing.pageCompact,
        children: <Widget>[
          FadeSlideIn(
            child: PremiumBannerHeader(
              imageAsset: AppAssets.bannerAlerts,
              badgeLabel: 'SAFE COMMUNITIES',
              badgeIcon: Icons.shield_rounded,
              title: 'Safety & Handling Guide',
              subtitle:
                  'Daily checklists and best practices for safe, compliant inventory storage.',
              height: isWide ? 150 : 138,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Interactive persisted daily checklist
          FadeSlideIn(
            delay: const Duration(milliseconds: 55),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.checklist_rounded,
                          color: AppColors.success,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Daily Safety Checklist',
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              '${_completed.length} of ${_checklistItems.length} completed',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (_completed.isNotEmpty)
                        TextButton(
                          onPressed: _resetChecklist,
                          child: const Text('Reset'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double value, Widget? _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          backgroundColor: scheme.primaryContainer
                              .withValues(alpha: 0.55),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.success,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ..._checklistItems.asMap().entries.map(
                    (MapEntry<int, String> entry) {
                      final bool checked = _completed.contains(entry.key);
                      return CheckboxListTile(
                        value: checked,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColors.success,
                        onChanged: (_) => _toggleCheck(entry.key),
                        title: Text(
                          entry.value,
                          style: textTheme.bodyMedium?.copyWith(
                            decoration:
                                checked ? TextDecoration.lineThrough : null,
                            color: checked
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          Text('Safety Protocols', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((String cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          ...visible.asMap().entries.map(
            (MapEntry<int, _SafetyProtocol> entry) {
              final _SafetyProtocol protocol = entry.value;
              return FadeSlideIn(
                delay: Duration(milliseconds: 50 * (entry.key % 6)),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        initiallyExpanded: entry.key == 0,
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color:
                                protocol.accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            protocol.icon,
                            color: protocol.accentColor,
                          ),
                        ),
                        title: Text(
                          protocol.title,
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          protocol.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                        children: protocol.steps.asMap().entries.map(
                          (MapEntry<int, String> step) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 22,
                                    height: 22,
                                    margin: const EdgeInsets.only(top: 1),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${step.key + 1}',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      step.value,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ).toList(),
                      ),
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
