import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'components/buttons_theme.dart';
import 'components/cards_theme.dart';
import 'components/dialogs_theme.dart';
import 'components/feedback_theme.dart';
import 'components/forms_theme.dart';
import 'components/inputs_theme.dart';
import 'components/navigation_theme.dart';

/// Central TARAWA [ThemeData].
///
/// Material 3, light theme only. Every component theme is derived from
/// [AppColors], [AppSpacing], [AppRadius] and [AppTextStyles] so that screens
/// inherit a consistent look without hardcoding colors, spacing or typography.
///
/// TAR-01.2 splits the component configuration into `theme/components/` while
/// keeping this file as the single assembly point. The TAR-01 values are
/// preserved; the new component themes are additive.
class AppTheme {
  const AppTheme._();

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryLight,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryLight,
    onSecondaryContainer: AppColors.primaryDark,
    tertiary: AppColors.info,
    onTertiary: AppColors.onPrimary,
    tertiaryContainer: AppColors.infoLight,
    onTertiaryContainer: AppColors.info,
    error: AppColors.danger,
    onError: AppColors.onPrimary,
    errorContainer: AppColors.dangerLight,
    onErrorContainer: AppColors.danger,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    surfaceDim: AppColors.surfaceAlt,
    surfaceBright: AppColors.surface,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surfaceAlt,
    surfaceContainerHigh: AppColors.surfaceAlt,
    surfaceContainerHighest: AppColors.surfaceAlt,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.border,
    outlineVariant: AppColors.border,
    shadow: AppColors.textPrimary,
    scrim: AppColors.textPrimary,
    inverseSurface: AppColors.textPrimary,
    onInverseSurface: AppColors.surface,
    inversePrimary: AppColors.primaryLight,
    surfaceTint: AppColors.primary,
  );

  /// Fade + short slide for every platform, honouring reduced motion.
  static final PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      for (final TargetPlatform platform in TargetPlatform.values)
        platform: const AppPageTransitionsBuilder(),
    },
  );

  /// The single light theme used by the TARAWA prototype.
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _lightColorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      cardColor: AppColors.surface,
      dividerColor: AppColors.border,
      disabledColor: AppColors.disabled,
      textTheme: AppTextStyles.textTheme,
      primaryTextTheme: AppTextStyles.textTheme,
      pageTransitionsTheme: _pageTransitions,
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: AppColors.transparent,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleLarge,
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 22),
      ),
      filledButtonTheme: AppButtons.filledTheme,
      elevatedButtonTheme: AppButtons.elevatedTheme,
      outlinedButtonTheme: AppButtons.outlinedTheme,
      textButtonTheme: AppButtons.textTheme,
      iconButtonTheme: AppButtons.iconTheme,
      segmentedButtonTheme: AppForms.segmented,
      inputDecorationTheme: AppInputs.decoration,
      dropdownMenuTheme: AppInputs.dropdown,
      checkboxTheme: AppForms.checkbox,
      radioTheme: AppForms.radio,
      switchTheme: AppForms.toggle,
      sliderTheme: AppForms.slider,
      chipTheme: AppForms.chip,
      cardTheme: AppCardTheme.standard,
      dialogTheme: AppDialogs.dialog,
      bottomSheetTheme: AppDialogs.bottomSheet,
      snackBarTheme: AppFeedback.snackBar,
      bannerTheme: AppFeedback.banner,
      progressIndicatorTheme: AppFeedback.progress,
      tooltipTheme: AppFeedback.tooltip,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: AppNavigation.bar,
      navigationRailTheme: AppNavigation.rail,
      drawerTheme: AppNavigation.drawer,
      tabBarTheme: AppNavigation.tabs,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 2,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        extendedTextStyle: AppTextStyles.labelLarge.copyWith(
          color: AppColors.onPrimary,
        ),
      ),
    );
  }
}
