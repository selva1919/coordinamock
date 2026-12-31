enum TaskPriority { high, medium, low }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  static TaskPriority fromString(String value) {
    return TaskPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

class FestivalTask {
  const FestivalTask({
    required this.id,
    required this.title,
    required this.category,
    required this.assignee,
    required this.dueLabel,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String category;
  final String assignee;
  final String dueLabel;
  final TaskPriority priority;
  final bool isCompleted;

  FestivalTask copyWith({
    String? id,
    String? title,
    String? category,
    String? assignee,
    String? dueLabel,
    TaskPriority? priority,
    bool? isCompleted,
  }) {
    return FestivalTask(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      assignee: assignee ?? this.assignee,
      dueLabel: dueLabel ?? this.dueLabel,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'assignee': assignee,
        'dueLabel': dueLabel,
        'priority': priority.name,
        'isCompleted': isCompleted,
      };

  factory FestivalTask.fromJson(Map<String, dynamic> json) => FestivalTask(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? 'Logistics',
        assignee: json['assignee'] as String? ?? 'Unassigned',
        dueLabel: json['dueLabel'] as String? ?? 'Soon',
        priority: TaskPriorityX.fromString(json['priority'] as String? ?? ''),
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
