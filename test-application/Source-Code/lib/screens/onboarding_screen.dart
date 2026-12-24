import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/status_colors.dart';
import '../data/stocka_controller.dart';

/// Welcoming multi-step onboarding introducing how Stocka helps communities
/// organize supplies before and during emergencies.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.controller,
  });

  final StockaController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _pageCount = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _currentPage == _pageCount - 1;

  Future<void> _goNext() async {
    if (_isLastPage) {
      await widget.controller.completeOnboarding();
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _goBack() async {
    if (_currentPage == 0) return;
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _skip() async {
    await widget.controller.completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = StatusColors.of(context);

    final pages = [
      _OnboardingPageData(
        badge: 'WELCOME TO ${AppConstants.appName.toUpperCase()}',
        title: 'Prepared communities\nrespond with confidence',
        description:
            'Stocka brings your essential supply records, safety steps, and '
            'readiness updates together in one calm, easy-to-use space.',
        accentColor: colorScheme.primary,
        accentContainer: colorScheme.primaryContainer,
        heroIcon: Icons.shield_outlined,
        secondaryIcon: Icons.inventory_2_outlined,
        highlights: const [
          _OnboardingHighlight(
            icon: Icons.wifi_off_outlined,
            text: 'Works completely offline — even when networks go down',
          ),
          _OnboardingHighlight(
            icon: Icons.lock_open_outlined,
            text: 'No login required — open and act immediately',
          ),
          _OnboardingHighlight(
            icon: Icons.groups_outlined,
            text: 'Built for neighborhood teams, shelters, and local groups',
          ),
        ],
      ),
      _OnboardingPageData(
        badge: 'BEFORE AN INCIDENT',
        title: 'Organize supplies\nbefore you need them',
        description:
            'Keep water, food, first-aid, lighting, and tools neatly cataloged '
            'so nothing is forgotten or past its expiry date.',
        accentColor: statusColors.ok,
        accentContainer: statusColors.okContainer,
        heroIcon: Icons.inventory_outlined,
        secondaryIcon: Icons.event_available_outlined,
        highlights: const [
          _OnboardingHighlight(
            icon: Icons.notifications_active_outlined,
            text: 'Spot low-stock, empty, and expiring items automatically',
          ),
          _OnboardingHighlight(
            icon: Icons.location_on_outlined,
            text: 'Record exact shelves, totes, and storage locations',
          ),
          _OnboardingHighlight(
            icon: Icons.checklist_outlined,
            text: 'Follow monthly audit and site-safety checklists',
          ),
        ],
      ),
      _OnboardingPageData(
        badge: 'DURING AN INCIDENT',
        title: 'Track changes calmly\nwhen every minute counts',
        description:
            'Log supplies handed out or restocked in seconds and keep clear '
            'response steps right at your fingertips.',
        accentColor: statusColors.warning,
        accentContainer: statusColors.warningContainer,
        heroIcon: Icons.emergency_outlined,
        secondaryIcon: Icons.history_outlined,
        highlights: const [
          _OnboardingHighlight(
            icon: Icons.exposure_outlined,
            text: 'Quick + and − buttons update stock quantities immediately',
          ),
          _OnboardingHighlight(
            icon: Icons.menu_book_outlined,
            text: 'Practical distribution and outage response guidance',
          ),
          _OnboardingHighlight(
            icon: Icons.fact_check_outlined,
            text: 'Automatic activity log records every team adjustment',
          ),
        ],
      ),
      _OnboardingPageData(
        badge: 'CLEAR STATUS ANYTIME',
        title: 'Share a clear picture\nof current readiness',
        description:
            'Check your community readiness score at a glance and copy a '
            'plain-text status summary for shift handovers or coordinators.',
        accentColor: colorScheme.primary,
        accentContainer: colorScheme.secondaryContainer,
        heroIcon: Icons.summarize_outlined,
        secondaryIcon: Icons.verified_outlined,
        highlights: const [
          _OnboardingHighlight(
            icon: Icons.dashboard_outlined,
            text: 'Instant readiness score and prioritized alert list',
          ),
          _OnboardingHighlight(
            icon: Icons.copy_outlined,
            text: 'One-tap copyable report of stock and shortages',
          ),
          _OnboardingHighlight(
            icon: Icons.dark_mode_outlined,
            text: 'Light and dark themes designed for clear readability',
          ),
        ],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppConstants.appName,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const Spacer(),
                      if (!_isLastPage)
                        TextButton(
                          onPressed: _skip,
                          child: const Text('Skip'),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _OnboardingPageView(data: pages[index]);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    children: [
                      _PageIndicator(
                        count: pages.length,
                        currentIndex: _currentPage,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          if (_currentPage > 0) ...[
                            OutlinedButton(
                              onPressed: _goBack,
                              child: const Text('Back'),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _goNext,
                              icon: Icon(
                                _isLastPage
                                    ? Icons.check_circle_outline
                                    : Icons.arrow_forward,
                                size: 20,
                              ),
                              label: Text(
                                _isLastPage ? 'Get Started' : 'Next',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isLastPage
                            ? 'Sample community supplies are ready to explore — '
                                'edit or reset them anytime in Settings.'
                            : 'Step ${_currentPage + 1} of ${pages.length}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.badge,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.accentContainer,
    required this.heroIcon,
    required this.secondaryIcon,
    required this.highlights,
  });

  final String badge;
  final String title;
  final String description;
  final Color accentColor;
  final Color accentContainer;
  final IconData heroIcon;
  final IconData secondaryIcon;
  final List<_OnboardingHighlight> highlights;
}

class _OnboardingHighlight {
  const _OnboardingHighlight({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OnboardingIllustration(
            accentColor: data.accentColor,
            accentContainer: data.accentContainer,
            heroIcon: data.heroIcon,
            secondaryIcon: data.secondaryIcon,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: data.accentContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              data.badge,
              style: textTheme.labelSmall?.copyWith(
                color: data.accentColor,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.title,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.description,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                children: [
                  for (var i = 0; i < data.highlights.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: data.accentContainer.withAlpha(170),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              data.highlights[i].icon,
                              size: 18,
                              color: data.accentColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                data.highlights[i].text,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < data.highlights.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingIllustration extends StatelessWidget {
  const _OnboardingIllustration({
    required this.accentColor,
    required this.accentContainer,
    required this.heroIcon,
    required this.secondaryIcon,
  });

  final Color accentColor;
  final Color accentContainer;
  final IconData heroIcon;
  final IconData secondaryIcon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardSurface = isDark ? const Color(0xFF13201E) : Colors.white;

    return Container(
      width: double.infinity,
      height: 176,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentContainer.withAlpha(isDark ? 170 : 210),
            accentContainer.withAlpha(isDark ? 80 : 95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accentColor.withAlpha(isDark ? 90 : 50),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -18,
            right: -12,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withAlpha(isDark ? 35 : 22),
              ),
            ),
          ),
          Positioned(
            bottom: -24,
            left: -18,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withAlpha(isDark ? 28 : 18),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withAlpha(isDark ? 60 : 35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  heroIcon,
                  size: 52,
                  color: accentColor,
                ),
              ),
            ],
          ),
          Positioned(
            right: 28,
            bottom: 22,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withAlpha(70),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                secondaryIcon,
                size: 22,
                color: cardSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? colorScheme.primary
                : colorScheme.outlineVariant.withAlpha(180),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}
