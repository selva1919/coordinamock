class FestivalPlan {
  const FestivalPlan({
    required this.id,
    required this.name,
    required this.dateRange,
    required this.venue,
    this.budgetEstimate = '',
    this.expectedGuests = 100,
    this.description = '',
    this.isActive = false,
  });

  final String id;
  final String name;
  final String dateRange;
  final String venue;
  final String budgetEstimate;
  final int expectedGuests;
  final String description;
  final bool isActive;

  FestivalPlan copyWith({
    String? id,
    String? name,
    String? dateRange,
    String? venue,
    String? budgetEstimate,
    int? expectedGuests,
    String? description,
    bool? isActive,
  }) {
    return FestivalPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      dateRange: dateRange ?? this.dateRange,
      venue: venue ?? this.venue,
      budgetEstimate: budgetEstimate ?? this.budgetEstimate,
      expectedGuests: expectedGuests ?? this.expectedGuests,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dateRange': dateRange,
        'venue': venue,
        'budgetEstimate': budgetEstimate,
        'expectedGuests': expectedGuests,
        'description': description,
        'isActive': isActive,
      };

  factory FestivalPlan.fromJson(Map<String, dynamic> json) => FestivalPlan(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        dateRange: json['dateRange'] as String? ?? '',
        venue: json['venue'] as String? ?? '',
        budgetEstimate: json['budgetEstimate'] as String? ?? '',
        expectedGuests: (json['expectedGuests'] as num?)?.toInt() ?? 100,
        description: json['description'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? false,
      );
}
