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

  /// Mint accent used by the extended visual system (TAR-01.1).
  static const Color mint = Color(0xFFDDF4E8);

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

  /// Semantic outline for interactive controls (TAR-01.3).
  ///
  /// The decorative [border] token is only `1.24–1.32:1` on the app surfaces,
  /// which is below the WCAG 1.4.11 floor of `3:1` for non-text UI. Control
  /// outlines (text fields, chips, segmented buttons) use this alias instead.
  ///
  /// No new colour value is introduced: it aliases [textSecondary], which
  /// measures `4.83:1` on [surface] and `4.56:1` on [background].
  static const Color controlBorder = textSecondary;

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

  // ---------------------------------------------------------------------------
  // Extended visual system (TAR-01.1).
  //
  // Every token below is additive: none of the TAR-01 values above were changed
  // or renamed. New tokens are opt-in and are not applied globally by the theme.
  // ---------------------------------------------------------------------------

  /// Cool canvas background introduced for TAR-02 screens only.
  ///
  /// The TAR-01 [background] stays the global scaffold color until the user
  /// approves a visual review of this token.
  static const Color canvas = Color(0xFFF5F8F4);

  /// Water accent used by charts, icons and water-quality indicators.
  ///
  /// Contrast ratio on white is `3.79:1`, which is valid for large text and UI
  /// graphics but **not** for body text. Use [waterDark] for text.
  static const Color water = Color(0xFF2F8F9D);

  /// Accessible water tone for text and small labels.
  ///
  /// Contrast ratio: `5.81:1` on white and `5.17:1` on [waterLight].
  static const Color waterDark = Color(0xFF1F6F7A);

  /// Soft water background for chips, gauges and washes.
  static const Color waterLight = Color(0xFFE4F5F4);

  /// Fully transparent white used as the end stop of glass sheens.
  static const Color transparentWhite = Color(0x00FFFFFF);

  // Frosted-glass building blocks. Alpha is embedded so widgets stay simple;
  // mirroring opacity values live in `AppOpacity`.
  static const Color glassTint = Color(0x8CFFFFFF);
  static const Color glassTintStrong = Color(0xB8FFFFFF);
  static const Color glassBorder = Color(0x99FFFFFF);
  static const Color glassHighlight = Color(0x66FFFFFF);

  // Shadow tones used by `AppShadows`.
  static const Color shadowSoft = Color(0x0F000000);
  static const Color shadowMedium = Color(0x1A000000);
  static const Color shadowAmbient = Color(0x14124029);
  static const Color shadowHighlight = Color(0xB3FFFFFF);

  /// Soft green glow used sparingly behind hero surfaces.
  static const Color glow = Color(0x3D1B5E3A);

  // Chart palette. Kept separate from status colors so charts can evolve
  // without changing semantic status meanings.
  static const Color chartPrimary = primary;
  static const Color chartSecondary = water;
  static const Color chartAccent = primaryDark;
  static const Color chartGrid = border;
  static const Color chartTrack = primaryLight;
}
