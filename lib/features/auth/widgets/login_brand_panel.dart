import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../shell/app_logo.dart';

/// Brand side of the login screen (TAR-04).
///
/// Shows the official TARAWA logo exactly as supplied, inside a soft circular
/// glow, over the shared mint wash gradient. On wide layouts this is a full
/// side panel; on phones it compacts to a header block above the form.
class LoginBrandPanel extends StatelessWidget {
  const LoginBrandPanel({super.key, this.compact = false});

  /// Compact header mode for phone layouts.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.mintWash),
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryLight,
                  ),
                  child: SizedBox.square(
                    dimension: AppSpacing.huge * 2 + AppSpacing.xxl,
                  ),
                ),
                TarawaLogo(height: compact ? 72 : 104),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'طراوة',
              style: compact
                  ? AppTextStyles.headlineMedium
                  : AppTextStyles.displayMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'نظام مراقبة جودة مياه الري',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xxs,
                ),
                child: Text(
                  'نسخة تجريبية للعرض',
                  style: AppTextStyles.labelMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
