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
