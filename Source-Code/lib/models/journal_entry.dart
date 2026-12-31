enum JournalEntryType { decision, note, progress }

extension JournalEntryTypeX on JournalEntryType {
  String get label {
    switch (this) {
      case JournalEntryType.decision:
        return 'Decision';
      case JournalEntryType.note:
        return 'Note';
      case JournalEntryType.progress:
        return 'Progress';
    }
  }

  static JournalEntryType fromString(String value) {
    return JournalEntryType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => JournalEntryType.note,
    );
  }
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.dateLabel,
    this.type = JournalEntryType.note,
  });

  final String id;
  final String title;
  final String content;
  final String author;
  final String dateLabel;
  final JournalEntryType type;

  JournalEntry copyWith({
    String? id,
    String? title,
    String? content,
    String? author,
    String? dateLabel,
    JournalEntryType? type,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      dateLabel: dateLabel ?? this.dateLabel,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'author': author,
        'dateLabel': dateLabel,
        'type': type.name,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        author: json['author'] as String? ?? 'Committee',
        dateLabel: json['dateLabel'] as String? ?? 'Today',
        type: JournalEntryTypeX.fromString(json['type'] as String? ?? ''),
      );
}
