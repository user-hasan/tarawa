import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/farm_media.dart';
import '../models/farm.dart';

/// Displays a framed agricultural terraces/fields thumbnail for [farm],
/// falling back gracefully to an emerald agriculture icon badge if loading fails.
class FarmThumbnail extends StatelessWidget {
  const FarmThumbnail({
    super.key,
    required this.farm,
    this.size = 66,
    this.borderRadius = AppRadius.lg,
  });

  final Farm farm;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final String assetPath = FarmMedia.assetForFarm(farm);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: AppOpacity.overlayStrong),
        ),
        boxShadow: AppShadows.sm,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          semanticLabel: 'صورة مزرعة ${farm.name}',
          errorBuilder: (_, _, _) => Center(
            child: Icon(
              Icons.agriculture_outlined,
              size: size >= 60 ? AppSizes.iconXl : AppSizes.iconMd,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}
