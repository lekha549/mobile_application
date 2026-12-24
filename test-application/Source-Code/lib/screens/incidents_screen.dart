import 'package:flutter/material.dart';

import '../core/theme/status_colors.dart';
import '../core/utils/date_utils.dart';
import '../data/stocka_controller.dart';
import '../models/incident.dart';
import '../widgets/empty_state_view.dart';

/// Displays and manages community emergency incidents linked to the dashboard.
class IncidentsScreen extends StatefulWidget {
  const IncidentsScreen({
    super.key,
    required this.controller,
    this.openReportOnStart = false,
  });

  final StockaController controller;
  final bool openReportOnStart;

  @override
  State<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends State<IncidentsScreen> {
  IncidentStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    if (widget.openReportOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showReportSheet();
      });
    }
  }

  Future<void> _showReportSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReportIncidentSheet(controller: widget.controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColors = StatusColors.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final filtered = widget.controller.incidents.where((inc) {
          if (_selectedStatus == null) return true;
          return inc.status == _selectedStatus;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Incidents'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showReportSheet,
            icon: const Icon(Icons.add_alert_outlined),
            label: const Text('Report Incident'),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          'All (${widget.controller.incidents.length})',
                        ),
                        selected: _selectedStatus == null,
                        onSelected: (_) =>
                            setState(() => _selectedStatus = null),
                      ),
                    ),
                    ...IncidentStatus.values.map((status) {
                      final count = widget.controller.incidents
                          .where((i) => i.status == status)
                          .length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${status.label} ($count)'),
                          selected: _selectedStatus == status,
                          onSelected: (selected) {
                            setState(
                              () => _selectedStatus = selected ? status : null,
                            );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.verified_outlined,
                        title: _selectedStatus == null
                            ? 'No incidents reported'
                            : 'No ${_selectedStatus!.label.toLowerCase()} incidents',
                        message:
                            'Report an active emergency or monitoring advisory '
                            'to coordinate supplies and response steps.',
                        actionLabel: 'Report Incident',
                        onAction: _showReportSheet,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final incident = filtered[index];
                          final (fg, bg) = switch (incident.status) {
                            IncidentStatus.active => (
                                statusColors.danger,
                                statusColors.dangerContainer,
                              ),
                            IncidentStatus.monitoring => (
                                statusColors.warning,
                                statusColors.warningContainer,
                              ),
                            IncidentStatus.resolved => (
                                statusColors.ok,
                                statusColors.okContainer,
                              ),
                          };

                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: bg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          incident.severity.icon,
                                          size: 20,
                                          color: fg,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              incident.title,
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              incident.location.isEmpty
                                                  ? '${incident.severity.label} severity'
                                                  : '${incident.severity.label} • ${incident.location}',
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        tooltip: 'Update incident',
                                        onSelected: (value) async {
                                          if (value == 'active') {
                                            await widget.controller
                                                .updateIncidentStatus(
                                              incident.id,
                                              IncidentStatus.active,
                                            );
                                          } else if (value == 'monitoring') {
                                            await widget.controller
                                                .updateIncidentStatus(
                                              incident.id,
                                              IncidentStatus.monitoring,
                                            );
                                          } else if (value == 'resolved') {
                                            await widget.controller
                                                .updateIncidentStatus(
                                              incident.id,
                                              IncidentStatus.resolved,
                                            );
                                          } else if (value == 'delete') {
                                            await widget.controller
                                                .deleteIncident(incident.id);
                                          }
                                        },
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                            value: 'active',
                                            child: Text('Mark Active'),
                                          ),
                                          PopupMenuItem(
                                            value: 'monitoring',
                                            child: Text('Set Monitoring'),
                                          ),
                                          PopupMenuItem(
                                            value: 'resolved',
                                            child: Text('Mark Resolved'),
                                          ),
                                          PopupMenuDivider(),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Remove'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (incident.notes.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      incident.notes,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: bg,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          incident.status.label,
                                          style: TextStyle(
                                            color: fg,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Started ${StockaDateUtils.formatDateTime(incident.startedAt)}',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReportIncidentSheet extends StatefulWidget {
  const _ReportIncidentSheet({required this.controller});

  final StockaController controller;

  @override
  State<_ReportIncidentSheet> createState() => _ReportIncidentSheetState();
}

class _ReportIncidentSheetState extends State<_ReportIncidentSheet> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  IncidentSeverity _severity = IncidentSeverity.high;
  IncidentStatus _status = IncidentStatus.active;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Enter an incident title.');
      return;
    }
    await widget.controller.addIncident(
      title: title,
      location: _locationController.text,
      severity: _severity,
      status: _status,
      notes: _notesController.text,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Report Incident',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Incident title *',
                hintText: 'e.g. Water Main Break — West Block',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Affected location',
                hintText: 'e.g. Community Hall or Sector B',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Severity',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: IncidentSeverity.values.map((item) {
                return ChoiceChip(
                  avatar: Icon(item.icon, size: 16),
                  label: Text(item.label),
                  selected: _severity == item,
                  onSelected: (_) => setState(() => _severity = item),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            SegmentedButton<IncidentStatus>(
              segments: const [
                ButtonSegment(
                  value: IncidentStatus.active,
                  label: Text('Active'),
                ),
                ButtonSegment(
                  value: IncidentStatus.monitoring,
                  label: Text('Monitoring'),
                ),
              ],
              selected: {_status},
              onSelectionChanged: (selection) {
                setState(() => _status = selection.first);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Response notes (optional)',
                hintText: 'Key actions or supplies needed',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.add_alert_outlined),
              label: const Text('Save Incident'),
            ),
          ],
        ),
      ),
    );
  }
}
