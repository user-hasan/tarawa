import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/farmer_media.dart';
import '../models/farmer.dart';

/// Displays a framed agricultural profile photo for [farmer], falling back to
/// the farmer's initials badge if the image asset fails to load.
class FarmerAvatar extends StatelessWidget {
  const FarmerAvatar({
    super.key,
    required this.farmer,
    this.size = 52,
    this.borderRadius = 14,
  });

  final Farmer farmer;
  final double size;
  final double borderRadius;

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'م';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts.last.characters.first}';
  }

  @override
  Widget build(BuildContext context) {
    final String assetPath = FarmerMedia.assetForFarmer(farmer);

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
          semanticLabel: 'صورة المزارع ${farmer.name}',
          errorBuilder: (_, _, _) => Center(
            child: Text(
              _initials(farmer.name),
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
