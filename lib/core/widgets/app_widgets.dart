/// TARAWA reusable component library (TAR-01.3).
///
/// Import this barrel from screens instead of reaching into individual files:
///
/// ```dart
/// import 'core/widgets/app_widgets.dart';
/// ```
///
/// Every component reads its colours, spacing, radii, shadows and motion from
/// the shared tokens in `lib/core/theme/`. No component declares a raw colour,
/// a bespoke shadow or an external dependency.
library;

export '../constants/app_status.dart';
export '../constants/app_trend.dart';
export '../constants/app_water_quality.dart';
export 'cards/app_card.dart';
export 'cards/card_chrome.dart';
export 'cards/glass_card.dart';
export 'cards/hero_card.dart';
export 'cards/interactive_card.dart';
export 'cards/soft_card.dart';
export 'data_display/empty_state.dart';
export 'data_display/metric_card.dart';
export 'data_display/metric_value.dart';
export 'data_display/mini_bar_chart.dart';
export 'data_display/progress_ring.dart';
export 'data_display/sparkline.dart';
export 'data_display/stat_card.dart';
export 'data_display/trend_indicator.dart';
export 'forms/app_button.dart';
export 'forms/app_search_field.dart';
export 'forms/app_text_field.dart';
export 'overlays/app_overlays.dart';
export 'water/alert_banner.dart';
export 'water/quality_gauge.dart';
export 'water/water_demo_badge.dart';
export 'water/water_status_card.dart';
