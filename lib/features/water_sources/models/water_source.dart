/// Operational state of a water source.
enum WaterSourceStatus { active, inactive, maintenance }

/// A water source (well, spring, canal, tank…) serving a farm.
class WaterSource {
  const WaterSource({
    required this.id,
    required this.name,
    required this.type,
    required this.region,
    required this.status,
    this.farmId,
    this.lastTestAt,
  });

  final String id;
  final String name;

  /// Source kind, e.g. well, spring, canal, collection tank.
  final String type;

  final String region;

  /// Farm this source primarily serves, when applicable.
  final String? farmId;

  final WaterSourceStatus status;
  final DateTime? lastTestAt;

  WaterSource copyWith({
    String? name,
    String? type,
    String? region,
    String? farmId,
    WaterSourceStatus? status,
    DateTime? lastTestAt,
  }) {
    return WaterSource(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      region: region ?? this.region,
      farmId: farmId ?? this.farmId,
      status: status ?? this.status,
      lastTestAt: lastTestAt ?? this.lastTestAt,
    );
  }
}
