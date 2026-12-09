import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Reusable gradient tokens for TARAWA (TAR-01.1).
///
/// Gradients are additive and opt-in. TAR-01 surfaces stay flat; only the
/// extended components (hero, glass, washes) use these tokens. Every gradient
/// is directional so it mirrors correctly in RTL layouts.
class AppGradients {
  const AppGradients._();

  /// Deep brand gradient used by hero headers and the future dashboard
  /// welcome card. Angle: top-start to bottom-end (135° in LTR).
  static const LinearGradient hero = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[
      AppColors.primaryDark,
      AppColors.primary,
      AppColors.success,
    ],
    stops: <double>[0.0, 0.6, 1.0],
  );

  /// Soft mint wash behind grouped content.
  static const LinearGradient mintWash = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[AppColors.mint, AppColors.canvas],
  );

  /// Soft water wash for gauge and water-quality surfaces.
  static const LinearGradient waterWash = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[AppColors.waterLight, AppColors.canvas],
  );

  /// Barely visible surface sheen for large flat cards.
  static const LinearGradient cardSheen = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[AppColors.surface, AppColors.surfaceAlt],
  );

  /// Specular layer for frosted-glass cards: white highlight fading out.
  ///
  /// Meant to be painted *above* the blurred background, never as the only
  /// background of a surface.
  static const LinearGradient glassSheen = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[AppColors.glassHighlight, AppColors.transparentWhite],
    stops: <double>[0.0, 0.65],
  );

  /// Warning/danger wash for banners. Always paired with a solid status
  /// background so the text contrast is never at the mercy of a blur.
  static const LinearGradient dangerWash = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[AppColors.dangerLight, AppColors.surface],
  );
}
