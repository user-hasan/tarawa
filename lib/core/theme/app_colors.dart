import 'package:flutter/material.dart';

/// Central TARAWA color palette.
///
/// Every color used by the application must come from this file. Widgets and
/// themes must never hardcode raw [Color] values outside of this palette.
///
/// Source of truth: `docs/frontend/UI_DEVELOPMENT_PLAN.md` §2.1.
class AppColors {
  const AppColors._();

  // Brand greens.
  static const Color primary = Color(0xFF1B5E3A);
  static const Color primaryDark = Color(0xFF124029);
  static const Color primaryLight = Color(0xFFE6F0EA);

  static const Color secondary = Color(0xFF4CAF50);
  static const Color secondaryLight = Color(0xFFE8F5E9);

  // Surfaces.
  static const Color background = Color(0xFFFAF8F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF3F0E8);

  // Text and borders.
  static const Color textPrimary = Color(0xFF263238);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE4E0D6);
  static const Color disabled = Color(0xFFBDBDBD);

  // Status colors.
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color danger = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);

  // Soft status backgrounds, used for chips, badges and containers.
  static const Color successLight = Color(0xFFE6F4EA);
  static const Color warningLight = Color(0xFFFFF1E0);
  static const Color dangerLight = Color(0xFFFDECEA);
  static const Color infoLight = Color(0xFFE8F1FB);

  // Foreground colors for filled surfaces.
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // Fully transparent, used to disable Material 3 surface tinting.
  static const Color transparent = Color(0x00000000);
}
