import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';

/// One derived activity entry for [RecentActivity].
class DashboardActivityEvent {
  const DashboardActivityEvent({
    required this.icon,
    required this.title,
    required this.date,
    required this.path,
  });

  final IconData icon;
  final String title;
  final DateTime date;

  /// Route opened when the row is tapped.
  final String path;
}

/// Latest activity feed derived live from tests, lab results and alerts.
///
/// TAR-03 has no separate activity-log entity, so events are composed in the
/// dashboard screen from the newest records of each source and passed here
/// already sorted newest-first. No activity is invented.
class RecentActivity extends StatelessWidget {
  const RecentActivity({
    super.key,
    required this.events,
    required this.onTapEvent,
  });

  final List<DashboardActivityEvent> events;
  final ValueChanged<DashboardActivityEvent> onTapEvent;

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
                    Icons.history_outlined,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'آخر الأنشطة',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (events.isEmpty)
            const AppEmptyState(
              compact: true,
              icon: Icons.history_outlined,
              message: 'لا يوجد نشاط بعد',
            )
          else
            for (final DashboardActivityEvent event in events.take(
              5,
            )) ...<Widget>[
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
                    onTap: () => onTapEvent(event),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        children: <Widget>[
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xs),
                              child: Icon(
                                event.icon,
                                size: AppSizes.iconMd,
                                color: AppColors.primaryDark,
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
                                  event.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyMedium,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  dateFormat.format(event.date),
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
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
