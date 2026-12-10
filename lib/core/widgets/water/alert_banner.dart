import 'package:flutter/material.dart';

import '../../constants/app_status.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_opacity.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/feedback_theme.dart';
import 'water_demo_badge.dart';

/// Inline status banner for warnings, errors and informational notes.
///
/// This is a plain widget rather than a `MaterialBanner`, so it can live inside
/// a scroll view or a card without a `ScaffoldMessenger`. Colours come from
/// `AppFeedback`, the same mapping used by every status surface. Warning and
/// danger banners are announced as live regions.
class AlertBanner extends StatelessWidget {
  const AlertBanner({
    super.key,
    this.status,
    required this.message,
    this.title,
    this.icon,
    this.action,
    this.isDemo = false,
    this.onDismiss,
    this.dismissTooltip = 'إغلاق',
    this.semanticsLabel,
  });

  /// Nullable status means unknown: the banner uses neutral tokens.
  final AppStatus? status;

  final String message;
  final String? title;
  final IconData? icon;
  final Widget? action;
  final bool isDemo;
  final VoidCallback? onDismiss;
  final String dismissTooltip;
  final String? semanticsLabel;

  static IconData _defaultIcon(AppStatus? status) {
    switch (status) {
      case AppStatus.success:
        return Icons.check_circle_outline_rounded;
      case AppStatus.warning:
        return Icons.warning_amber_rounded;
      case AppStatus.danger:
        return Icons.error_outline_rounded;
      case AppStatus.info:
        return Icons.info_outline_rounded;
      case null:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color foreground = AppFeedback.statusForeground(status);
    final Color background = AppFeedback.statusBackground(status);
    final bool urgent =
        status == AppStatus.warning || status == AppStatus.danger;

    return Semantics(
      container: true,
      liveRegion: urgent,
      label: semanticsLabel,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: foreground.withValues(alpha: AppOpacity.overlay),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              icon ?? _defaultIcon(status),
              size: AppSizes.iconMd,
              color: foreground,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (title != null) ...<Widget>[
                    Text(title!, style: AppTextStyles.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(message, style: AppTextStyles.bodyMedium),
                  if (isDemo) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    const WaterDemoBadge(),
                  ],
                  if (action != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    action!,
                  ],
                ],
              ),
            ),
            if (onDismiss != null) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                onPressed: onDismiss,
                tooltip: dismissTooltip,
                icon: const Icon(Icons.close_rounded),
                iconSize: AppSizes.iconMd,
                color: AppColors.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
