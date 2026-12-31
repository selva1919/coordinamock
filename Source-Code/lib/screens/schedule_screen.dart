import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../utils/app_feedback.dart';
import '../widgets/widgets.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const _categories = ['All', 'Cultural', 'Food', 'Music', 'Workshop'];
  String _selectedCategory = 'All';
  String _sortBy = 'Default';

  void _openAddEventSheet() {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'Sat, Jan 16');
    final timeCtrl = TextEditingController(text: '7:00 PM – 8:00 PM');
    final venueCtrl = TextEditingController();
    final coordinatorCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var category = 'Cultural';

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
                      'Add festival event',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Event title'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration: const InputDecoration(labelText: 'Date'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: timeCtrl,
                            decoration: const InputDecoration(labelText: 'Time'),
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
                      controller: coordinatorCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Coordinator'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: _categories
                          .where((c) => c != 'All')
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => category = value);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Notes (optional)'),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty ||
                            venueCtrl.text.trim().isEmpty) {
                          AppFeedback.showError(
                            sheetContext,
                            'Please enter both an event title and venue.',
                          );
                          return;
                        }
                        widget.controller.addEvent(
                          title: titleCtrl.text,
                          dateLabel: dateCtrl.text.isEmpty
                              ? 'TBD'
                              : dateCtrl.text,
                          timeSlot: timeCtrl.text.isEmpty
                              ? 'TBD'
                              : timeCtrl.text,
                          venue: venueCtrl.text,
                          coordinator: coordinatorCtrl.text.isEmpty
                              ? 'Committee'
                              : coordinatorCtrl.text,
                          category: category,
                          notes: notesCtrl.text,
                        );
                        Navigator.pop(sheetContext);
                        AppFeedback.showSuccess(
                          context,
                          'Added "${titleCtrl.text.trim()}" to schedule',
                        );
                      },
                      child: const Text('Save event'),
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
    final filtered = widget.controller.events.where((event) {
      return _selectedCategory == 'All' || event.category == _selectedCategory;
    }).toList();
    if (_sortBy == 'Title') {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    } else if (_sortBy == 'RSVPs') {
      filtered.sort((a, b) => b.rsvpCount.compareTo(a.rsvpCount));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Festival schedule'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort events',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Default', child: Text('Default order')),
              PopupMenuItem(value: 'Title', child: Text('Title (A–Z)')),
              PopupMenuItem(value: 'RSVPs', child: Text('RSVPs (High–Low)')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-schedule',
        onPressed: _openAddEventSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add event'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return FilterChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                );
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: 'No events here yet',
                    subtitle: 'Tap Add event to schedule something fun.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final event = filtered[index];
                      return Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Chip(
                                    label: Text(event.category),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Delete event',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () async {
                                      final ok = await showDeleteConfirmDialog(
                                        context,
                                        title: 'Delete event?',
                                        message:
                                            'Remove "${event.title}" from the schedule?',
                                      );
                                      if (ok && context.mounted) {
                                        widget.controller.deleteEvent(event.id);
                                        showUndoDeleteSnackBar(
                                          context,
                                          label: event.title,
                                          onUndo: () => widget.controller
                                              .restoreEvent(event),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                              Text(
                                event.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${event.dateLabel} • ${event.timeSlot}',
                                style: TextStyle(color: colors.primary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${event.venue} • Lead: ${event.coordinator}',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              if (event.notes.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(event.notes),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: 18,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('${event.rsvpCount} attending'),
                                  const Spacer(),
                                  FilledButton.tonalIcon(
                                    onPressed: () => widget.controller
                                        .incrementRsvp(event.id),
                                    icon: const Icon(Icons.thumb_up_outlined,
                                        size: 18),
                                    label: const Text('RSVP +1'),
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
  }
}
