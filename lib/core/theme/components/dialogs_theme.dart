import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_opacity.dart';
import '../app_sizes.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'buttons_theme.dart';

/// Dialog and bottom-sheet theme configuration for TARAWA (TAR-01.2).
///
/// Both surfaces stay solid: dialogs and sheets must never rely on a blur for
/// legibility. Confirmation dialogs use [AppDialogs.dangerTextAction], which is
/// an alias of [AppButtons.dangerText] so the destructive action is defined
/// exactly once.
class AppDialogs {
  const AppDialogs._();

  static DialogThemeData get dialog {
    return DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      shadowColor: AppColors.shadowMedium,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      actionsPadding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xl,
        end: AppSpacing.xl,
        bottom: AppSpacing.md,
      ),
      barrierColor: AppColors.textPrimary.withValues(alpha: AppOpacity.scrim),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
      titleTextStyle: AppTextStyles.titleLarge,
      contentTextStyle: AppTextStyles.bodyMedium,
      constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidth),
    );
  }

  /// Destructive confirmation action.
  ///
  /// Single source of truth lives in [AppButtons.dangerText]; this alias keeps
  /// the dialog API intention-revealing without duplicating the style.
  static ButtonStyle get dangerTextAction => AppButtons.dangerText;

  static BottomSheetThemeData get bottomSheet {
    return BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      shadowColor: AppColors.shadowMedium,
      elevation: 2,
      modalElevation: 2,
      modalBarrierColor: AppColors.textPrimary.withValues(
        alpha: AppOpacity.scrim,
      ),
      showDragHandle: true,
      dragHandleColor: AppColors.border,
      dragHandleSize: const Size(
        AppSizes.dragHandleWidth,
        AppSizes.dragHandleHeight,
      ),
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    );
  }
}
