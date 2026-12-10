import 'package:flutter/material.dart';

import '../../constants/app_status.dart';
import '../app_colors.dart';
import '../app_motion.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Feedback theme configuration for TARAWA (TAR-01.2).
///
/// Snackbars, banners, progress indicators and tooltips share the same palette
/// and radius scale. Status indicators themselves are components, but they must
/// use [statusBackground] and [statusForeground] from this class so the mapping
/// never drifts. The [AppStatus] values live in `core/constants` so this layer
/// does not own a domain enum.
class AppFeedback {
  const AppFeedback._();

  static SnackBarThemeData get snackBar {
    return SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.surface,
      ),
      actionTextColor: AppColors.secondary,
      disabledActionTextColor: AppColors.disabled,
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
      insetPadding: const EdgeInsets.all(AppSpacing.md),
    );
  }

  static MaterialBannerThemeData get banner {
    return MaterialBannerThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      dividerColor: AppColors.border,
      contentTextStyle: AppTextStyles.bodyMedium,
      elevation: 0,
      padding: const EdgeInsets.all(AppSpacing.md),
      leadingPadding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
    );
  }

  static ProgressIndicatorThemeData get progress {
    return const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.primaryLight,
      circularTrackColor: AppColors.primaryLight,
      linearMinHeight: AppSizes.progressHeight,
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
    );
  }

  static TooltipThemeData get tooltip {
    return TooltipThemeData(
      waitDuration: AppMotion.tooltipWait,
      showDuration: AppMotion.tooltipShow,
      preferBelow: false,
      verticalOffset: 8,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      textStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.surface),
    );
  }

  /// Background for a semantic status indicator.
  ///
  /// A `null` status represents an unknown reading and maps to the neutral
  /// alternative surface.
  static Color statusBackground(AppStatus? status) {
    switch (status) {
      case AppStatus.success:
        return AppColors.successLight;
      case AppStatus.warning:
        return AppColors.warningLight;
      case AppStatus.danger:
        return AppColors.dangerLight;
      case AppStatus.info:
        return AppColors.infoLight;
      case null:
        return AppColors.surfaceAlt;
    }
  }

  /// Foreground for a semantic status indicator.
  ///
  /// Warning uses [AppColors.textPrimary] because the orange token does not
  /// reach 4.5:1 on its soft background; the icon still carries the meaning.
  /// A `null` status maps to [AppColors.textSecondary].
  static Color statusForeground(AppStatus? status) {
    switch (status) {
      case AppStatus.success:
        return AppColors.success;
      case AppStatus.warning:
        return AppColors.textPrimary;
      case AppStatus.danger:
        return AppColors.danger;
      case AppStatus.info:
        return AppColors.info;
      case null:
        return AppColors.textSecondary;
    }
  }
}
