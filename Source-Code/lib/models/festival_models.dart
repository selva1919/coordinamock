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

class FestivalEvent {
  const FestivalEvent({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.timeSlot,
    required this.venue,
    required this.coordinator,
    required this.category,
    this.notes = '',
    this.rsvpCount = 0,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String timeSlot;
  final String venue;
  final String coordinator;
  final String category;
  final String notes;
  final int rsvpCount;

  FestivalEvent copyWith({
    String? id,
    String? title,
    String? dateLabel,
    String? timeSlot,
    String? venue,
    String? coordinator,
    String? category,
    String? notes,
    int? rsvpCount,
  }) {
    return FestivalEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      dateLabel: dateLabel ?? this.dateLabel,
      timeSlot: timeSlot ?? this.timeSlot,
      venue: venue ?? this.venue,
      coordinator: coordinator ?? this.coordinator,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      rsvpCount: rsvpCount ?? this.rsvpCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateLabel': dateLabel,
        'timeSlot': timeSlot,
        'venue': venue,
        'coordinator': coordinator,
        'category': category,
        'notes': notes,
        'rsvpCount': rsvpCount,
      };

  factory FestivalEvent.fromJson(Map<String, dynamic> json) => FestivalEvent(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        dateLabel: json['dateLabel'] as String? ?? '',
        timeSlot: json['timeSlot'] as String? ?? '',
        venue: json['venue'] as String? ?? '',
        coordinator: json['coordinator'] as String? ?? '',
        category: json['category'] as String? ?? 'Community',
        notes: json['notes'] as String? ?? '',
        rsvpCount: (json['rsvpCount'] as num?)?.toInt() ?? 0,
      );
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

class VolunteerMember {
  const VolunteerMember({
    required this.id,
    required this.name,
    required this.role,
    required this.shift,
    required this.zone,
    this.phone = '',
    this.isCheckedIn = false,
  });

  final String id;
  final String name;
  final String role;
  final String shift;
  final String zone;
  final String phone;
  final bool isCheckedIn;

  VolunteerMember copyWith({
    String? id,
    String? name,
    String? role,
    String? shift,
    String? zone,
    String? phone,
    bool? isCheckedIn,
  }) {
    return VolunteerMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      shift: shift ?? this.shift,
      zone: zone ?? this.zone,
      phone: phone ?? this.phone,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'shift': shift,
        'zone': zone,
        'phone': phone,
        'isCheckedIn': isCheckedIn,
      };

  factory VolunteerMember.fromJson(Map<String, dynamic> json) =>
      VolunteerMember(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? 'Helper',
        shift: json['shift'] as String? ?? '',
        zone: json['zone'] as String? ?? 'Main Park',
        phone: json['phone'] as String? ?? '',
        isCheckedIn: json['isCheckedIn'] as bool? ?? false,
      );
}

class FestivalAnnouncement {
  const FestivalAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.author,
    required this.timestampLabel,
    this.isPinned = false,
  });

  final String id;
  final String title;
  final String message;
  final String author;
  final String timestampLabel;
  final bool isPinned;

  FestivalAnnouncement copyWith({
    String? id,
    String? title,
    String? message,
    String? author,
    String? timestampLabel,
    bool? isPinned,
  }) {
    return FestivalAnnouncement(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      author: author ?? this.author,
      timestampLabel: timestampLabel ?? this.timestampLabel,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'author': author,
        'timestampLabel': timestampLabel,
        'isPinned': isPinned,
      };

  factory FestivalAnnouncement.fromJson(Map<String, dynamic> json) =>
      FestivalAnnouncement(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        author: json['author'] as String? ?? 'Committee',
        timestampLabel: json['timestampLabel'] as String? ?? 'Just now',
        isPinned: json['isPinned'] as bool? ?? false,
      );
}
