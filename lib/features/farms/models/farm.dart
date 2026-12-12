/// Lifecycle state of a farm.
enum FarmStatus { active, inactive, needsAttention }

/// A farm owned by a [Farmer] and linked to crops and water sources.
class Farm {
  const Farm({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.region,
    required this.areaHectares,
    required this.cropIds,
    required this.waterSourceIds,
    required this.status,
  });

  final String id;
  final String name;

  /// Id of the owning farmer (`farmer-001` style).
  final String ownerId;

  final String region;
  final double areaHectares;
  final List<String> cropIds;
  final List<String> waterSourceIds;
  final FarmStatus status;

  Farm copyWith({
    String? name,
    String? ownerId,
    String? region,
    double? areaHectares,
    List<String>? cropIds,
    List<String>? waterSourceIds,
    FarmStatus? status,
  }) {
    return Farm(
      id: id,
      name: name ?? this.name,
      ownerId: ownerId ?? this.ownerId,
      region: region ?? this.region,
      areaHectares: areaHectares ?? this.areaHectares,
      cropIds: cropIds ?? this.cropIds,
      waterSourceIds: waterSourceIds ?? this.waterSourceIds,
      status: status ?? this.status,
    );
  }
}
