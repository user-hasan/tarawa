import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_motion.dart';
import '../app_opacity.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Selection and form-control theme configuration for TARAWA (TAR-01.2).
///
/// Checkboxes, radios, switches, sliders, chips and segmented buttons all read
/// their selected, unselected and disabled colours from the shared palette.
/// RTL is handled by Material; no directional values are hardcoded here.
class AppForms {
  const AppForms._();

  static CheckboxThemeData get checkbox {
    return CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.transparent;
      }),
      checkColor: const WidgetStatePropertyAll<Color>(AppColors.onPrimary),
      // `textSecondary` keeps the unchecked outline above the 3:1 non-text
      // contrast floor; the decorative `border` token is only 1.32:1 on white.
      side: const BorderSide(color: AppColors.textSecondary, width: 1.5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.xxs)),
      ),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primary.withValues(alpha: AppOpacity.overlayStrong);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return AppColors.primary.withValues(alpha: AppOpacity.overlay);
        }
        return null;
      }),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static RadioThemeData get radio {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.textSecondary;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primary.withValues(alpha: AppOpacity.overlayStrong);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return AppColors.primary.withValues(alpha: AppOpacity.overlay);
        }
        return null;
      }),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static SwitchThemeData get toggle {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.surface;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.onPrimary;
        }
        // A white thumb on `surfaceAlt` was only 1.14:1. The secondary text
        // tone stays above the 3:1 non-text contrast floor in the off state.
        return AppColors.textSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.surfaceAlt;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.transparent;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.transparent;
        }
        return AppColors.textSecondary;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primary.withValues(alpha: AppOpacity.overlayStrong);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return AppColors.primary.withValues(alpha: AppOpacity.overlay);
        }
        return null;
      }),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static SliderThemeData get slider {
    return SliderThemeData(
      trackHeight: AppSizes.sliderTrackHeight,
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.primaryLight,
      disabledActiveTrackColor: AppColors.disabled,
      disabledInactiveTrackColor: AppColors.surfaceAlt,
      thumbColor: AppColors.primary,
      disabledThumbColor: AppColors.disabled,
      overlayColor: AppColors.primaryLight,
      valueIndicatorColor: AppColors.primaryDark,
      // White on the deep green bubble keeps the value readable (the previous
      // dark-on-dark pairing measured 1.12:1).
      valueIndicatorTextStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.onPrimary,
      ),
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: AppSizes.sliderThumbRadius,
      ),
      overlayShape: const RoundSliderOverlayShape(
        overlayRadius: AppSizes.sliderOverlayRadius,
      ),
    );
  }

  static SegmentedButtonThemeData get segmented {
    return SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surfaceAlt;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return AppColors.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.disabled;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.onPrimary;
          }
          return AppColors.textPrimary;
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primary.withValues(
              alpha: AppOpacity.overlayStrong,
            );
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)) {
            return AppColors.primary.withValues(alpha: AppOpacity.overlay);
          }
          return null;
        }),
        side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return const BorderSide(color: AppColors.disabled);
          }
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: AppColors.primary);
          }
          // Non-text control outline: `border` is only 1.32:1 on white.
          return const BorderSide(color: AppColors.controlBorder);
        }),
        textStyle: const WidgetStatePropertyAll<TextStyle>(
          AppTextStyles.labelLarge,
        ),
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(0, AppSizes.touchTarget),
        ),
        animationDuration: AppMotion.fast,
      ),
    );
  }

  static ChipThemeData get chip {
    return ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryLight,
      disabledColor: AppColors.surfaceAlt,
      side: const BorderSide(color: AppColors.controlBorder),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
      ),
      labelStyle: AppTextStyles.labelMedium,
      secondaryLabelStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.primaryDark,
      ),
      checkmarkColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      elevation: 0,
      pressElevation: 0,
    );
  }
}
