import 'package:flutter/material.dart';

import '../data/stocka_controller.dart';
import '../models/safety_guide.dart';
import '../widgets/settings_sheet.dart';
import 'guide_detail_screen.dart';

/// Safety guidance and response checklists split into Before and During phases.
class GuidanceScreen extends StatefulWidget {
  const GuidanceScreen({
    super.key,
    required this.controller,
  });

  final StockaController controller;

  @override
  State<GuidanceScreen> createState() => _GuidanceScreenState();
}

class _GuidanceScreenState extends State<GuidanceScreen> {
  GuidePhase _selectedPhase = GuidePhase.beforeIncident;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final guides = widget.controller.guidesForPhase(_selectedPhase);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Safety Guidance'),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => SettingsSheet.show(context, widget.controller),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              SegmentedButton<GuidePhase>(
                segments: const [
                  ButtonSegment(
                    value: GuidePhase.beforeIncident,
                    icon: Icon(Icons.event_available_outlined),
                    label: Text('Before Incident'),
                  ),
                  ButtonSegment(
                    value: GuidePhase.duringIncident,
                    icon: Icon(Icons.emergency_outlined),
                    label: Text('During Incident'),
                  ),
                ],
                selected: {_selectedPhase},
                onSelectionChanged: (selection) {
                  setState(() => _selectedPhase = selection.first);
                },
              ),
              const SizedBox(height: 16),
              Text(
                _selectedPhase == GuidePhase.beforeIncident
                    ? 'Routine checks and preparation steps to keep supplies ready.'
                    : 'Clear response actions for calm, coordinated distribution.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              ...guides.map(
                (guide) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _GuideCard(
                    guide: guide,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GuideDetailScreen(
                            controller: widget.controller,
                            guideId: guide.id,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.guide,
    required this.onTap,
  });

  final SafetyGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final done = guide.completedStepsCount;
    final total = guide.steps.length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withAlpha(150),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      guide.phase.icon,
                      color: colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.title,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '$done of $total steps complete',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                guide.summary,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: guide.progress,
                  minHeight: 6,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
