import 'package:flutter/foundation.dart';

import 'app_status.dart';

/// Presentation model for a water-quality reading.
///
/// **No laboratory thresholds live here.** This class only pairs a human label
/// with the existing [AppStatus] severity so widgets never define a second
/// status enum. Whether a given pH or turbidity value counts as "excellent" is
/// decided by the data source, not by the design system.
///
/// `null` status means *unknown*: no colour is asserted and widgets fall back to
/// neutral tokens.
@immutable
class WaterQuality {
  const WaterQuality({required this.status, required this.label});

  final AppStatus? status;
  final String label;

  static const WaterQuality excellent = WaterQuality(
    status: AppStatus.success,
    label: 'ممتازة',
  );

  static const WaterQuality good = WaterQuality(
    status: AppStatus.success,
    label: 'جيدة',
  );

  static const WaterQuality warning = WaterQuality(
    status: AppStatus.warning,
    label: 'تحذير',
  );

  static const WaterQuality critical = WaterQuality(
    status: AppStatus.danger,
    label: 'حرجة',
  );

  static const WaterQuality unknown = WaterQuality(
    status: null,
    label: 'غير معروفة',
  );
}
