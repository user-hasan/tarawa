import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../cards/app_card.dart';
import 'metric_value.dart';
import 'trend_indicator.dart';

/// Dense metric row for lists and grouped KPIs.
///
/// Unlike [StatCard] this is a horizontal tile: label and trend on the start
/// side, value and unit on the end side. It is designed to sit inside a
/// `Column` without nested cards.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    this.metric,
    this.icon,
    this.emptyMessage,
    this.onTap,
    this.semanticsLabel,
  });

  final String label;
  final AppMetric? metric;
  final IconData? icon;
  final String? emptyMessage;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: AppSizes.iconMd, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium,
                  ),
                  if (metric?.deltaLabel != null && metric?.trend != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    AppTrendIndicator(
                      tone: metric!.trend!,
                      label: metric!.deltaLabel!,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: metric == null
                    ? Text(
                        emptyMessage ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              metric!.text(context),
                              maxLines: 1,
                              style: AppTextStyles.metricMd,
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
            ),
          ],
        ),
      ),
    );
  }
}
