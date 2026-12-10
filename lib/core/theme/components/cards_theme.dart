import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_gradients.dart';
import '../app_opacity.dart';
import '../app_shadows.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';

/// Card theme configuration and reusable surface styles (TAR-01.2).
///
/// The surface presets in [AppCardStyles] are the single source of truth.
/// [AppCardTheme] only adapts them to Material's [CardThemeData] so the standard
/// card is never described twice with potentially drifting values.
///
/// * [AppCardStyles.glass] carries the approved blur radius
///   ([AppSizes.blurSoft]) so the glass widget never hardcodes it.
/// * [AppCardStyles.soft] is the only neumorphic preset and is meant to be used
///   sparingly, never for every card and never on text.
///
/// This file contains no widgets; it only describes decorations so the same
/// values are reused by every screen.
class AppCardTheme {
  const AppCardTheme._();

  /// Material card theme for the exact TAR-01 card.
  static CardThemeData get standard {
    final AppCardStyle style = AppCardStyles.standard;
    return CardThemeData(
      color: style.decoration.color,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: style.borderRadius,
        side: style.borderSide,
      ),
    );
  }

  // There is deliberately no `elevated` [CardThemeData].
  //
  // Material's [Card] renders elevation through `shadowColor`/`elevation`,
  // which cannot express the [AppShadows] tokens. Exposing a second card theme
  // would create a shadow path that drifts from [AppCardStyles.elevated].
  // Elevated surfaces therefore use `AppCard(elevated: true)`; the registered
  // `cardTheme` stays flat and shadow-free.
}

/// Decoration preset for a TARAWA surface.
///
/// [blurSigma] is zero for solid surfaces; a non-zero value is only valid for
/// the glass preset and must be applied with a `BackdropFilter` by the surface
/// component, never by the theme.
@immutable
class AppCardStyle {
  const AppCardStyle({
    required this.decoration,
    required this.padding,
    this.blurSigma = 0,
    this.isInteractive = false,
  }) : assert(blurSigma >= 0, 'blurSigma must not be negative');

  final BoxDecoration decoration;
  final EdgeInsetsGeometry padding;
  final double blurSigma;

  /// Whether the surface accepts hover/press feedback. The visual state itself
  /// is applied by the component (InkWell) in TAR-01.3.
  final bool isInteractive;

  BorderRadius get borderRadius {
    final BorderRadiusGeometry? geometry = decoration.borderRadius;
    return geometry is BorderRadius ? geometry : BorderRadius.zero;
  }

  /// The uniform border of the surface, or [BorderSide.none] when the preset
  /// relies on a shadow instead of an outline.
  BorderSide get borderSide {
    final BoxBorder? border = decoration.border;
    return border is Border ? border.top : BorderSide.none;
  }
}

/// The six approved card styles.
class AppCardStyles {
  const AppCardStyles._();

  static final AppCardStyle standard = AppCardStyle(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(color: AppColors.border),
    ),
    padding: const EdgeInsets.all(AppSpacing.lg),
  );

  static final AppCardStyle elevated = AppCardStyle(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      boxShadow: AppShadows.md,
    ),
    padding: const EdgeInsets.all(AppSpacing.lg),
  );

  /// Frosted glass. Maximum two per screen, never inside long lists.
  static final AppCardStyle glass = AppCardStyle(
    decoration: BoxDecoration(
      color: AppColors.glassTint,
      borderRadius: BorderRadius.circular(AppRadius.glass),
      border: Border.all(color: AppColors.glassBorder),
      boxShadow: AppShadows.glass,
    ),
    padding: const EdgeInsets.all(AppSpacing.xl),
    blurSigma: AppSizes.blurSoft,
  );

  /// Soft neumorphic surface. Opt-in only.
  static final AppCardStyle soft = AppCardStyle(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.glass),
      boxShadow: AppShadows.soft,
    ),
    padding: const EdgeInsets.all(AppSpacing.xl),
  );

  /// Card that reacts to pointer input.
  static final AppCardStyle interactive = AppCardStyle(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(
        color: AppColors.primary.withValues(alpha: AppOpacity.muted),
      ),
      boxShadow: AppShadows.md,
    ),
    padding: const EdgeInsets.all(AppSpacing.lg),
    isInteractive: true,
  );

  /// Deep brand gradient used by at most one hero card per screen.
  ///
  /// The gradient and the glow both come from shared tokens, so the hero card
  /// never hardcodes a colour or a shadow.
  static final AppCardStyle hero = AppCardStyle(
    decoration: BoxDecoration(
      gradient: AppGradients.hero,
      borderRadius: BorderRadius.circular(AppRadius.hero),
      boxShadow: AppShadows.glow,
    ),
    padding: const EdgeInsets.all(AppSpacing.xl),
  );
}
