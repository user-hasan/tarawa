/// Removes samples that cannot be plotted.
///
/// Chart widgets accept raw `num` input from data sources, and a source can
/// produce `double.nan` or an infinity when a sensor fails or a division by zero
/// slips through. Such values cannot be mapped to a finite pixel coordinate, so
/// every chart drops them before doing any geometry. The policy is deliberately
/// explicit:
///
/// * a non-finite sample is ignored, never replaced with zero or an estimate;
/// * the remaining samples keep their original order (and, in bar charts, their
///   original slot so the gap stays visible);
/// * if too few finite samples remain, the widget shows its empty state instead
///   of drawing a misleading chart.
///
/// This helper is internal to the data-display layer and is not re-exported by
/// `app_widgets.dart`.
List<num> finiteChartValues(Iterable<num> values) {
  return values.where((num value) => value.isFinite).toList(growable: false);
}
