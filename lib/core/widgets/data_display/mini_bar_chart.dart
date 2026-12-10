import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/app_trend.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import 'chart_values.dart';
import 'empty_state.dart';
import 'metric_value.dart';
import 'trend_indicator.dart';

/// Small bar chart for a short numeric series.
///
/// Bars are normalised against [maxValue] when provided, otherwise against the
/// largest value in the series. The widget never invents a maximum and never
/// treats an all-zero series as an error: every bar falls back to the minimum
/// height so the axis stays visible.
///
/// Non-finite samples (`NaN`/`Infinity`) are skipped and leave an empty slot;
/// they are never drawn as zero. A non-finite or non-positive [maxValue] is
/// ignored in favour of the finite series maximum, and a series with no finite
/// sample shows the empty state. The axis labels use the finite range only.
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    super.key,
    required this.values,
    this.height = AppSizes.barChartHeight,
    this.maxValue,
    this.tone = AppTrendTone.neutral,
    this.color,
    this.emptyMessage,
    this.semanticsLabel,
  }) : assert(height > 0, 'height must be positive');

  final List<num> values;
  final double height;

  /// Explicit axis maximum. Required when comparing several charts.
  final num? maxValue;

  final AppTrendTone tone;
  final Color? color;
  final String? emptyMessage;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final List<num> finiteValues = finiteChartValues(values);

    if (finiteValues.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: AppEmptyState(
            compact: true,
            message: emptyMessage ?? 'لا توجد بيانات',
          ),
        ),
      );
    }

    num min = finiteValues.first;
    num max = finiteValues.first;
    for (final num value in finiteValues) {
      if (value < min) {
        min = value;
      }
      if (value > max) {
        max = value;
      }
    }

    final String minText = formatAppMetric(context, min);
    final String maxText = formatAppMetric(context, max);

    return Semantics(
      label: semanticsLabel ?? 'مخطط أعمدة',
      value: '$minText – $maxText',
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: MiniBarChartPainter(
              values: values,
              maxValue: maxValue,
              color: color ?? appTrendColor(tone),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints equal-width rounded bars with a minimum visible height.
class MiniBarChartPainter extends CustomPainter {
  const MiniBarChartPainter({
    required this.values,
    required this.color,
    this.maxValue,
  });

  final List<num> values;
  final num? maxValue;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty ||
        !size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }

    final List<num> finiteValues = finiteChartValues(values);
    if (finiteValues.isEmpty) {
      return;
    }

    // Defence in depth: the widget already filters the series, but the painter
    // is public and must never divide by a non-finite maximum.
    num max;
    final num? requestedMax = maxValue;
    if (requestedMax != null && requestedMax.isFinite && requestedMax > 0) {
      max = requestedMax;
    } else {
      max = finiteValues.reduce((num a, num b) => a > b ? a : b);
      if (max <= 0) {
        max = 1;
      }
    }

    final double gap = math.min(
      AppSizes.barGap,
      size.width / (values.length * 2),
    );
    final double barWidth =
        (size.width - gap * (values.length - 1)) / values.length;
    if (barWidth <= 0) {
      return;
    }

    final Paint paint = Paint()..color = color;
    final double radius = math.min(AppSpacing.xxs, barWidth / 2);

    for (int i = 0; i < values.length; i++) {
      final num value = values[i];
      if (!value.isFinite) {
        // Leave an empty slot: an invalid sample is not a zero measurement.
        continue;
      }
      final double normalised = (value / max).clamp(0.0, 1.0).toDouble();
      final double barHeight = math
          .max(AppSizes.barMinHeight, normalised * size.height)
          .clamp(0.0, size.height);
      final double left = i * (barWidth + gap);
      final Rect rect = Rect.fromLTWH(
        left,
        size.height - barHeight,
        barWidth,
        barHeight,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(MiniBarChartPainter oldDelegate) {
    if (color != oldDelegate.color ||
        maxValue != oldDelegate.maxValue ||
        values.length != oldDelegate.values.length) {
      return true;
    }
    for (int i = 0; i < values.length; i++) {
      if (values[i] != oldDelegate.values[i]) {
        return true;
      }
    }
    return false;
  }
}
