import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_text_styles.dart';
import 'metric_value.dart';

/// Determinate circular progress indicator with a value in the centre.
///
/// [value] is a fraction in `0–1`; it is clamped, so a caller passing `1.2`
/// shows a full ring instead of painting outside the circle. The percentage
/// text is formatted with the active locale's numbering system.
///
/// A non-finite [value] (`NaN` or an infinity) cannot describe progress. It is
/// treated as *unavailable*: the ring shows its empty track and the centre shows
/// a neutral `—` placeholder instead of `NaN%`; the semantics value becomes
/// «غير متاح».
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = AppSizes.progressRingSize,
    this.strokeWidth = AppSizes.progressStroke,
    this.color,
    this.trackColor,
    this.center,
    this.semanticsLabel,
    this.label,
  }) : assert(size > 0, 'size must be positive'),
       assert(strokeWidth > 0, 'strokeWidth must be positive');

  /// Progress fraction in `0–1`. Values outside the range are clamped.
  final double value;

  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;

  /// Replaces the default percentage text.
  final Widget? center;

  final String? semanticsLabel;

  /// Small caption rendered under the percentage.
  final String? label;

  @override
  Widget build(BuildContext context) {
    // A non-finite value is not a measurement: show an explicit placeholder
    // rather than formatting `NaN`/`Infinity` as if it were a percentage.
    final bool hasFiniteValue = value.isFinite;
    final double progress = hasFiniteValue
        ? value.clamp(0.0, 1.0).toDouble()
        : 0.0;
    final String percentText = hasFiniteValue
        ? formatAppMetric(
            context,
            progress * 100,
            format: AppMetricFormat.percent,
          )
        : '—';

    final Widget visual = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: ProgressRingPainter(
          progress: progress,
          color: color ?? AppColors.primary,
          trackColor: trackColor ?? AppColors.primaryLight,
          strokeWidth: strokeWidth,
        ),
        child: Center(
          child:
              center ??
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(percentText, maxLines: 1, style: AppTextStyles.metricMd),
                  if (label != null)
                    Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                ],
              ),
        ),
      ),
    );

    return Semantics(
      label: semanticsLabel ?? 'نسبة الإنجاز',
      value: hasFiniteValue ? percentText : 'غير متاح',
      child: ExcludeSemantics(child: visual),
    );
  }
}

/// Paints the ring. Public so tests and advanced callers can reuse it.
class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    // Never let non-finite values or a ring smaller than its own stroke reach
    // `Rect`/`Canvas`: either case would produce invalid geometry.
    if (!progress.isFinite ||
        !strokeWidth.isFinite ||
        strokeWidth <= 0 ||
        !size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= strokeWidth ||
        size.height <= strokeWidth) {
      return;
    }

    final double safeProgress = progress.clamp(0.0, 1.0).toDouble();
    final Rect rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi, false, paint);

    if (safeProgress > 0) {
      paint.color = color;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * safeProgress,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ProgressRingPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        color != oldDelegate.color ||
        trackColor != oldDelegate.trackColor ||
        strokeWidth != oldDelegate.strokeWidth;
  }
}
