/// Growth state of a planted crop.
enum CropStatus { growing, harvested, atRisk }

/// A crop planted on a farm and (usually) irrigated by a water source.
class Crop {
  const Crop({
    required this.id,
    required this.name,
    required this.type,
    required this.farmId,
    required this.plantedAt,
    required this.status,
    this.waterSourceId,
  });

  final String id;
  final String name;

  /// Crop family, e.g. coffee, sorghum, barley.
  final String type;

  /// Id of the farm this crop is planted on.
  final String farmId;

  final DateTime plantedAt;
  final CropStatus status;

  /// Irrigating source, when the crop is irrigated.
  final String? waterSourceId;

  Crop copyWith({
    String? name,
    String? type,
    String? farmId,
    DateTime? plantedAt,
    CropStatus? status,
    String? waterSourceId,
  }) {
    return Crop(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      farmId: farmId ?? this.farmId,
      plantedAt: plantedAt ?? this.plantedAt,
      status: status ?? this.status,
      waterSourceId: waterSourceId ?? this.waterSourceId,
    );
  }
}
