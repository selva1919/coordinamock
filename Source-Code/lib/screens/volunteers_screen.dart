import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';
import '../utils/app_feedback.dart';
import '../widgets/widgets.dart';

class VolunteersScreen extends StatefulWidget {
  const VolunteersScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<VolunteersScreen> createState() => _VolunteersScreenState();
}

class _VolunteersScreenState extends State<VolunteersScreen> {
  String _query = '';
  String _checkInFilter = 'All';
  String _sortBy = 'Default';

  void _openVolunteerSheet({VolunteerMember? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final roleCtrl = TextEditingController(text: existing?.role ?? '');
    final shiftCtrl =
        TextEditingController(text: existing?.shift ?? 'Sat 4–8 PM');
    final zoneCtrl = TextEditingController(text: existing?.zone ?? 'Main Gate');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final isEditing = existing != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'Edit volunteer' : 'Add volunteer',
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(labelText: 'Role'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: shiftCtrl,
                        decoration: const InputDecoration(labelText: 'Shift'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: zoneCtrl,
                        decoration: const InputDecoration(labelText: 'Zone'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Phone (optional)'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) {
                      AppFeedback.showError(
                        sheetContext,
                        'Please enter the volunteer name.',
                      );
                      return;
                    }
                    if (isEditing) {
                      widget.controller.updateVolunteer(
                        existing.copyWith(
                          name: nameCtrl.text.trim(),
                          role: roleCtrl.text.trim().isEmpty
                              ? 'Helper'
                              : roleCtrl.text.trim(),
                          shift: shiftCtrl.text.trim().isEmpty
                              ? 'TBD'
                              : shiftCtrl.text.trim(),
                          zone: zoneCtrl.text.trim().isEmpty
                              ? 'Main Park'
                              : zoneCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                        ),
                      );
                    } else {
                      widget.controller.addVolunteer(
                        name: nameCtrl.text,
                        role: roleCtrl.text.isEmpty ? 'Helper' : roleCtrl.text,
                        shift: shiftCtrl.text.isEmpty ? 'TBD' : shiftCtrl.text,
                        zone: zoneCtrl.text.isEmpty
                            ? 'Main Park'
                            : zoneCtrl.text,
                        phone: phoneCtrl.text,
                      );
                    }
                    Navigator.pop(sheetContext);
                    AppFeedback.showSuccess(
                      context,
                      isEditing
                          ? 'Updated volunteer "${nameCtrl.text.trim()}"'
                          : 'Added volunteer "${nameCtrl.text.trim()}"',
                    );
                  },
                  child: Text(isEditing ? 'Update volunteer' : 'Save volunteer'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filtered = widget.controller.volunteers.where((v) {
      final matchesCheckIn = _checkInFilter == 'All' ||
          (_checkInFilter == 'Checked in' && v.isCheckedIn) ||
          (_checkInFilter == 'Pending' && !v.isCheckedIn);
      if (!matchesCheckIn) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return v.name.toLowerCase().contains(q) ||
          v.role.toLowerCase().contains(q) ||
          v.zone.toLowerCase().contains(q);
    }).toList();
    if (_sortBy == 'Name') {
      filtered.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'Zone') {
      filtered.sort((a, b) => a.zone.compareTo(b.zone));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Volunteer team'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort volunteers',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Default', child: Text('Default order')),
              PopupMenuItem(value: 'Name', child: Text('Name (A–Z)')),
              PopupMenuItem(value: 'Zone', child: Text('Zone (A–Z)')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-volunteers',
        onPressed: _openVolunteerSheet,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add volunteer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name, role, or zone',
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: ['All', 'Checked in', 'Pending']
                  .map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(status),
                        selected: _checkInFilter == status,
                        onSelected: (_) =>
                            setState(() => _checkInFilter = status),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No volunteers found',
                    subtitle: 'Try another search term or add a helper.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final member = filtered[index];
                      return Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: member.isCheckedIn
                                ? colors.primaryContainer
                                : colors.surfaceContainerHighest,
                            foregroundColor: member.isCheckedIn
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                            child: Text(
                              member.name.isEmpty
                                  ? '?'
                                  : member.name[0].toUpperCase(),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          title: Text(
                            member.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${member.role} • ${member.zone}\n${member.shift}${member.phone.isNotEmpty ? ' • ${member.phone}' : ''}',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: member.isCheckedIn,
                                onChanged: (_) => widget.controller
                                    .toggleVolunteerCheckIn(member.id),
                              ),
                              IconButton(
                                tooltip: 'Edit volunteer',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openVolunteerSheet(existing: member),
                              ),
                              IconButton(
                                tooltip: 'Delete volunteer',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  final ok = await showDeleteConfirmDialog(
                                    context,
                                    title: 'Remove volunteer?',
                                    message:
                                        'Remove ${member.name} from the team?',
                                  );
                                  if (ok && context.mounted) {
                                    widget.controller
                                        .deleteVolunteer(member.id);
                                    showUndoDeleteSnackBar(
                                      context,
                                      label: member.name,
                                      onUndo: () => widget.controller
                                          .restoreVolunteer(member),
                                    );
                                  }
                                },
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
  }
}
