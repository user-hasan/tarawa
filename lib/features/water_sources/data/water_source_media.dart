import '../models/water_source.dart';

/// Maps known water-source types/names to approved studio/field assets under
/// `assets/images/water/`, returning `null` when no matching asset exists so
/// widgets show an explicit icon fallback instead of guessing.
abstract final class WaterSourceMedia {
  static const Map<String, String> _keywordToAsset = <String, String>{
    'خزان': 'assets/images/water/water_collection_reservoir.jpg',
    'تجميع': 'assets/images/water/water_collection_reservoir.jpg',
    'بركة': 'assets/images/water/water_terrace_reservoir.jpg',
    'حوض': 'assets/images/water/water_terrace_reservoir.jpg',
    'عين': 'assets/images/water/water_terrace_reservoir.jpg',
    'مضخة': 'assets/images/water/water_irrigation_pump_ibb.jpg',
    'بئر': 'assets/images/water/water_irrigation_pump_ibb.jpg',
    'قناة': 'assets/images/water/water_turbid_irrigation_channel.jpg',
    'ساقية': 'assets/images/water/water_turbid_irrigation_channel.jpg',
    'مجرى': 'assets/images/water/water_turbid_irrigation_channel.jpg',
  };

  /// Exposes the read-only asset lookup table for tests.
  static Map<String, String> get supportedAssets => _keywordToAsset;

  /// Returns the bundled image asset matching [source.type] or [source.name],
  /// or `null` when no approved photo matches.
  static String? assetForSource(WaterSource source) {
    final String normalizedType = _normalize(source.type);
    final String? direct = _keywordToAsset[normalizedType];
    if (direct != null) {
      return direct;
    }

    final String normalizedName = _normalize(source.name);
    for (final MapEntry<String, String> entry in _keywordToAsset.entries) {
      if (normalizedType.contains(entry.key) ||
          normalizedName.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  static String _normalize(String value) => value.trim().toLowerCase();
}
