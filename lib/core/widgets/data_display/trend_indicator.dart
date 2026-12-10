import 'package:flutter/material.dart';

import '../../constants/app_trend.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Colour for a semantic trend tone.
Color appTrendColor(AppTrendTone tone) {
  switch (tone) {
    case AppTrendTone.positive:
      return AppColors.success;
    case AppTrendTone.negative:
      return AppColors.danger;
    case AppTrendTone.neutral:
      return AppColors.textSecondary;
  }
}

/// Icon for a semantic trend tone.
IconData appTrendIcon(AppTrendTone tone) {
  switch (tone) {
    case AppTrendTone.positive:
      return Icons.trending_up_rounded;
    case AppTrendTone.negative:
      return Icons.trending_down_rounded;
    case AppTrendTone.neutral:
      return Icons.trending_flat_rounded;
  }
}

/// Arrow + label that communicates a KPI change.
///
/// The [tone] is semantic (good / bad / neutral), not mathematical. A caller
/// that shows a falling turbidity value as an improvement passes
/// [AppTrendTone.positive] together with a label such as `-٢٫٤٪`.
class AppTrendIndicator extends StatelessWidget {
  const AppTrendIndicator({
    super.key,
    required this.tone,
    required this.label,
    this.showIcon = true,
  });

  final AppTrendTone tone;
  final String label;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final Color color = appTrendColor(tone);

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showIcon) ...<Widget>[
              Icon(appTrendIcon(tone), size: AppSizes.iconSm, color: color),
              const SizedBox(width: AppSpacing.xxs),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.delta.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
