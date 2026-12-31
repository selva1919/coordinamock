enum NeedStatus { needed, ordered, ready }

extension NeedStatusX on NeedStatus {
  String get label {
    switch (this) {
      case NeedStatus.needed:
        return 'Needed';
      case NeedStatus.ordered:
        return 'Ordered';
      case NeedStatus.ready:
        return 'Ready';
    }
  }

  NeedStatus get next {
    switch (this) {
      case NeedStatus.needed:
        return NeedStatus.ordered;
      case NeedStatus.ordered:
        return NeedStatus.ready;
      case NeedStatus.ready:
        return NeedStatus.needed;
    }
  }

  static NeedStatus fromString(String value) {
    return NeedStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => NeedStatus.needed,
    );
  }
}

class FestivalNeed {
  const FestivalNeed({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unitCost,
    this.status = NeedStatus.needed,
    this.notes = '',
  });

  final String id;
  final String name;
  final String category;
  final int quantity;
  final double unitCost;
  final NeedStatus status;
  final String notes;

  double get totalCost => quantity * unitCost;

  FestivalNeed copyWith({
    String? id,
    String? name,
    String? category,
    int? quantity,
    double? unitCost,
    NeedStatus? status,
    String? notes,
  }) {
    return FestivalNeed(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unitCost: unitCost ?? this.unitCost,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unitCost': unitCost,
        'status': status.name,
        'notes': notes,
      };

  factory FestivalNeed.fromJson(Map<String, dynamic> json) => FestivalNeed(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        category: json['category'] as String? ?? 'Supplies',
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        unitCost: (json['unitCost'] as num?)?.toDouble() ?? 0,
        status: NeedStatusX.fromString(json['status'] as String? ?? ''),
        notes: json['notes'] as String? ?? '',
      );
}
