/// A farmer who owns one or more farms.
class Farmer {
  const Farmer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.region,
    required this.joinedAt,
    this.notes,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String region;
  final DateTime joinedAt;
  final String? notes;

  Farmer copyWith({
    String? name,
    String? phone,
    String? email,
    String? region,
    DateTime? joinedAt,
    String? notes,
  }) {
    return Farmer(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      region: region ?? this.region,
      joinedAt: joinedAt ?? this.joinedAt,
      notes: notes ?? this.notes,
    );
  }
}
