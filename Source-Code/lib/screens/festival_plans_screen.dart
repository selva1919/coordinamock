import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';
import 'add_festival_form_screen.dart';
import 'festival_comparison_screen.dart';

class FestivalPlansScreen extends StatefulWidget {
  const FestivalPlansScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<FestivalPlansScreen> createState() => _FestivalPlansScreenState();
}

class _FestivalPlansScreenState extends State<FestivalPlansScreen> {
  String _query = '';
  String _statusFilter = 'All';
  String _sortBy = 'Default';

  Future<void> _openAddPlanForm({FestivalPlan? existingPlan}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => AddFestivalFormScreen(
          controller: widget.controller,
          existingPlan: existingPlan,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Festival plans'),
        actions: [
          IconButton(
            tooltip: 'Compare plans',
            icon: const Icon(Icons.compare_arrows),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FestivalComparisonScreen(
                    controller: widget.controller,
                  ),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'Sort plans',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Default', child: Text('Default order')),
              PopupMenuItem(value: 'Name', child: Text('Name (A–Z)')),
              PopupMenuItem(value: 'Guests', child: Text('Guests (High–Low)')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-plans',
        onPressed: _openAddPlanForm,
        icon: const Icon(Icons.add),
        label: const Text('Add plan'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final plans = widget.controller.plans.where((p) {
            final matchesStatus = _statusFilter == 'All' ||
                (_statusFilter == 'Active' && p.isActive) ||
                (_statusFilter == 'Upcoming' && !p.isActive);
            if (!matchesStatus) return false;
            if (_query.isEmpty) return true;
            final q = _query.toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                p.venue.toLowerCase().contains(q);
          }).toList();
          if (_sortBy == 'Name') {
            plans.sort((a, b) => a.name.compareTo(b.name));
          } else if (_sortBy == 'Guests') {
            plans.sort((a, b) => b.expectedGuests.compareTo(a.expectedGuests));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search festival plans by name or venue',
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: ['All', 'Active', 'Upcoming']
                      .map(
                        (status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status),
                            selected: _statusFilter == status,
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              Expanded(
                child: plans.isEmpty
                    ? const EmptyState(
                        icon: Icons.celebration_outlined,
                        title: 'No festival plans yet',
                        subtitle: 'Tap Add plan to start coordinating one.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: plans.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final plan = plans[index];
                          return Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (plan.isActive)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.primaryContainer,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            'Active plan',
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                              color: colors.onPrimaryContainer,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        )
                                      else
                                        TextButton.icon(
                                          onPressed: () => widget.controller
                                              .setActivePlan(plan.id),
                                          icon: const Icon(
                                            Icons.radio_button_unchecked,
                                            size: 16,
                                          ),
                                          label: const Text('Set active'),
                                        ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: 'Edit plan',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => _openAddPlanForm(
                                          existingPlan: plan,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete plan',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          final ok =
                                              await showDeleteConfirmDialog(
                                            context,
                                            title: 'Delete festival plan?',
                                            message:
                                                'Remove "${plan.name}" from your plans?',
                                          );
                                          if (ok && context.mounted) {
                                            widget.controller
                                                .deletePlan(plan.id);
                                            showUndoDeleteSnackBar(
                                              context,
                                              label: plan.name,
                                              onUndo: () => widget.controller
                                                  .restorePlan(plan),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    plan.name,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${plan.dateRange} • ${plan.venue}',
                                    style: TextStyle(color: colors.primary),
                                  ),
                                  if (plan.description.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(plan.description),
                                  ],
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Chip(
                                        avatar: const Icon(
                                          Icons.people_outline,
                                          size: 16,
                                        ),
                                        label: Text(
                                          '${plan.expectedGuests} guests',
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      if (plan.budgetEstimate.isNotEmpty)
                                        Chip(
                                          avatar: const Icon(
                                            Icons.account_balance_wallet_outlined,
                                            size: 16,
                                          ),
                                          label: Text(plan.budgetEstimate),
                                          visualDensity: VisualDensity.compact,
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
          );
        },
      ),
    );
  }
}
