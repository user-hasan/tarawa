import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_status.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/components/feedback_theme.dart';
import '../models/water_source.dart';

/// Explicit label shown whenever a source has no recorded test (TAR-15).
const String waterSourceNoTestLabel = 'لم يتم الفحص بعد';

/// Label shown when a source has no linked farm.
const String waterSourceNoFarmLabel = 'غير مرتبط بمزرعة';

/// Maps a [WaterSourceStatus] to its plain-language Arabic label.
String waterSourceStatusLabel(WaterSourceStatus status) {
  switch (status) {
    case WaterSourceStatus.active:
      return 'نشط';
    case WaterSourceStatus.inactive:
      return 'غير نشط';
    case WaterSourceStatus.maintenance:
      return 'تحت الصيانة';
  }
}

/// Maps a [WaterSourceStatus] to the shared semantic [AppStatus] palette.
AppStatus waterSourceSemanticStatus(WaterSourceStatus status) {
  switch (status) {
    case WaterSourceStatus.active:
      return AppStatus.success;
    case WaterSourceStatus.inactive:
      return AppStatus.info;
    case WaterSourceStatus.maintenance:
      return AppStatus.warning;
  }
}

/// Maps a [WaterSourceStatus] to an unmistakable icon so status is never
/// conveyed by colour alone.
IconData waterSourceStatusIcon(WaterSourceStatus status) {
  switch (status) {
    case WaterSourceStatus.active:
      return Icons.check_circle_outline;
    case WaterSourceStatus.inactive:
      return Icons.pause_circle_outline;
    case WaterSourceStatus.maintenance:
      return Icons.build_outlined;
  }
}

/// Formats a test date using the active locale, falling back to numeric
/// `yyyy/MM/dd` when locale date symbols are not initialized in isolated
/// tests.
String formatWaterSourceTestDate(BuildContext context, DateTime date) {
  final String locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat.yMMMd(locale).format(date);
  } catch (_) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}/$month/$day';
  }
}

/// Shared status pill badge for water sources (TAR-15).
///
/// Uses `AppFeedback` tokens so every status meets contrast guidelines without
/// hardcoding colours inside the feature.
class WaterSourceStatusBadge extends StatelessWidget {
  const WaterSourceStatusBadge({super.key, required this.status});

  final WaterSourceStatus status;

  @override
  Widget build(BuildContext context) {
    final AppStatus semanticStatus = waterSourceSemanticStatus(status);
    final Color background = AppFeedback.statusBackground(semanticStatus);
    final Color foreground = AppFeedback.statusForeground(semanticStatus);
    final String label = waterSourceStatusLabel(status);

    return Semantics(
      label: 'حالة المصدر: $label',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                waterSourceStatusIcon(status),
                size: AppSizes.iconXs,
                color: foreground,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
