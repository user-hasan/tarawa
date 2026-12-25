import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import 'water_quality_summary.dart';
import '../../water_tests/models/water_test.dart';

/// Bar chart of recorded water-test outcomes by status (TAR-05).
///
/// Pure `CustomPainter` bars — no chart package and no thresholds: bar
/// heights are simply the recorded counts, colored by the existing status
/// tokens. Labels and counts sit under the bars as real widgets.
class TestsChart extends StatelessWidget {
  const TestsChart({super.key, required this.counts});

  final WaterStatusCounts counts;

  @override
  Widget build(BuildContext context) {
    final List<(WaterTestStatus, int)> rows = <(WaterTestStatus, int)>[
      (WaterTestStatus.good, counts.good),
      (WaterTestStatus.warning, counts.warning),
      (WaterTestStatus.danger, counts.danger),
      (WaterTestStatus.unknown, counts.unknown),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  child: Icon(
                    Icons.bar_chart_outlined,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'توزيع نتائج الفحوصات',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text('عدد الفحوصات المسجلة حسب الحالة', style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: _StatusBarsPainter(
                values: rows.map((r) => r.$2).toList(growable: false),
                colors: rows
                    .map((r) => waterTestStatusColor(r.$1))
                    .toList(growable: false),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              for (final (WaterTestStatus status, int count) in rows)
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: waterTestStatusColor(status)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          child: Text(
                            formatAppMetric(context, count),
                            style: AppTextStyles.labelLarge.copyWith(
                              color: waterTestStatusColor(status),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        waterTestStatusLabel(status),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Paints one rounded bar per status value over a baseline track.
class _StatusBarsPainter extends CustomPainter {
  const _StatusBarsPainter({required this.values, required this.colors});

  final List<int> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || values.isEmpty) {
      return;
    }
    final int maxValue = values.reduce(math.max);
    final double gap = AppSpacing.lg;
    final double barWidth =
        (size.width - gap * (values.length - 1)) / values.length;
    if (barWidth <= 0) {
      return;
    }

    final double baseline = size.height;
    final Paint trackPaint = Paint()..color = AppColors.border;
    canvas.drawRect(Rect.fromLTWH(0, baseline - 2, size.width, 2), trackPaint);

    for (int i = 0; i < values.length; i++) {
      final double fraction = maxValue == 0 ? 0 : values[i] / maxValue;
      final double barHeight = fraction * (size.height - AppSpacing.sm);
      final double left = i * (barWidth + gap);
      if (barHeight <= 0) {
        continue;
      }
      final Rect rect = Rect.fromLTWH(
        left,
        baseline - barHeight,
        barWidth,
        barHeight,
      );
      final RRect rounded = RRect.fromRectAndRadius(
        rect,
        const Radius.circular(AppSpacing.xxs),
      );
      canvas.drawRRect(rounded, Paint()..color = colors[i]);
    }
  }

  @override
  bool shouldRepaint(_StatusBarsPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}
