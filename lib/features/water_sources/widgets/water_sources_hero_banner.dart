import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// Photographic hero banner for the Water Sources screen (UI #43).
class WaterSourcesHeroBanner extends StatelessWidget {
  const WaterSourcesHeroBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.countLabel,
    this.actionLabel,
    this.onAction,
  });

  static const String _heroAsset =
      'assets/images/water/water_terrace_reservoir.jpg';

  final String title;
  final String subtitle;
  final String? countLabel;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.md,
        gradient: AppGradients.hero,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Image.asset(
                _heroAsset,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: <Color>[
                      AppColors.primaryDark.withValues(alpha: 0.90),
                      AppColors.primary.withValues(alpha: 0.74),
                      AppColors.primaryDark.withValues(alpha: 0.60),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double textScale = MediaQuery.textScalerOf(context)
                      .scale(1);
                  final bool stackActions =
                      constraints.maxWidth < 460 || textScale > 1.35;

                  final Widget textBlock = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              title,
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (countLabel != null) ...<Widget>[
                            const SizedBox(width: AppSpacing.sm),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surface.withValues(
                                  alpha: 0.22,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.surface.withValues(
                                    alpha: AppOpacity.overlayStrong,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: 3,
                                ),
                                child: Text(
                                  countLabel!,
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.onPrimary.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  );

                  final Widget? ctaButton =
                      (actionLabel != null && onAction != null)
                      ? Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: InkWell(
                            onTap: onAction,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.add_rounded,
                                      size: 20,
                                      color: AppColors.primaryDark,
                                    ),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Flexible(
                                      child: Text(
                                        actionLabel!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.labelLarge
                                            .copyWith(
                                              color: AppColors.primaryDark,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : null;

                  if (stackActions || ctaButton == null) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        textBlock,
                        if (ctaButton != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          ctaButton,
                        ],
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(child: textBlock),
                      const SizedBox(width: AppSpacing.md),
                      ctaButton,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
