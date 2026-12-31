import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';

class FestivalPlansScreen extends StatefulWidget {
  const FestivalPlansScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<FestivalPlansScreen> createState() => _FestivalPlansScreenState();
}

class _FestivalPlansScreenState extends State<FestivalPlansScreen> {
  String _query = '';

  void _openAddPlanSheet() {
    final nameCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'Aug 15 – 16');
    final venueCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();
    final guestsCtrl = TextEditingController(text: '150');
    final descCtrl = TextEditingController();
    var makeActive = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Create festival plan',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Festival name',
                        hintText: 'e.g. Harvest Street Fair',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Dates'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: guestsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Expected guests',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: venueCtrl,
                      decoration: const InputDecoration(labelText: 'Venue'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: budgetCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Budget estimate (optional)',
                        hintText: 'e.g. \$1,800',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Set as active festival'),
                      value: makeActive,
                      onChanged: (value) =>
                          setSheetState(() => makeActive = value),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty ||
                            venueCtrl.text.trim().isEmpty) {
                          return;
                        }
                        final guests =
                            int.tryParse(guestsCtrl.text.trim()) ?? 100;
                        widget.controller.addPlan(
                          name: nameCtrl.text,
                          dateRange:
                              dateCtrl.text.isEmpty ? 'TBD' : dateCtrl.text,
                          venue: venueCtrl.text,
                          budgetEstimate: budgetCtrl.text,
                          expectedGuests: guests,
                          description: descCtrl.text,
                          setActive: makeActive,
                        );
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('Save festival plan'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Festival plans')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-plans',
        onPressed: _openAddPlanSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add plan'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final plans = widget.controller.plans.where((p) {
            if (_query.isEmpty) return true;
            final q = _query.toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                p.venue.toLowerCase().contains(q);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search festival plans by name or venue',
                  ),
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
                                        tooltip: 'Delete plan',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => widget.controller
                                            .deletePlan(plan.id),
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
