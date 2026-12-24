import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/summary_formatter.dart';
import '../data/stocka_controller.dart';

/// Displays a plain-text status snapshot users can copy and share instantly.
class StatusSummaryScreen extends StatelessWidget {
  const StatusSummaryScreen({
    super.key,
    required this.controller,
  });

  final StockaController controller;

  Future<void> _copyReport(BuildContext context, String report) async {
    await Clipboard.setData(ClipboardData(text: report));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status summary copied to clipboard.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final report = SummaryFormatter.buildStatusReport(
          items: controller.items,
          guides: controller.guides,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Status Summary'),
            actions: [
              IconButton(
                tooltip: 'Copy report',
                icon: const Icon(Icons.copy_outlined),
                onPressed: () => _copyReport(context, report),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Share this snapshot at shift handovers or with community '
                'response coordinators.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    report,
                    style: textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      height: 1.45,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _copyReport(context, report),
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copy Summary'),
              ),
            ],
          ),
        );
      },
    );
  }
}
