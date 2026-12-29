import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/components/feedback_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../alerts/models/alert.dart';

/// Latest alerts feed for the dashboard (TAR-05).
///
/// Shows the newest alerts first; tapping a row opens its detail route.
/// Severities reuse the existing status color mapping — no new severity
/// colors or thresholds are introduced here.
class RecentAlerts extends StatelessWidget {
  const RecentAlerts({
    super.key,
    required this.alerts,
    required this.onTapAlert,
  });

  /// Already sorted newest-first by the caller.
  final List<Alert> alerts;

  final ValueChanged<Alert> onTapAlert;

  AppStatus _statusFor(AlertSeverity severity) {
    return switch (severity) {
      AlertSeverity.critical => AppStatus.danger,
      AlertSeverity.high => AppStatus.warning,
      AlertSeverity.medium => AppStatus.info,
      AlertSeverity.low => AppStatus.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateFormat dateFormat = DateFormat.yMd(locale);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'أحدث التنبيهات',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (alerts.isEmpty)
            const AppEmptyState(
              compact: true,
              icon: Icons.notifications_none,
              message: 'لا توجد تنبيهات حاليًا',
            )
          else
            for (final Alert alert in alerts.take(5)) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.45),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => onTapAlert(alert),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        children: <Widget>[
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppFeedback.statusBackground(
                                _statusFor(alert.severity),
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xs),
                              child: Icon(
                                Icons.notifications_outlined,
                                size: AppSizes.iconMd,
                                color: AppFeedback.statusForeground(
                                  _statusFor(alert.severity),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  alert.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyMedium,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  '${alert.type} • ${dateFormat.format(alert.date)}',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}
