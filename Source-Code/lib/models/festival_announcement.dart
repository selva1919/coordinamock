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
