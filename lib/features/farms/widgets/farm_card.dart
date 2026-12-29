import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/farm_filters.dart';
import '../models/farm.dart';
import 'farm_thumbnail.dart';

/// Modern farm card pairing a framed terraces thumbnail with a serene
/// canvas-tinted metadata strip and status pill (TAR-09 / UI #43).
class FarmCard extends StatelessWidget {
  const FarmCard({
    super.key,
    required this.farm,
    required this.ownerName,
    required this.cropsSummary,
    this.onTap,
  });

  final Farm farm;
  final String ownerName;
  final String cropsSummary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: AppOpacity.overlay),
        ),
        boxShadow: AppShadows.sm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FarmThumbnail(farm: farm, size: 68),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            farm.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.person_outline,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'المالك: $ownerName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _FarmStatusBadge(status: farm.status),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.border.withValues(
                        alpha: AppOpacity.soft,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        final bool compact = constraints.maxWidth < 280;
                        if (compact) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _FarmStatItem(
                                icon: Icons.location_on_outlined,
                                label: 'المنطقة',
                                value: farm.region,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              _FarmStatItem(
                                icon: Icons.square_foot_outlined,
                                label: 'المساحة',
                                value:
                                    '${_formatArea(farm.areaHectares)} هكتار',
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              _FarmStatItem(
                                icon: Icons.waves_outlined,
                                label: 'مصادر المياه',
                                value: '${farm.waterSourceIds.length} مصدر',
                                highlight: true,
                              ),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            IntrinsicHeight(
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _FarmStatItem(
                                      icon: Icons.location_on_outlined,
                                      label: 'المنطقة',
                                      value: farm.region,
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: AppSpacing.sm,
                                    thickness: 1,
                                    color: AppColors.border.withValues(
                                      alpha: AppOpacity.soft,
                                    ),
                                  ),
                                  Expanded(
                                    child: _FarmStatItem(
                                      icon: Icons.square_foot_outlined,
                                      label: 'المساحة',
                                      value:
                                          '${_formatArea(farm.areaHectares)} هكتار',
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: AppSpacing.sm,
                                    thickness: 1,
                                    color: AppColors.border.withValues(
                                      alpha: AppOpacity.soft,
                                    ),
                                  ),
                                  Expanded(
                                    child: _FarmStatItem(
                                      icon: Icons.waves_outlined,
                                      label: 'المياه',
                                      value:
                                          '${farm.waterSourceIds.length} مصدر',
                                      highlight: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Divider(
                              height: 1,
                              color: AppColors.border.withValues(
                                alpha: AppOpacity.soft,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.eco_outlined,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'المحاصيل: $cropsSummary',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (onTap != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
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
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    'عرض التفاصيل',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _formatArea(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(1);
  }
}

class _FarmStatItem extends StatelessWidget {
  const _FarmStatItem({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(
          icon,
          size: 16,
          color: highlight ? AppColors.primaryDark : AppColors.primary,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMedium.copyWith(
                  color: highlight
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FarmStatusBadge extends StatelessWidget {
  const _FarmStatusBadge({required this.status});

  final FarmStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (status) {
      FarmStatus.active => (AppColors.success, Icons.check_circle_rounded),
      FarmStatus.inactive => (
        AppColors.textSecondary,
        Icons.pause_circle_outline_rounded,
      ),
      FarmStatus.needsAttention => (
        AppColors.warning,
        Icons.warning_amber_rounded,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                farmStatusLabel(status),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
