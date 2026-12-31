import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';
import '../utils/app_feedback.dart';
import '../widgets/widgets.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  JournalEntryType? _typeFilter;
  String _query = '';
  String _sortBy = 'Default';

  Color _typeColor(BuildContext context, JournalEntryType type) {
    final colors = Theme.of(context).colorScheme;
    switch (type) {
      case JournalEntryType.decision:
        return colors.tertiary;
      case JournalEntryType.progress:
        return colors.primary;
      case JournalEntryType.note:
        return colors.secondary;
    }
  }

  IconData _typeIcon(JournalEntryType type) {
    switch (type) {
      case JournalEntryType.decision:
        return Icons.gavel_outlined;
      case JournalEntryType.progress:
        return Icons.trending_up;
      case JournalEntryType.note:
        return Icons.sticky_note_2_outlined;
    }
  }

  void _openEntrySheet({JournalEntry? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    final authorCtrl = TextEditingController(
      text: existing?.author ?? widget.controller.userEmail ?? 'Committee',
    );
    var type = existing?.type ?? JournalEntryType.decision;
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
                      isEditing ? 'Edit journal entry' : 'New journal entry',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<JournalEntryType>(
                      segments: JournalEntryType.values
                          .map(
                            (t) => ButtonSegment(
                              value: t,
                              label: Text(t.label),
                            ),
                          )
                          .toList(),
                      selected: {type},
                      onSelectionChanged: (values) =>
                          setSheetState(() => type = values.first),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Entry title',
                        hintText: 'e.g. Confirmed backup generator vendor',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: contentCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Details',
                        hintText: 'Record the decision, note, or progress...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: authorCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Recorded by'),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty ||
                            contentCtrl.text.trim().isEmpty) {
                          AppFeedback.showError(
                            sheetContext,
                            'Please enter both a title and details.',
                          );
                          return;
                        }
                        if (isEditing) {
                          widget.controller.updateJournalEntry(
                            existing.copyWith(
                              title: titleCtrl.text.trim(),
                              content: contentCtrl.text.trim(),
                              author: authorCtrl.text.trim().isEmpty
                                  ? 'Committee'
                                  : authorCtrl.text.trim(),
                              type: type,
                            ),
                          );
                        } else {
                          widget.controller.addJournalEntry(
                            title: titleCtrl.text,
                            content: contentCtrl.text,
                            author: authorCtrl.text.isEmpty
                                ? 'Committee'
                                : authorCtrl.text,
                            type: type,
                          );
                        }
                        Navigator.pop(sheetContext);
                        AppFeedback.showSuccess(
                          context,
                          isEditing
                              ? 'Updated journal entry'
                              : 'Saved journal entry',
                        );
                      },
                      child: Text(isEditing ? 'Update entry' : 'Save entry'),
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
        title: const Text('Festival journal'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort journal',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Default', child: Text('Default order')),
              PopupMenuItem(value: 'Title', child: Text('Title (A–Z)')),
              PopupMenuItem(value: 'Author', child: Text('Author (A–Z)')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-journal',
        onPressed: _openEntrySheet,
        icon: const Icon(Icons.edit_note),
        label: const Text('New entry'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final entries = widget.controller.journalEntries.where((entry) {
            final matchesType =
                _typeFilter == null || entry.type == _typeFilter;
            final q = _query.toLowerCase();
            final matchesQuery = q.isEmpty ||
                entry.title.toLowerCase().contains(q) ||
                entry.content.toLowerCase().contains(q);
            return matchesType && matchesQuery;
          }).toList();
          if (_sortBy == 'Title') {
            entries.sort((a, b) => a.title.compareTo(b.title));
          } else if (_sortBy == 'Author') {
            entries.sort((a, b) => a.author.compareTo(b.author));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search decisions, notes, or progress',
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
                      selected: _typeFilter == null,
                      onSelected: (_) => setState(() => _typeFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...JournalEntryType.values.map(
                      (type) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(type.label),
                          selected: _typeFilter == type,
                          onSelected: (_) => setState(() => _typeFilter = type),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? const EmptyState(
                        icon: Icons.menu_book_outlined,
                        title: 'No journal entries yet',
                        subtitle:
                            'Capture key festival decisions and progress logs.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final accent = _typeColor(context, entry.type);
                          return Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              _typeIcon(entry.type),
                                              size: 14,
                                              color: accent,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              entry.type.label,
                                              style: TextStyle(
                                                color: accent,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: 'Edit entry',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () =>
                                            _openEntrySheet(existing: entry),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete entry',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          final ok =
                                              await showDeleteConfirmDialog(
                                            context,
                                            title: 'Delete journal entry?',
                                            message:
                                                'Remove "${entry.title}" from the journal?',
                                          );
                                          if (ok && context.mounted) {
                                            widget.controller
                                                .deleteJournalEntry(entry.id);
                                            showUndoDeleteSnackBar(
                                              context,
                                              label: entry.title,
                                              onUndo: () => widget.controller
                                                  .restoreJournalEntry(entry),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry.title,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(entry.content),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${entry.author} • ${entry.dateLabel}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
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
