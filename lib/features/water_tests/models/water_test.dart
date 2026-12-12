/// Overall result of a water test.
enum WaterTestStatus { good, warning, danger, unknown }

/// Demo-only evaluation ranges for [WaterTest] readings.
///
/// These bands exist solely to make the prototype's seeded statuses look
/// coherent in the UI. They are **illustrative demo ranges, not scientific
/// or health standards**, and must always be presented with that disclaimer:
/// «نطاقات تجريبية للعرض — غير معتمدة علميًا».
abstract final class WaterTestDemoRanges {
  /// pH considered good for the demo: 6.5–8.5.
  static const double goodPhMin = 6.5;
  static const double goodPhMax = 8.5;

  /// Salinity (dS/m) considered good for the demo: below 1.0.
  static const double goodSalinityBelow = 1.0;

  /// Turbidity (NTU) considered good for the demo: below 5.
  static const double goodTurbidityBelow = 5;

  /// Temperature (°C) considered good for the demo: 10–30.
  static const double goodTemperatureMin = 10;
  static const double goodTemperatureMax = 30;
}

/// One field measurement taken from a water source.
class WaterTest {
  const WaterTest({
    required this.id,
    required this.sourceId,
    required this.date,
    required this.ph,
    required this.salinity,
    required this.turbidity,
    required this.temperature,
    required this.inspector,
    required this.status,
  });

  final String id;

  /// Id of the tested water source (`ws-001` style).
  final String sourceId;

  final DateTime date;
  final double ph;
  final double salinity;
  final double turbidity;
  final double temperature;
  final String inspector;
  final WaterTestStatus status;

  WaterTest copyWith({
    String? sourceId,
    DateTime? date,
    double? ph,
    double? salinity,
    double? turbidity,
    double? temperature,
    String? inspector,
    WaterTestStatus? status,
  }) {
    return WaterTest(
      id: id,
      sourceId: sourceId ?? this.sourceId,
      date: date ?? this.date,
      ph: ph ?? this.ph,
      salinity: salinity ?? this.salinity,
      turbidity: turbidity ?? this.turbidity,
      temperature: temperature ?? this.temperature,
      inspector: inspector ?? this.inspector,
      status: status ?? this.status,
    );
  }
}
