import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/water_source_filters.dart';
import 'water_source_status_badge.dart';
import 'water_source_thumbnail.dart';

/// Compact and medium-width card displaying one water source record (TAR-15 / UI #43).
///
/// Pairs each water source's framed photo (or explicit icon fallback) with
/// serene canvas-tinted metadata rows and a semantic status badge inside
/// [InteractiveCard].
class WaterSourceCard extends StatelessWidget {
  const WaterSourceCard({super.key, required this.item, required this.onTap});

  final WaterSourceListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String farmLabel = item.farm?.name ?? waterSourceNoFarmLabel;
    final String lastTestLabel = item.latestTestAt == null
        ? waterSourceNoTestLabel
        : formatWaterSourceTestDate(context, item.latestTestAt!);

    return InteractiveCard(
      onTap: onTap,
      semanticsLabel:
          '${item.source.name}، النوع ${item.source.type}، '
          'المنطقة ${item.source.region}، '
          'المزرعة $farmLabel، '
          'الحالة ${waterSourceStatusLabel(item.source.status)}، '
          'آخر فحص $lastTestLabel',
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double textScale = MediaQuery.textScalerOf(context).scale(1);
          final bool stackBadge =
              constraints.maxWidth < 280 || textScale > 1.35;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  WaterSourceThumbnail(
                    source: item.source,
                    size: 66,
                    borderRadius: AppRadius.lg,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          item.source.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.primary.withValues(
                                alpha: AppOpacity.overlay,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: 2,
                            ),
                            child: Text(
                              'النوع: ${item.source.type}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!stackBadge) ...<Widget>[
                    const SizedBox(width: AppSpacing.xs),
                    WaterSourceStatusBadge(status: item.source.status),
                  ],
                ],
              ),
              if (stackBadge) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: WaterSourceStatusBadge(status: item.source.status),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: AppOpacity.soft),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _WaterSourceInfoRow(
                        icon: Icons.agriculture_outlined,
                        label: 'المزرعة',
                        value: farmLabel,
                        mutedValue: item.farm == null,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _WaterSourceInfoRow(
                        icon: Icons.place_outlined,
                        label: 'المنطقة',
                        value: item.source.region,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _WaterSourceInfoRow(
                        icon: Icons.science_outlined,
                        label: 'آخر فحص',
                        value: lastTestLabel,
                        mutedValue: item.latestTestAt == null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Flexible(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(
                          alpha: AppOpacity.glassFill,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                'عرض التفاصيل',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            const Icon(
                              Icons.chevron_right,
                              size: AppSizes.iconSm,
                              color: AppColors.primaryDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WaterSourceInfoRow extends StatelessWidget {
  const _WaterSourceInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mutedValue = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool mutedValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: AppSizes.iconSm, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '$label: ',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: mutedValue
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
