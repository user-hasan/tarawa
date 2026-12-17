import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../shell/app_logo.dart';

/// Frosted circular emblem with the official [TarawaLogo], bilingual brand mark,
/// agricultural tagline, and signature line-dot-line divider.
///
/// Used cleanly across both the splash entrance and the login brand showcase so
/// the identity remains identical across screen sizes.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.compact = false,
    this.isEnglish = false,
    this.showSubtitle = false,
  });

  final bool compact;
  final bool isEnglish;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final double orbSize = compact ? 112 : 148;
    final double logoHeight = compact ? 76 : 104;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: orbSize,
          height: orbSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: AppShadows.glow,
            border: Border.all(color: AppColors.glassBorder, width: 1.5),
          ),
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: AppSizes.blurSoft,
                sigmaY: AppSizes.blurSoft,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.25, -0.25),
                    radius: 0.9,
                    colors: <Color>[
                      AppColors.glassTintStrong,
                      AppColors.glassTint,
                      AppColors.primaryLight.withValues(
                        alpha: AppOpacity.glassFill,
                      ),
                    ],
                  ),
                ),
                child: Center(child: TarawaLogo(height: logoHeight)),
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
        Text(
          'طراوة',
          style:
              (compact
                      ? AppTextStyles.headlineSmall
                      : AppTextStyles.displaySmall)
                  .copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'TARAWA',
          textDirection: TextDirection.ltr,
          style:
              (compact ? AppTextStyles.titleSmall : AppTextStyles.titleMedium)
                  .copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.2,
                  ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          isEnglish
              ? 'Together .. for safer agriculture'
              : 'معاً .. لزراعة أكثر أماناً',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        const _DotLineOrnament(),
        if (showSubtitle) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            isEnglish
                ? 'Irrigation Water Quality Monitoring System'
                : 'نظام مراقبة جودة مياه الري',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _DotLineOrnament extends StatelessWidget {
  const _DotLineOrnament();

  @override
  Widget build(BuildContext context) {
    final Color lineColor = AppColors.primary.withValues(
      alpha: AppOpacity.muted,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(width: 28, height: 1.5, color: lineColor),
        const SizedBox(width: AppSpacing.xs),
        Container(
          width: AppSizes.statusDot,
          height: AppSizes.statusDot,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Container(width: 28, height: 1.5, color: lineColor),
      ],
    );
  }
}
