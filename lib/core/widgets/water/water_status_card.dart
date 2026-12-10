import 'package:flutter/material.dart';

import '../../constants/app_status.dart';
import '../../constants/app_water_quality.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/feedback_theme.dart';
import '../cards/app_card.dart';
import '../data_display/empty_state.dart';
import '../data_display/metric_value.dart';
import 'water_demo_badge.dart';

/// Card that reports one water-quality reading.
///
/// The reading is framed by [WaterQuality], which only wraps the existing
/// [AppStatus] enum. The card shows a value and a unit **only when supplied**,
/// shows a reason when one exists, and marks demo data explicitly so it is
/// never mistaken for a laboratory result.
class WaterStatusCard extends StatelessWidget {
  const WaterStatusCard({
    super.key,
    required this.quality,
    this.title = 'جودة المياه',
    this.value,
    this.decimals,
    this.unit,
    this.reason,
    this.isDemo = false,
    this.icon,
    this.trailing,
    this.onTap,
    this.emptyMessage,
    this.semanticsLabel,
  });

  final WaterQuality quality;
  final String title;

  /// Nullable on purpose: the caller may only know the status right now.
  final num? value;
  final int? decimals;
  final String? unit;

  /// Human explanation of why the status is a warning or a danger.
  final String? reason;

  /// Marks the reading as demonstration data.
  final bool isDemo;

  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? emptyMessage;
  final String? semanticsLabel;

  static IconData _defaultIcon(AppStatus? status) {
    switch (status) {
      case AppStatus.success:
        return Icons.check_circle_outline_rounded;
      case AppStatus.warning:
        return Icons.warning_amber_rounded;
      case AppStatus.danger:
        return Icons.error_outline_rounded;
      case AppStatus.info:
        return Icons.info_outline_rounded;
      case null:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppStatus? status = quality.status;
    final Color foreground = AppFeedback.statusForeground(status);
    final Color background = AppFeedback.statusBackground(status);

    final String? valueText = value == null
        ? null
        : formatAppMetric(context, value!, decimals: decimals);

    final bool hasBody = valueText != null || reason != null;

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: AppSizes.avatarMd,
                  height: AppSizes.avatarMd,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    icon ?? _defaultIcon(status),
                    size: AppSizes.iconXl,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: background,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              quality.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMedium.copyWith(
                                color: foreground,
                              ),
                            ),
                          ),
                          if (isDemo) const WaterDemoBadge(),
                        ],
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            if (hasBody) const SizedBox(height: AppSpacing.md),
            if (valueText != null)
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        valueText,
                        maxLines: 1,
                        style: AppTextStyles.metricLg,
                      ),
                      if (unit case final String unitText)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.xxs,
                            bottom: AppSpacing.xxs,
                          ),
                          child: Text(
                            unitText,
                            maxLines: 1,
                            style: AppTextStyles.unit,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (reason != null) ...<Widget>[
              if (valueText != null) const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: AppSizes.iconSm,
                    color: foreground,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      reason!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (!hasBody) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppEmptyState(
                compact: true,
                message: emptyMessage ?? 'لا توجد قراءة',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
