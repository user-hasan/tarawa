import '../models/farm.dart';

/// Maps each [Farm] to an approved Yemeni terraces/fields photo under
/// `assets/images/farms/` using region/name hints with a deterministic fallback.
abstract final class FarmMedia {
  static const List<String> _farmAssets = <String>[
    'assets/images/farms/farm_terraces_and_fields_ibb.jpg',
    'assets/images/farms/farm_coffee_terraces_yemen.jpg',
    'assets/images/farms/farm_coffee_terraces_mountain_houses.jpg',
    'assets/images/farms/farm_irrigated_fields_village.jpg',
    'assets/images/farms/farm_rural_fields_houses.jpg',
  ];

  /// Returns the bundled image asset path for [farm].
  static String assetForFarm(Farm farm) {
    final String combined = '${farm.name} ${farm.region}'.trim().toLowerCase();
    if (combined.contains('بن') || combined.contains('قهوة')) {
      return 'assets/images/farms/farm_coffee_terraces_yemen.jpg';
    }
    if (combined.contains('إب') || combined.contains('بعدان')) {
      return 'assets/images/farms/farm_terraces_and_fields_ibb.jpg';
    }
    if (combined.contains('حراز') || combined.contains('جبل')) {
      return 'assets/images/farms/farm_coffee_terraces_mountain_houses.jpg';
    }
    if (combined.contains('وادي') || combined.contains('ري')) {
      return 'assets/images/farms/farm_irrigated_fields_village.jpg';
    }
    final int seed = farm.id.isNotEmpty
        ? farm.id.codeUnits.fold<int>(0, (int a, int b) => a + b)
        : combined.codeUnits.fold<int>(0, (int a, int b) => a + b);
    return _farmAssets[seed % _farmAssets.length];
  }
}
