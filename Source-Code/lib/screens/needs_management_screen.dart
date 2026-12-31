import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';
import '../utils/app_feedback.dart';
import '../widgets/widgets.dart';

class NeedsManagementScreen extends StatefulWidget {
  const NeedsManagementScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<NeedsManagementScreen> createState() => _NeedsManagementScreenState();
}

class _NeedsManagementScreenState extends State<NeedsManagementScreen> {
  NeedStatus? _statusFilter;
  String _sortBy = 'Default';

  Color _statusColor(BuildContext context, NeedStatus status) {
    final colors = Theme.of(context).colorScheme;
    switch (status) {
      case NeedStatus.needed:
        return colors.error;
      case NeedStatus.ordered:
        return colors.tertiary;
      case NeedStatus.ready:
        return colors.primary;
    }
  }

  void _openNeedSheet({FestivalNeed? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final categoryCtrl =
        TextEditingController(text: existing?.category ?? 'Supplies');
    final qtyCtrl = TextEditingController(text: '${existing?.quantity ?? 1}');
    final costCtrl = TextEditingController(text: '${existing?.unitCost ?? 0}');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var status = existing?.status ?? NeedStatus.needed;
    final isEditing = existing != null;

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
                      isEditing
                          ? 'Edit festival requirement'
                          : 'Add festival requirement',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Requirement name',
                        hintText: 'e.g. Sound mixer rental',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: categoryCtrl,
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Quantity'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: costCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Unit cost (\$)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<NeedStatus>(
                      segments: NeedStatus.values
                          .map(
                            (s) => ButtonSegment(
                              value: s,
                              label: Text(s.label),
                            ),
                          )
                          .toList(),
                      selected: {status},
                      onSelectionChanged: (values) {
                        setSheetState(() => status = values.first);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) {
                          AppFeedback.showError(
                            sheetContext,
                            'Please enter a requirement name.',
                          );
                          return;
                        }
                        final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
                        final cost =
                            double.tryParse(costCtrl.text.trim()) ?? 0.0;
                        if (isEditing) {
                          widget.controller.updateNeed(
                            existing.copyWith(
                              name: nameCtrl.text.trim(),
                              category: categoryCtrl.text.trim().isEmpty
                                  ? 'Supplies'
                                  : categoryCtrl.text.trim(),
                              quantity: qty < 1 ? 1 : qty,
                              unitCost: cost < 0 ? 0 : cost,
                              status: status,
                              notes: notesCtrl.text.trim(),
                            ),
                          );
                        } else {
                          widget.controller.addNeed(
                            name: nameCtrl.text,
                            category: categoryCtrl.text.isEmpty
                                ? 'Supplies'
                                : categoryCtrl.text,
                            quantity: qty < 1 ? 1 : qty,
                            unitCost: cost < 0 ? 0 : cost,
                            status: status,
                            notes: notesCtrl.text,
                          );
                        }
                        Navigator.pop(sheetContext);
                        AppFeedback.showSuccess(
                          context,
                          isEditing
                              ? 'Updated "${nameCtrl.text.trim()}"'
                              : 'Added "${nameCtrl.text.trim()}"',
                        );
                      },
                      child: Text(
                        isEditing ? 'Update requirement' : 'Save requirement',
                      ),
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
      appBar: AppBar(
        title: const Text('Festival needs'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort needs',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Default', child: Text('Default order')),
              PopupMenuItem(value: 'Cost', child: Text('Cost (High–Low)')),
              PopupMenuItem(
                value: 'Quantity',
                child: Text('Quantity (High–Low)'),
              ),
              PopupMenuItem(value: 'Name', child: Text('Name (A–Z)')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-needs',
        onPressed: _openNeedSheet,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Add need'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final items = widget.controller.needs.where((n) {
            return _statusFilter == null || n.status == _statusFilter;
          }).toList();
          if (_sortBy == 'Cost') {
            items.sort((a, b) => b.totalCost.compareTo(a.totalCost));
          } else if (_sortBy == 'Quantity') {
            items.sort((a, b) => b.quantity.compareTo(a.quantity));
          } else if (_sortBy == 'Name') {
            items.sort((a, b) => a.name.compareTo(b.name));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Items',
                            value: '${widget.controller.needs.length}',
                          ),
                        ),
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Ready',
                            value:
                                '${widget.controller.readyNeedsCount}/${widget.controller.needs.length}',
                          ),
                        ),
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Total cost',
                            value:
                                '\$${widget.controller.totalNeedsCost.toStringAsFixed(0)}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...NeedStatus.values.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(status.label),
                          selected: _statusFilter == status,
                          onSelected: (_) =>
                              setState(() => _statusFilter = status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No requirements here',
                        subtitle: 'Tap Add need to track supplies and costs.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final need = items[index];
                          final badgeColor = _statusColor(context, need.status);

                          return Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          need.name,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        onTap: () => widget.controller
                                            .cycleNeedStatus(need.id),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeColor.withValues(
                                              alpha: 0.14,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            need.status.label,
                                            style: TextStyle(
                                              color: badgeColor,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit requirement',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () =>
                                            _openNeedSheet(existing: need),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete requirement',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          final ok =
                                              await showDeleteConfirmDialog(
                                            context,
                                            title: 'Delete requirement?',
                                            message:
                                                'Remove "${need.name}" from festival needs?',
                                          );
                                          if (ok && context.mounted) {
                                            widget.controller
                                                .deleteNeed(need.id);
                                            showUndoDeleteSnackBar(
                                              context,
                                              label: need.name,
                                              onUndo: () => widget.controller
                                                  .restoreNeed(need),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${need.category} • Qty ${need.quantity} × \$${need.unitCost.toStringAsFixed(2)} = \$${need.totalCost.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (need.notes.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      need.notes,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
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

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
