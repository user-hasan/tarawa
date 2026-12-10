import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Shared empty state for data widgets.
///
/// It renders a muted icon and one line of text. [compact] switches to a small
/// inline row for dense tiles such as `MetricCard`.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    this.message = 'لا توجد بيانات',
    this.icon = Icons.insights_outlined,
    this.compact = false,
    this.semanticsLabel,
  });

  final String message;
  final IconData icon;
  final bool compact;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final Widget content = compact
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: AppSizes.iconSm, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.xxs),
              Flexible(
                child: Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: AppSizes.iconHuge,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
            ],
          );

    return Semantics(
      label: semanticsLabel ?? message,
      child: ExcludeSemantics(child: content),
    );
  }
}
