import '../models/crop.dart';

/// Maps known crop types/names to the approved studio crop assets under
/// `assets/images/crops/`, returning `null` when no matching asset exists so
/// widgets display an explicit fallback icon instead of guessing a photo.
abstract final class CropMedia {
  static const Map<String, String> _typeToAsset = <String, String>{
    'بن': 'assets/images/crops/crop_coffee_yemeni.jpg',
    'ذرة': 'assets/images/crops/crop_sorghum.jpg',
    'ذرة رفيعة': 'assets/images/crops/crop_sorghum.jpg',
    'شعير': 'assets/images/crops/crop_barley.jpg',
    'قمح': 'assets/images/crops/crop_wheat.jpg',
    'طماطم': 'assets/images/crops/crop_tomatoes.jpg',
    'زيتون': 'assets/images/crops/crop_olives.jpg',
    'خضروات': 'assets/images/crops/crop_leafy_greens.jpg',
    'خضروات ورقية': 'assets/images/crops/crop_leafy_greens.jpg',
    'بطاطس': 'assets/images/crops/crop_potatoes_dhamar.jpg',
    'نخيل': 'assets/images/crops/crop_dates_hadramout.jpg',
    'تمر': 'assets/images/crops/crop_dates_hadramout.jpg',
    'خيار': 'assets/images/crops/crop_cucumber.jpg',
    'جزر': 'assets/images/crops/crop_carrot.jpg',
    'قرنبيط': 'assets/images/crops/crop_cauliflower.jpg',
  };

  /// Exposes the read-only asset lookup table for verification and tests.
  static Map<String, String> get supportedAssets => _typeToAsset;

  /// Returns the bundled asset path matching [crop.type] (or specific known
  /// crop name keywords), or `null` when no approved photo matches.
  static String? assetForCrop(Crop crop) {
    final String normalizedType = _normalize(crop.type);
    final String? direct = _typeToAsset[normalizedType];
    if (direct != null) {
      return direct;
    }

    final String normalizedName = _normalize(crop.name);
    for (final MapEntry<String, String> entry in _typeToAsset.entries) {
      if (normalizedType.contains(entry.key) ||
          normalizedName.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  static String _normalize(String value) => value.trim().toLowerCase();
}
