import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Marks a water reading as demonstration data.
///
/// The badge is deliberately informational (blue), not a warning: demo data is
/// a provenance note, not a quality problem. It is shared by every water widget
/// so the wording and the colour never drift.
class WaterDemoBadge extends StatelessWidget {
  const WaterDemoBadge({super.key, this.label = 'بيانات تجريبية'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.science_outlined,
            size: AppSizes.iconXs,
            color: AppColors.info,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}
