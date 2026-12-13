import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_status.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/components/feedback_theme.dart';
import '../models/crop.dart';

/// Maps a [CropStatus] to its plain-language Arabic label.
String cropStatusLabel(CropStatus status) {
  switch (status) {
    case CropStatus.growing:
      return 'قيد النمو';
    case CropStatus.harvested:
      return 'تم الحصاد';
    case CropStatus.atRisk:
      return 'معرّض للخطر';
  }
}

/// Maps a [CropStatus] to the shared semantic [AppStatus] palette.
AppStatus cropSemanticStatus(CropStatus status) {
  switch (status) {
    case CropStatus.growing:
      return AppStatus.success;
    case CropStatus.harvested:
      return AppStatus.info;
    case CropStatus.atRisk:
      return AppStatus.danger;
  }
}

/// Maps a [CropStatus] to an unmistakable icon so status is never conveyed by
/// colour alone.
IconData cropStatusIcon(CropStatus status) {
  switch (status) {
    case CropStatus.growing:
      return Icons.eco_outlined;
    case CropStatus.harvested:
      return Icons.inventory_2_outlined;
    case CropStatus.atRisk:
      return Icons.warning_amber_rounded;
  }
}

/// Formats a planting date using the active locale, falling back to numeric
/// `yyyy/MM/dd` when locale date symbols are not initialized in isolated tests.
String formatCropDate(BuildContext context, DateTime date) {
  final String locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat.yMMMd(locale).format(date);
  } catch (_) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}/$month/$day';
  }
}

/// Shared status pill badge for crops (TAR-12 / TAR-14).
///
/// Uses `AppFeedback` status background/foreground tokens so every status meets
/// WCAG contrast guidelines without hardcoding colours inside the feature.
class CropStatusBadge extends StatelessWidget {
  const CropStatusBadge({super.key, required this.status});

  final CropStatus status;

  @override
  Widget build(BuildContext context) {
    final AppStatus semanticStatus = cropSemanticStatus(status);
    final Color background = AppFeedback.statusBackground(semanticStatus);
    final Color foreground = AppFeedback.statusForeground(semanticStatus);
    final String label = cropStatusLabel(status);

    return Semantics(
      label: 'حالة المحصول: $label',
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
                cropStatusIcon(status),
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
