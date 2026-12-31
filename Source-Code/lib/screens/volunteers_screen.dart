import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';

class VolunteersScreen extends StatefulWidget {
  const VolunteersScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<VolunteersScreen> createState() => _VolunteersScreenState();
}

class _VolunteersScreenState extends State<VolunteersScreen> {
  String _query = '';

  void _openAddVolunteerSheet() {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final shiftCtrl = TextEditingController(text: 'Sat 4–8 PM');
    final zoneCtrl = TextEditingController(text: 'Main Gate');
    final phoneCtrl = TextEditingController();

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
                  'Add volunteer',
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
                    if (nameCtrl.text.trim().isEmpty) return;
                    widget.controller.addVolunteer(
                      name: nameCtrl.text,
                      role: roleCtrl.text.isEmpty ? 'Helper' : roleCtrl.text,
                      shift: shiftCtrl.text.isEmpty ? 'TBD' : shiftCtrl.text,
                      zone:
                          zoneCtrl.text.isEmpty ? 'Main Park' : zoneCtrl.text,
                      phone: phoneCtrl.text,
                    );
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Save volunteer'),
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
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return v.name.toLowerCase().contains(q) ||
          v.role.toLowerCase().contains(q) ||
          v.zone.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Volunteer team')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-volunteers',
        onPressed: _openAddVolunteerSheet,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add volunteer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name, role, or zone',
              ),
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
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Switch(
                                value: member.isCheckedIn,
                                onChanged: (_) => widget.controller
                                    .toggleVolunteerCheckIn(member.id),
                              ),
                            ],
                          ),
                          onLongPress: () =>
                              widget.controller.deleteVolunteer(member.id),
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
