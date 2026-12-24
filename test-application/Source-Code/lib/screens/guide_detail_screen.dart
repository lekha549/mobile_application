import 'package:flutter/material.dart';

import '../data/stocka_controller.dart';

/// Displays practical safety tips and interactive checklist steps for a guide.
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.controller,
    required this.guideId,
  });

  final StockaController controller;
  final String guideId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final guide = controller.findGuideById(guideId);
        if (guide == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Safety Guide')),
            body: const Center(child: Text('Guide not found.')),
          );
        }

        final done = guide.completedStepsCount;
        final total = guide.steps.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(guide.phase.label),
            actions: [
              TextButton.icon(
                onPressed: done == 0
                    ? null
                    : () => controller.resetChecklist(guide.id),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reset'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Text(
                guide.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                guide.summary,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Essential Safety Tips',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...guide.keyTips.map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '•  ',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                              Expanded(
                                child: Text(tip, style: textTheme.bodyMedium),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Response Checklist',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '$done / $total',
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: guide.progress,
                  minHeight: 7,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < guide.steps.length; i++) ...[
                      CheckboxListTile(
                        value: guide.steps[i].isDone,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (_) => controller.toggleChecklistStep(
                          guide.id,
                          guide.steps[i].id,
                        ),
                        title: Text(
                          guide.steps[i].text,
                          style: textTheme.bodyMedium?.copyWith(
                            decoration: guide.steps[i].isDone
                                ? TextDecoration.lineThrough
                                : null,
                            color: guide.steps[i].isDone
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (i < guide.steps.length - 1) const Divider(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
