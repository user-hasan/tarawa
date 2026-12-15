import 'package:flutter/material.dart';

import '../../constants/app_status.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/feedback_theme.dart';
import '../cards/app_card.dart';
import 'empty_state.dart';
import 'metric_value.dart';
import 'trend_indicator.dart';

/// KPI tile with a label, a large value and an optional trend.
///
/// The caller supplies a fully-formed [AppMetric]; the card never invents a
/// value, a threshold or a trend direction. When [metric] is null the card
/// renders an [AppEmptyState] instead of a fake number.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    this.metric,
    this.icon,
    this.caption,
    this.status,
    this.emptyMessage,
    this.semanticsLabel,
    this.onTap,
  });

  final String label;
  final AppMetric? metric;
  final IconData? icon;
  final String? caption;
  final AppStatus? status;
  final String? emptyMessage;
  final String? semanticsLabel;

  /// Optional tap handler (e.g. KPI cards navigating to their section).
  /// When set, the underlying [AppCard] becomes interactive.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color iconBackground = status == null
        ? AppColors.primaryLight
        : AppFeedback.statusBackground(status);
    final Color iconForeground = status == null
        ? AppColors.primary
        : AppFeedback.statusForeground(status);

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
                if (icon != null)
                  Container(
                    width: AppSizes.avatarSm,
                    height: AppSizes.avatarSm,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      icon,
                      size: AppSizes.iconMd,
                      color: iconForeground,
                    ),
                  ),
                if (icon != null) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (metric == null)
              AppEmptyState(
                compact: true,
                message: emptyMessage ?? 'لا توجد بيانات',
              )
            else ...<Widget>[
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
                        metric!.text(context),
                        maxLines: 1,
                        style: AppTextStyles.metricLg,
                      ),
                      if (metric!.unit != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.xxs,
                            bottom: AppSpacing.xxs,
                          ),
                          child: Text(
                            metric!.unit!,
                            maxLines: 1,
                            style: AppTextStyles.unit,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (metric!.deltaLabel != null &&
                  metric!.trend != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                AppTrendIndicator(
                  tone: metric!.trend!,
                  label: metric!.deltaLabel!,
                ),
              ],
            ],
            if (caption != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(
                caption!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
