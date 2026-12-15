import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../water_tests/models/water_test.dart';

/// Recorded-status counts feeding the water-quality summary and chart.
typedef WaterStatusCounts = ({int good, int warning, int danger, int unknown});

/// Arabic label for a [WaterTestStatus].
String waterTestStatusLabel(WaterTestStatus status) {
  return switch (status) {
    WaterTestStatus.good => 'جيدة',
    WaterTestStatus.warning => 'تحتاج متابعة',
    WaterTestStatus.danger => 'خطرة',
    WaterTestStatus.unknown => 'غير معروفة',
  };
}

/// Band color for a [WaterTestStatus] (existing status tokens only).
Color waterTestStatusColor(WaterTestStatus status) {
  return switch (status) {
    WaterTestStatus.good => AppColors.success,
    WaterTestStatus.warning => AppColors.warning,
    WaterTestStatus.danger => AppColors.danger,
    WaterTestStatus.unknown => AppColors.textSecondary,
  };
}

/// Water-quality summary: recorded status counts with proportional bars.
///
/// Counts come from stored [WaterTest] statuses (the data layer's demo
/// categorization); this widget invents no thresholds of its own and carries
/// the required demo disclaimer.
class WaterQualitySummary extends StatelessWidget {
  const WaterQualitySummary({super.key, required this.counts});

  final WaterStatusCounts counts;

  int get _total =>
      counts.good + counts.warning + counts.danger + counts.unknown;

  @override
  Widget build(BuildContext context) {
    final List<(WaterTestStatus, int)> rows = <(WaterTestStatus, int)>[
      (WaterTestStatus.good, counts.good),
      (WaterTestStatus.warning, counts.warning),
      (WaterTestStatus.danger, counts.danger),
      (WaterTestStatus.unknown, counts.unknown),
    ];
    final int total = _total;

    return Semantics(
      container: true,
      label:
          'ملخص جودة المياه: '
          '${rows.map((r) => '${waterTestStatusLabel(r.$1)} ${formatAppMetric(context, r.$2)}').join('، ')}',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.water_drop_outlined,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'ملخص جودة المياه',
                    style: AppTextStyles.titleMedium,
                  ),
                ),
                Text(
                  formatAppMetric(context, total),
                  style: AppTextStyles.metricMd,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'حسب حالة الفحوصات المسجلة — نطاقات تجريبية للعرض، غير معتمدة علميًا.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final (WaterTestStatus status, int count) in rows) ...<Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: AppSpacing.sm,
                    height: AppSpacing.sm,
                    decoration: BoxDecoration(
                      color: waterTestStatusColor(status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      waterTestStatusLabel(status),
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  Text(
                    formatAppMetric(context, count),
                    style: AppTextStyles.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : count / total,
                  minHeight: AppSpacing.xs,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    waterTestStatusColor(status),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
