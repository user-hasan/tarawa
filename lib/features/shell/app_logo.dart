import 'package:flutter/material.dart';

/// The official TARAWA logo, rendered from the bundled branding asset.
///
/// The artwork is used exactly as supplied (1024×1024, transparent
/// background): it is never redrawn, recoloured or replaced with text.
class TarawaLogo extends StatelessWidget {
  const TarawaLogo({super.key, this.height = 48});

  /// Rendered height in logical pixels; width follows the square asset.
  final double height;

  /// Bundled asset path, declared via `assets/images/branding/` in pubspec.
  static const String assetPath = 'assets/images/branding/tarawa_logo.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'شعار طراوة',
    );
  }
}
