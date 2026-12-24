import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/status_colors.dart';
import '../core/utils/date_utils.dart';
import '../data/seed_data.dart';
import '../data/stocka_controller.dart';
import '../models/organization.dart';

enum _OrgSetupMode { create, join }

/// Lets signed-in users create a new organization with a generated invitation
/// code, join an existing organization using an invitation code, copy or
/// regenerate the code, and view local team members.
class OrganizationScreen extends StatefulWidget {
  const OrganizationScreen({
    super.key,
    required this.controller,
    this.startInJoinMode = false,
  });

  final StockaController controller;
  final bool startInJoinMode;

  @override
  State<OrganizationScreen> createState() => _OrganizationScreenState();
}

class _OrganizationScreenState extends State<OrganizationScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _codeController = TextEditingController();

  late _OrgSetupMode _mode;
  bool _showSwitchPanel = false;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _mode = widget.startInJoinMode
        ? _OrgSetupMode.join
        : _OrgSetupMode.create;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invitation code $code copied to clipboard.')),
      );
    }
  }

  Future<void> _handleCreate() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _isBusy = true;
    });

    final result = await widget.controller.createOrganization(
      name: _nameController.text,
      description: _descriptionController.text,
    );

    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (result.isSuccess) {
        _nameController.clear();
        _descriptionController.clear();
        _showSwitchPanel = false;
      } else {
        _errorMessage = result.errorMessage;
      }
    });

    if (result.isSuccess && result.organization != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Created "${result.organization!.name}" '
            '(code ${result.organization!.inviteCode}).',
          ),
        ),
      );
    }
  }

  Future<void> _handleJoin() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _isBusy = true;
    });

    final result = await widget.controller.joinOrganizationByCode(
      _codeController.text,
    );

    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (result.isSuccess) {
        _codeController.clear();
        _showSwitchPanel = false;
      } else {
        _errorMessage = result.errorMessage;
      }
    });

    if (result.isSuccess && result.organization != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Joined "${result.organization!.name}".'),
        ),
      );
    }
  }

  Future<void> _handleRegenerate(Organization org) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Regenerate invitation code?'),
        content: const Text(
          'A new code will replace the current one. Existing members stay in '
          'the organization, while new members must use the updated code.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final result = await widget.controller.regenerateInviteCode(org.id);
    if (!mounted) return;
    if (result.isSuccess && result.organization != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'New invitation code: ${result.organization!.inviteCode}',
          ),
        ),
      );
    } else if (result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.errorMessage!)),
      );
    }
  }

  Future<void> _handleLeave(Organization org) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave organization?'),
        content: Text(
          'You will be removed from "${org.name}". You can rejoin anytime '
          'using its invitation code.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.controller.leaveCurrentOrganization();
      if (mounted) {
        setState(() {
          _showSwitchPanel = false;
          _errorMessage = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Left "${org.name}".')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = StatusColors.of(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final org = widget.controller.currentOrganization;
        final members = org == null
            ? const []
            : widget.controller.membersForOrganization(org.id);
        final canManage =
            org != null && widget.controller.canManageOrganization(org);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Organization'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (org != null && !_showSwitchPanel) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.corporate_fare_outlined,
                                size: 24,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    org.name,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${members.length} '
                                    '${members.length == 1 ? 'member' : 'members'}'
                                    ' • Created ${StockaDateUtils.formatShortDate(org.createdAt)}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (org.description.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            org.description,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.vpn_key_outlined,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Invitation Code',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Share this code so community members and '
                          'coordinators can join "${org.name}".',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withAlpha(110),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colorScheme.primary.withAlpha(90),
                            ),
                          ),
                          child: SelectableText(
                            org.inviteCode,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _copyCode(org.inviteCode),
                                icon: const Icon(Icons.copy_outlined, size: 18),
                                label: const Text('Copy Code'),
                              ),
                            ),
                            if (canManage) ...[
                              const SizedBox(width: 10),
                              OutlinedButton.icon(
                                onPressed: () => _handleRegenerate(org),
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text('New Code'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Members on This Device',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: members.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No local accounts have joined yet.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < members.length; i++) ...[
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      colorScheme.primaryContainer,
                                  foregroundColor: colorScheme.primary,
                                  child: Text(
                                    members[i].initials,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  members[i].fullName,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(members[i].email),
                                trailing: Chip(
                                  label: Text(
                                    members[i].role.shortLabel,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              if (i < members.length - 1) const Divider(),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showSwitchPanel = true;
                      _errorMessage = null;
                    });
                  },
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Create or Join Another Organization'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _handleLeave(org),
                  style: TextButton.styleFrom(
                    foregroundColor: statusColors.danger,
                  ),
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Leave Organization'),
                ),
              ] else ...[
                if (org != null) ...[
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _showSwitchPanel = false;
                        _errorMessage = null;
                      });
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: Text('Back to ${org.name}'),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  'Create a new community organization or join an existing one '
                  'using an invitation code.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<_OrgSetupMode>(
                  segments: const [
                    ButtonSegment(
                      value: _OrgSetupMode.create,
                      icon: Icon(Icons.add_business_outlined),
                      label: Text('Create'),
                    ),
                    ButtonSegment(
                      value: _OrgSetupMode.join,
                      icon: Icon(Icons.vpn_key_outlined),
                      label: Text('Join with Code'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _mode = selection.first;
                      _errorMessage = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: statusColors.dangerContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 20,
                                  color: statusColors.danger,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: statusColors.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (_mode == _OrgSetupMode.create) ...[
                          TextField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Organization name *',
                              hintText: 'e.g. Harborview Emergency Hub',
                              prefixIcon: Icon(Icons.corporate_fare_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _descriptionController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Description (optional)',
                              hintText: 'Neighborhood or response team scope',
                              alignLabelWithHint: true,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: _isBusy ? null : _handleCreate,
                            icon: const Icon(Icons.add_business_outlined),
                            label: const Text('Create & Generate Code'),
                          ),
                        ] else ...[
                          TextField(
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            autocorrect: false,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Invitation code *',
                              hintText: 'STK-XXXX-XXXX',
                              prefixIcon: Icon(Icons.vpn_key_outlined),
                            ),
                          ),
                          if (widget.controller.hasDemoOrganization) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer
                                    .withAlpha(110),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Try sample code: '
                                      '${SeedData.demoInviteCode}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _codeController.text =
                                            SeedData.demoInviteCode;
                                      });
                                    },
                                    child: const Text('Use'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: _isBusy ? null : _handleJoin,
                            icon: const Icon(Icons.group_add_outlined),
                            label: const Text('Join Organization'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
