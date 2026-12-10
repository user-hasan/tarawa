import 'package:flutter/material.dart';

import '../../constants/app_trend.dart';
import '../../theme/app_opacity.dart';
import '../../theme/app_sizes.dart';
import 'chart_values.dart';
import 'empty_state.dart';
import 'metric_value.dart';
import 'trend_indicator.dart';

/// Compact line chart for a short numeric series.
///
/// The widget only renders the data it is given: it never invents points,
/// thresholds or a baseline. A series shorter than two points is treated as
/// empty because a single point cannot describe a trend.
///
/// Non-finite samples (`NaN`/`Infinity`) are ignored: the line breaks at the
/// gap instead of being bridged, an isolated finite sample is drawn as a dot,
/// and a series with fewer than two finite samples shows the empty state. The
/// axis labels use the finite range only.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    this.height = AppSizes.sparklineHeight,
    this.tone = AppTrendTone.neutral,
    this.color,
    this.emptyMessage,
    this.semanticsLabel,
  }) : assert(height > 0, 'height must be positive');

  final List<num> values;
  final double height;
  final AppTrendTone tone;
  final Color? color;
  final String? emptyMessage;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final List<num> finiteValues = finiteChartValues(values);

    if (finiteValues.length < 2) {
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

    final num min = finiteValues.reduce((num a, num b) => a < b ? a : b);
    final num max = finiteValues.reduce((num a, num b) => a > b ? a : b);
    final String minText = formatAppMetric(context, min);
    final String maxText = formatAppMetric(context, max);

    return Semantics(
      label: semanticsLabel ?? 'مخطط خطي',
      value: '$minText – $maxText',
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: SparklinePainter(
              values: values,
              color: color ?? appTrendColor(tone),
              fillColor: (color ?? appTrendColor(tone)).withValues(
                alpha: AppOpacity.overlay,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints a normalised sparkline with a soft area fill.
class SparklinePainter extends CustomPainter {
  const SparklinePainter({
    required this.values,
    required this.color,
    required this.fillColor,
  });

  final List<num> values;
  final Color color;
  final Color fillColor;

  static const double _strokeWidth = AppSizes.chartStroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 ||
        !size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }

    // Defence in depth: the widget already filters the series, but the painter
    // is public and must never map a non-finite value to a pixel coordinate.
    final List<num> finiteValues = finiteChartValues(values);
    if (finiteValues.length < 2) {
      return;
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

    final double range = (max - min).toDouble();
    final double usableHeight = size.height - _strokeWidth;
    if (usableHeight <= 0) {
      return;
    }

    // A zero or overflowed range is drawn as a flat midline. Finite values that
    // are far enough apart to overflow subtraction still produce finite pixels.
    final bool hasUsableRange = range.isFinite && range > 0;
    final int lastIndex = values.length - 1;

    double xFor(int index) => size.width * index / lastIndex;

    double yFor(num value) {
      final double normalised = hasUsableRange
          ? ((value - min).toDouble() / range).clamp(0.0, 1.0)
          : 0.5;
      return _strokeWidth / 2 + (1 - normalised) * usableHeight;
    }

    // Split the series into runs of consecutive finite samples. A gap breaks
    // the line so two distant measurements are never joined as a fake trend.
    final List<List<Offset>> runs = <List<Offset>>[];
    List<Offset>? currentRun;
    for (int i = 0; i < values.length; i++) {
      final num value = values[i];
      if (!value.isFinite) {
        if (currentRun != null && currentRun.isNotEmpty) {
          runs.add(currentRun);
          currentRun = null;
        }
        continue;
      }
      currentRun ??= <Offset>[];
      currentRun.add(Offset(xFor(i), yFor(value)));
    }
    if (currentRun != null && currentRun.isNotEmpty) {
      runs.add(currentRun);
    }

    final Paint fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = fillColor;
    final Paint linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    for (final List<Offset> points in runs) {
      if (points.length == 1) {
        canvas.drawCircle(
          points.first,
          _strokeWidth / 2,
          Paint()..color = color,
        );
        continue;
      }

      final Path line = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        line.lineTo(points[i].dx, points[i].dy);
      }

      final Path area = Path.from(line)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();

      canvas.drawPath(area, fillPaint);
      canvas.drawPath(line, linePaint);
    }
  }

  @override
  bool shouldRepaint(SparklinePainter oldDelegate) {
    if (color != oldDelegate.color ||
        fillColor != oldDelegate.fillColor ||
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
