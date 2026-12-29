import '../models/farmer.dart';

/// Deterministically maps each [Farmer] to an approved agricultural activity
/// photo under `assets/images/farmers/` so farmer profiles display rich visual
/// thumbnails instead of relying solely on icons.
abstract final class FarmerMedia {
  static const List<String> _farmerAssets = <String>[
    'assets/images/farmers/farmer_in_green_field.jpg',
    'assets/images/farmers/farmer_harvesting_field.jpg',
    'assets/images/farmers/farmer_irrigating_crops_hose.jpg',
    'assets/images/farmers/farmer_holding_sorghum_sheaf.jpg',
    'assets/images/farmers/farmer_bundling_barley_harvest.jpg',
    'assets/images/farmers/farmer_carrying_green_harvest.jpg',
    'assets/images/farmers/farmer_irrigating_sorghum_field.jpg',
    'assets/images/farmers/farmer_sorting_potatoes.jpg',
    'assets/images/farmers/farmer_harvesting_leafy_vegetables.jpg',
    'assets/images/farmers/farmer_harvesting_lettuce.jpg',
    'assets/images/farmers/farmer_harvesting_green_onions.jpg',
    'assets/images/farmers/farmer_inspecting_cucumber_greenhouse.jpg',
    'assets/images/farmers/farmers_working_field_ibb.jpg',
    'assets/images/farmers/farmers_harvesting_carrots.jpg',
    'assets/images/farmers/farmers_inspecting_tomato_greenhouse.jpg',
  ];

  /// Returns a deterministic asset path for [farmer].
  static String assetForFarmer(Farmer farmer) {
    final int seed = farmer.id.isNotEmpty
        ? farmer.id.codeUnits.fold<int>(0, (int a, int b) => a + b)
        : farmer.name.codeUnits.fold<int>(0, (int a, int b) => a + b);
    return _farmerAssets[seed % _farmerAssets.length];
  }
}
