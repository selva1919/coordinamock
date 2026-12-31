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
