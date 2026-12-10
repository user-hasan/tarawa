import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_opacity.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Navigation theme configuration for TARAWA (TAR-01.2).
///
/// Bottom navigation, navigation rail, drawer and tabs keep every TAR-01 value
/// and add explicit container, indicator and overlay states. The widget-level
/// shell (which chooses between them) is still part of TAR-02.
class AppNavigation {
  const AppNavigation._();

  static const ShapeBorder _pill = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
  );

  static NavigationBarThemeData get bar {
    return NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      indicatorColor: AppColors.primaryLight,
      indicatorShape: _pill,
      elevation: 0,
      height: AppSizes.navBarHeight,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(
            color: AppColors.primary,
            size: AppSizes.iconXl,
          );
        }
        return const IconThemeData(
          color: AppColors.textSecondary,
          size: AppSizes.iconXl,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        if (states.contains(WidgetState.selected)) {
          return AppTextStyles.labelMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          );
        }
        return AppTextStyles.labelMedium.copyWith(
          color: AppColors.textSecondary,
        );
      }),
    );
  }

  static NavigationRailThemeData get rail {
    return NavigationRailThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryLight,
      indicatorShape: _pill,
      elevation: 0,
      useIndicator: true,
      minWidth: AppSizes.railWidth,
      labelType: NavigationRailLabelType.all,
      selectedIconTheme: const IconThemeData(
        color: AppColors.primary,
        size: AppSizes.iconXl,
      ),
      unselectedIconTheme: const IconThemeData(
        color: AppColors.textSecondary,
        size: AppSizes.iconXl,
      ),
      selectedLabelTextStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.textSecondary,
      ),
    );
  }

  static DrawerThemeData get drawer {
    return const DrawerThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      width: AppSizes.sidebarWidth,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(AppRadius.sheet),
        ),
      ),
    );
  }

  static TabBarThemeData get tabs {
    return TabBarThemeData(
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: AppColors.border,
      dividerHeight: 1,
      labelStyle: AppTextStyles.labelLarge,
      unselectedLabelStyle: AppTextStyles.labelLarge.copyWith(
        fontWeight: FontWeight.w500,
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
      splashBorderRadius: BorderRadius.circular(AppRadius.sm),
      // `elastic` overshoots the indicator and cannot be disabled through
      // MediaQuery in a static theme. `linear` is the simplest supported
      // behaviour, so the bounce is removed globally (TAR-01.3).
      indicatorAnimation: TabIndicatorAnimation.linear,
    );
  }
}
