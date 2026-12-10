import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/app_status.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/feedback_theme.dart';
import '../data_display/metric_value.dart';

/// Semicircular gauge for one measured value.
///
/// The widget does not define quality bands. [max] is required and [status] is
/// supplied by the caller (usually from `WaterQuality`), so the gauge only shows
/// the reading it was given. The arc colour comes from the same
/// `AppFeedback` mapping used by every other status surface.
///
/// A non-finite [value] cannot produce a valid ratio. The gauge then shows an
/// empty track and a neutral `—` placeholder instead of `NaN`/`Infinity`; the
/// semantics value becomes «غير متاح». Finite negative values keep their signed
/// text and simply clamp the arc to zero.
///
/// [max] is a programmer contract, not runtime data: it must be finite and
/// greater than zero. The constructor asserts this in debug builds. In release
/// builds the assert is stripped, so [build] re-checks `max` and still renders
/// the unavailable placeholder instead of misleading geometry.
class QualityGauge extends StatelessWidget {
  const QualityGauge({
    super.key,
    required this.value,
    required this.max,
    this.unit,
    this.label,
    this.status,
    this.size = AppSizes.gaugeSize,
    this.strokeWidth = AppSizes.gaugeStroke,
    this.decimals,
    this.semanticsLabel,
    // `max.isFinite` cannot be used here: property access is not allowed in a
    // const expression. `max > 0 && max != double.infinity` is the const-safe
    // equivalent (NaN fails `> 0`; -Infinity fails `> 0`; +Infinity is excluded
    // explicitly). The build method repeats the full finite check for release
    // builds where asserts are stripped.
  }) : assert(
         max > 0 && max != double.infinity,
         'max must be finite and greater than zero',
       ),
       assert(size > 0, 'size must be positive'),
       assert(strokeWidth > 0, 'strokeWidth must be positive');

  final num value;
  final num max;
  final String? unit;

  /// Small caption under the value (for example the parameter name).
  final String? label;

  final AppStatus? status;
  final double size;
  final double strokeWidth;
  final int? decimals;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    // A reading is only plottable when both it and the axis maximum are finite
    // and the maximum is positive. Otherwise the gauge shows an empty track and
    // a neutral placeholder instead of painting NaN/Infinity geometry.
    final bool hasValidValue = value.isFinite && max.isFinite && max > 0;
    final double progress = hasValidValue
        ? (value / max).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final String valueText = hasValidValue
        ? formatAppMetric(context, value, decimals: decimals)
        : '—';
    final Color color = AppFeedback.statusForeground(status);
    final String semanticValue = hasValidValue
        ? (unit == null ? valueText : '$valueText $unit')
        : 'غير متاح';

    return Semantics(
      label: semanticsLabel ?? label ?? 'مؤشر الجودة',
      value: semanticValue,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: size,
              height: size * AppSizes.gaugeAspect,
              child: CustomPaint(
                painter: QualityGaugePainter(
                  progress: progress,
                  color: color,
                  trackColor: AppColors.primaryLight,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: size,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(valueText, maxLines: 1, style: AppTextStyles.metricMd),
                    if (unit != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.xxs,
                          bottom: AppSpacing.xxs,
                        ),
                        child: Text(
                          unit!,
                          maxLines: 1,
                          style: AppTextStyles.unit,
                        ),
                      ),
                  ],
                ),
              ),
            ),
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
    );
  }
}

/// Paints a semicircular track and value arc.
class QualityGaugePainter extends CustomPainter {
  const QualityGaugePainter({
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
    // Reject non-finite progress and geometry before creating any Rect. The
    // radius guard also covers the `size.width <= strokeWidth` case.
    if (!progress.isFinite ||
        !strokeWidth.isFinite ||
        strokeWidth <= 0 ||
        !size.width.isFinite ||
        !size.height.isFinite) {
      return;
    }

    final double radius = math.max(0, (size.width - strokeWidth) / 2);
    if (radius <= 0 || size.height <= 0) {
      return;
    }

    final double safeProgress = progress.clamp(0.0, 1.0).toDouble();
    final Offset center = Offset(size.width / 2, size.height - strokeWidth / 2);
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    canvas.drawArc(rect, math.pi, math.pi, false, paint);

    if (safeProgress > 0) {
      paint.color = color;
      canvas.drawArc(rect, math.pi, math.pi * safeProgress, false, paint);
    }
  }

  @override
  bool shouldRepaint(QualityGaugePainter oldDelegate) {
    return progress != oldDelegate.progress ||
        color != oldDelegate.color ||
        trackColor != oldDelegate.trackColor ||
        strokeWidth != oldDelegate.strokeWidth;
  }
}
