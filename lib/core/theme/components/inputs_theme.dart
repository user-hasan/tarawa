import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Input and form-field theme configuration for TARAWA (TAR-01.2).
///
/// The decoration theme keeps the TAR-01 field radius and adds explicit helper,
/// floating-label, icon and focus states. [searchDecoration] is a preset for
/// search fields so they do not re-declare the same decoration everywhere.
class AppInputs {
  const AppInputs._();

  /// TAR-01 field radius. Frozen by `component_themes_test.dart`; do not
  /// replace with the newer semantic `AppRadius.field` (12) without approval.
  static const BorderRadius _fieldRadius = BorderRadius.all(
    Radius.circular(AppRadius.sm),
  );

  static InputDecorationThemeData get decoration {
    return InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      constraints: const BoxConstraints(minHeight: AppSizes.controlLg),
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.textSecondary,
      ),
      labelStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.textSecondary,
      ),
      floatingLabelStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.primary,
      ),
      helperStyle: AppTextStyles.caption,
      helperMaxLines: 2,
      errorStyle: AppTextStyles.caption.copyWith(color: AppColors.danger),
      errorMaxLines: 2,
      prefixIconColor: AppColors.textSecondary,
      suffixIconColor: AppColors.textSecondary,
      iconColor: AppColors.textSecondary,
      border: const OutlineInputBorder(
        borderRadius: _fieldRadius,
        borderSide: BorderSide(color: AppColors.controlBorder),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: _fieldRadius,
        borderSide: BorderSide(color: AppColors.controlBorder),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: _fieldRadius,
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: _fieldRadius,
        borderSide: BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: _fieldRadius,
        borderSide: BorderSide(color: AppColors.danger, width: 1.5),
      ),
      disabledBorder: const OutlineInputBorder(
        borderRadius: _fieldRadius,
        borderSide: BorderSide(color: AppColors.disabled),
      ),
    );
  }

  /// Pill-shaped search field preset.
  static InputDecoration searchDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: AppColors.surfaceAlt,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      prefixIcon: const Icon(Icons.search, size: AppSizes.iconMd),
      prefixIconColor: AppColors.textSecondary,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  /// Dropdown / select menu theme.
  static DropdownMenuThemeData get dropdown {
    return DropdownMenuThemeData(
      textStyle: AppTextStyles.bodyMedium,
      inputDecorationTheme: decoration,
      menuStyle: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color?>(AppColors.surface),
        elevation: WidgetStatePropertyAll<double>(2),
        padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(vertical: AppSpacing.xs),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
          ),
        ),
      ),
    );
  }
}
