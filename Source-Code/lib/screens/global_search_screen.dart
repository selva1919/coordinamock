import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';
import 'festival_plans_screen.dart';
import 'journal_screen.dart';
import 'needs_management_screen.dart';

enum _SearchScope { all, plans, people, needs, journal }

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.controller,
    required this.onOpenTeamTab,
  });

  final FestivalController controller;
  final VoidCallback onOpenTeamTab;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _queryCtrl = TextEditingController();
  _SearchScope _scope = _SearchScope.all;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  String _scopeLabel(_SearchScope scope) {
    switch (scope) {
      case _SearchScope.all:
        return 'All';
      case _SearchScope.plans:
        return 'Plans';
      case _SearchScope.people:
        return 'People';
      case _SearchScope.needs:
        return 'Needs';
      case _SearchScope.journal:
        return 'Journal';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final query = _queryCtrl.text.trim().toLowerCase();

    final matchingPlans = (_scope == _SearchScope.all ||
            _scope == _SearchScope.plans)
        ? widget.controller.plans
            .where(
              (p) =>
                  query.isEmpty ||
                  p.name.toLowerCase().contains(query) ||
                  p.venue.toLowerCase().contains(query) ||
                  p.description.toLowerCase().contains(query) ||
                  p.dateRange.toLowerCase().contains(query),
            )
            .toList()
        : const [];

    final matchingPeople = (_scope == _SearchScope.all ||
            _scope == _SearchScope.people)
        ? widget.controller.volunteers
            .where(
              (v) =>
                  query.isEmpty ||
                  v.name.toLowerCase().contains(query) ||
                  v.role.toLowerCase().contains(query) ||
                  v.zone.toLowerCase().contains(query) ||
                  v.shift.toLowerCase().contains(query) ||
                  v.phone.toLowerCase().contains(query),
            )
            .toList()
        : const [];

    final matchingNeeds = (_scope == _SearchScope.all ||
            _scope == _SearchScope.needs)
        ? widget.controller.needs
            .where(
              (n) =>
                  query.isEmpty ||
                  n.name.toLowerCase().contains(query) ||
                  n.category.toLowerCase().contains(query) ||
                  n.notes.toLowerCase().contains(query) ||
                  n.status.name.toLowerCase().contains(query),
            )
            .toList()
        : const [];

    final matchingJournal = (_scope == _SearchScope.all ||
            _scope == _SearchScope.journal)
        ? widget.controller.journalEntries
            .where(
              (j) =>
                  query.isEmpty ||
                  j.title.toLowerCase().contains(query) ||
                  j.content.toLowerCase().contains(query) ||
                  j.author.toLowerCase().contains(query) ||
                  j.type.name.toLowerCase().contains(query),
            )
            .toList()
        : const [];

    final totalCount = matchingPlans.length +
        matchingPeople.length +
        matchingNeeds.length +
        matchingJournal.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Coordina')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _queryCtrl,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search plans, people, needs, journal...',
                suffixIcon: _queryCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _queryCtrl.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: _SearchScope.values
                  .map(
                    (scope) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_scopeLabel(scope)),
                        selected: _scope == scope,
                        onSelected: (_) => setState(() => _scope = scope),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: totalCount == 0
                ? EmptyState(
                    icon: Icons.search_off_outlined,
                    title: 'No matching records',
                    subtitle: query.isEmpty
                        ? 'Try searching for a festival plan, person, or item.'
                        : 'No results for "${_queryCtrl.text.trim()}".',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      if (matchingPlans.isNotEmpty) ...[
                        const SectionHeader(title: 'Festival plans'),
                        const SizedBox(height: 4),
                        ...matchingPlans.map(
                          (plan) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: Icon(
                                  Icons.layers_outlined,
                                  color: colors.primary,
                                ),
                                title: Text(plan.name),
                                subtitle:
                                    Text('${plan.dateRange} • ${plan.venue}'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => FestivalPlansScreen(
                                        controller: widget.controller,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (matchingPeople.isNotEmpty) ...[
                        const SectionHeader(title: 'People'),
                        const SizedBox(height: 4),
                        ...matchingPeople.map(
                          (person) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: Icon(
                                  Icons.person_outline,
                                  color: colors.secondary,
                                ),
                                title: Text(person.name),
                                subtitle:
                                    Text('${person.role} • ${person.zone}'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  widget.onOpenTeamTab();
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (matchingNeeds.isNotEmpty) ...[
                        const SectionHeader(title: 'Festival needs'),
                        const SizedBox(height: 4),
                        ...matchingNeeds.map(
                          (need) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: Icon(
                                  Icons.inventory_2_outlined,
                                  color: colors.tertiary,
                                ),
                                title: Text(need.name),
                                subtitle: Text(
                                  '${need.category} • Qty ${need.quantity}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => NeedsManagementScreen(
                                        controller: widget.controller,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (matchingJournal.isNotEmpty) ...[
                        const SectionHeader(title: 'Journal entries'),
                        const SizedBox(height: 4),
                        ...matchingJournal.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: Icon(
                                  Icons.menu_book_outlined,
                                  color: colors.primary,
                                ),
                                title: Text(entry.title),
                                subtitle: Text(
                                  entry.content,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => JournalScreen(
                                        controller: widget.controller,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
