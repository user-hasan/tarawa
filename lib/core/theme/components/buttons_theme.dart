import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_motion.dart';
import '../app_opacity.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Button theme configuration for TARAWA (TAR-01.2).
///
/// Every colour, radius, size and duration comes from the shared tokens in
/// `lib/core/theme/`. The global theme binds [filled], [elevated], [outlined],
/// [text] and [icon]. [secondary], [danger] and [dangerText] are opt-in styles
/// for buttons that need a different semantic role.
///
/// Loading is a widget concern (a spinner replaces the label) and is therefore
/// not expressible as a [ButtonStyle]; it will be handled by the shared button
/// component in TAR-01.3.
class AppButtons {
  const AppButtons._();

  static const OutlinedBorder _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.button)),
  );

  /// Geometry shared by every text-and-icon button.
  static const ButtonStyle _base = ButtonStyle(
    minimumSize: WidgetStatePropertyAll<Size>(
      Size(AppSizes.touchTarget, AppSizes.touchTarget),
    ),
    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
    ),
    textStyle: WidgetStatePropertyAll<TextStyle>(AppTextStyles.labelLarge),
    shape: WidgetStatePropertyAll<OutlinedBorder>(_shape),
    elevation: WidgetStatePropertyAll<double>(0),
    animationDuration: AppMotion.fast,
  );

  /// Primary filled action (high emphasis).
  static ButtonStyle get primary {
    return _base.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.primary;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textPrimary;
        }
        return AppColors.onPrimary;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.onPrimary.withValues(
            alpha: AppOpacity.overlayStrong,
          );
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return AppColors.onPrimary.withValues(alpha: AppOpacity.overlay);
        }
        return null;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.onPrimary, width: 2);
        }
        return BorderSide.none;
      }),
    );
  }

  /// Medium-emphasis elevated action.
  ///
  /// Deliberately distinct from [primary]: a solid surface with primary text
  /// and one step of Material elevation. It keeps the button hierarchy
  /// (filled > elevated > outlined > text) without heavy shadows.
  static ButtonStyle get elevated {
    return _base.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.surfaceAlt;
        }
        return AppColors.surface;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.primary;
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
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.primary, width: 2);
        }
        return BorderSide.none;
      }),
      elevation: WidgetStateProperty.resolveWith<double?>((states) {
        if (states.contains(WidgetState.disabled) ||
            states.contains(WidgetState.pressed)) {
          return 0;
        }
        return 1;
      }),
      shadowColor: const WidgetStatePropertyAll<Color?>(AppColors.shadowMedium),
      surfaceTintColor: const WidgetStatePropertyAll<Color?>(
        AppColors.transparent,
      ),
    );
  }

  /// Secondary action: soft mint surface with deep green text.
  static ButtonStyle get secondary {
    return _base.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.surfaceAlt;
        }
        return AppColors.primaryLight;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.primaryDark;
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
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.primary, width: 2);
        }
        return BorderSide.none;
      }),
    );
  }

  /// Destructive action. Reserved for irreversible operations.
  static ButtonStyle get danger {
    return _base.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.danger;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textPrimary;
        }
        return AppColors.onPrimary;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.onPrimary.withValues(
            alpha: AppOpacity.overlayStrong,
          );
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return AppColors.onPrimary.withValues(alpha: AppOpacity.overlay);
        }
        return null;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.onPrimary, width: 2);
        }
        return BorderSide.none;
      }),
    );
  }

  static const ButtonStyle _textBase = ButtonStyle(
    minimumSize: WidgetStatePropertyAll<Size>(
      Size(AppSizes.touchTarget, AppSizes.touchTarget),
    ),
    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
    ),
    textStyle: WidgetStatePropertyAll<TextStyle>(AppTextStyles.labelLarge),
    shape: WidgetStatePropertyAll<OutlinedBorder>(_shape),
    elevation: WidgetStatePropertyAll<double>(0),
    animationDuration: AppMotion.fast,
  );

  /// Low-emphasis text action.
  static ButtonStyle get text {
    return _textBase.copyWith(
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.primary;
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
    );
  }

  /// Destructive text action used inside confirmation dialogs.
  ///
  /// This is the single definition of the danger text action; dialogs alias it
  /// instead of duplicating the style.
  static ButtonStyle get dangerText {
    return _textBase.copyWith(
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.danger;
      }),
    );
  }

  /// Outlined action.
  static ButtonStyle get outlined {
    return _base.copyWith(
      backgroundColor: const WidgetStatePropertyAll<Color?>(
        AppColors.transparent,
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabled;
        }
        return AppColors.primary;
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
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return const BorderSide(color: AppColors.disabled);
        }
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.primary, width: 2);
        }
        return const BorderSide(color: AppColors.primary);
      }),
    );
  }

  /// Icon-only action with a guaranteed 48x48 touch target.
  static ButtonStyle get icon {
    return IconButton.styleFrom(
      foregroundColor: AppColors.textPrimary,
      disabledForegroundColor: AppColors.disabled,
      backgroundColor: AppColors.transparent,
      disabledBackgroundColor: AppColors.transparent,
      hoverColor: AppColors.primaryLight,
      focusColor: AppColors.primaryLight,
      highlightColor: AppColors.mint,
      iconSize: AppSizes.iconXl,
      minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
      shape: const CircleBorder(),
    );
  }

  // Theme bindings consumed by `AppTheme.light`.

  static FilledButtonThemeData get filledTheme =>
      FilledButtonThemeData(style: primary);

  static ElevatedButtonThemeData get elevatedTheme =>
      ElevatedButtonThemeData(style: elevated);

  static OutlinedButtonThemeData get outlinedTheme =>
      OutlinedButtonThemeData(style: outlined);

  static TextButtonThemeData get textTheme => TextButtonThemeData(style: text);

  static IconButtonThemeData get iconTheme => IconButtonThemeData(style: icon);
}
