import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../constants/app_trend.dart';

/// How a metric value should be formatted before it is displayed.
enum AppMetricFormat {
  /// Plain decimal number, e.g. `1,234.5`.
  decimal,

  /// Percentage. [AppMetric.value] is expressed in `0–100`, not `0–1`.
  percent,

  /// Compact number, e.g. `1.2K`.
  compact,
}

/// Formats a metric with the numbering system of the active locale.
///
/// Arabic locales render Arabic-Indic digits (`١٢٣`) while English renders
/// Latin digits, without any change to the widget tree. The numeric styles in
/// `AppTextStyles.metric*` use tabular figures, so digit width stays stable.
String formatAppMetric(
  BuildContext context,
  num value, {
  AppMetricFormat format = AppMetricFormat.decimal,
  int? decimals,
}) {
  final String locale = Localizations.localeOf(context).toLanguageTag();

  switch (format) {
    case AppMetricFormat.decimal:
      if (decimals != null) {
        return NumberFormat.decimalPatternDigits(
          locale: locale,
          decimalDigits: decimals,
        ).format(value);
      }
      return NumberFormat.decimalPattern(locale).format(value);
    case AppMetricFormat.percent:
      return NumberFormat.percentPattern(locale).format(value / 100);
    case AppMetricFormat.compact:
      return NumberFormat.compact(locale: locale).format(value);
  }
}

/// Immutable data for a KPI.
///
/// Data is kept separate from presentation: widgets receive an [AppMetric] and
/// only decide how to lay it out. No widget infers a trend from the value; the
/// caller states the [trend] tone explicitly because a falling value can be
/// good news (for example lower turbidity).
@immutable
class AppMetric {
  const AppMetric({
    required this.value,
    this.format = AppMetricFormat.decimal,
    this.decimals,
    this.unit,
    this.trend,
    this.deltaLabel,
  });

  final num value;
  final AppMetricFormat format;
  final int? decimals;
  final String? unit;
  final AppTrendTone? trend;
  final String? deltaLabel;

  /// Locale-aware value text, without the unit.
  String text(BuildContext context) =>
      formatAppMetric(context, value, format: format, decimals: decimals);
}
