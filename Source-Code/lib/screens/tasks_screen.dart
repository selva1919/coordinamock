import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';
import '../utils/app_feedback.dart';
import '../widgets/widgets.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _filter = 'All';
  String _sortBy = 'Default';

  void _openAddTaskSheet() {
    final titleCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'Logistics');
    final assigneeCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: 'Sat 2 PM');
    var priority = TaskPriority.medium;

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
                      'New coordination task',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Task title'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: categoryCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Category'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: dueCtrl,
                            decoration: const InputDecoration(labelText: 'Due'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: assigneeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Assigned to'),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<TaskPriority>(
                      segments: TaskPriority.values
                          .map(
                            (p) => ButtonSegment(
                              value: p,
                              label: Text(p.label),
                            ),
                          )
                          .toList(),
                      selected: {priority},
                      onSelectionChanged: (values) {
                        setSheetState(() => priority = values.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) {
                          AppFeedback.showError(
                            sheetContext,
                            'Please enter a task title.',
                          );
                          return;
                        }
                        widget.controller.addTask(
                          title: titleCtrl.text,
                          category: categoryCtrl.text.isEmpty
                              ? 'General'
                              : categoryCtrl.text,
                          assignee: assigneeCtrl.text.isEmpty
                              ? 'Unassigned'
                              : assigneeCtrl.text,
                          dueLabel: dueCtrl.text.isEmpty ? 'Soon' : dueCtrl.text,
                          priority: priority,
                        );
                        Navigator.pop(sheetContext);
                        AppFeedback.showSuccess(
                          context,
                          'Added task "${titleCtrl.text.trim()}"',
                        );
                      },
                      child: const Text('Add task'),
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

  Color _priorityColor(BuildContext context, TaskPriority priority) {
    final colors = Theme.of(context).colorScheme;
    switch (priority) {
      case TaskPriority.high:
        return colors.error;
      case TaskPriority.medium:
        return colors.tertiary;
      case TaskPriority.low:
        return colors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.controller.tasks.where((task) {
      if (_filter == 'Open') return !task.isCompleted;
      if (_filter == 'Done') return task.isCompleted;
      return true;
    }).toList();
    if (_sortBy == 'Priority') {
      tasks.sort((a, b) => a.priority.index.compareTo(b.priority.index));
    } else if (_sortBy == 'Title') {
      tasks.sort((a, b) => a.title.compareTo(b.title));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coordination tasks'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort tasks',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Default', child: Text('Default order')),
              PopupMenuItem(
                value: 'Priority',
                child: Text('Priority (High–Low)'),
              ),
              PopupMenuItem(value: 'Title', child: Text('Title (A–Z)')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-tasks',
        onPressed: _openAddTaskSheet,
        icon: const Icon(Icons.add_task),
        label: const Text('Add task'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Readiness progress',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${widget.controller.completedTaskCount}/${widget.controller.tasks.length} done',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: widget.controller.taskProgress,
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'All', label: Text('All')),
                ButtonSegment(value: 'Open', label: Text('Open')),
                ButtonSegment(value: 'Done', label: Text('Done')),
              ],
              selected: {_filter},
              onSelectionChanged: (values) =>
                  setState(() => _filter = values.first),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const EmptyState(
                    icon: Icons.task_alt_outlined,
                    title: 'No tasks match this filter',
                    subtitle: 'Switch filters or add a new task below.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final badgeColor = _priorityColor(context, task.priority);
                      return Card(
                        margin: EdgeInsets.zero,
                        child: CheckboxListTile(
                          value: task.isCompleted,
                          onChanged: (_) =>
                              widget.controller.toggleTask(task.id),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${task.category} • ${task.assignee} • Due ${task.dueLabel}',
                            ),
                          ),
                          secondary: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  task.priority.label,
                                  style: TextStyle(
                                    color: badgeColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete task',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  final ok = await showDeleteConfirmDialog(
                                    context,
                                    title: 'Delete task?',
                                    message:
                                        'Remove "${task.title}" from your task list?',
                                  );
                                  if (ok && context.mounted) {
                                    widget.controller.deleteTask(task.id);
                                    showUndoDeleteSnackBar(
                                      context,
                                      label: task.title,
                                      onUndo: () =>
                                          widget.controller.restoreTask(task),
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
