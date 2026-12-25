import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/crop_media.dart';
import '../models/crop.dart';

/// Displays a crop's studio photo framed inside a clean white rounded showcase,
/// or falls back explicitly to a serene mint-green eco icon when no matching
/// asset exists for the crop type.
class CropThumbnail extends StatelessWidget {
  const CropThumbnail({
    super.key,
    required this.crop,
    this.size = 64,
    this.borderRadius = AppRadius.lg,
  });

  final Crop crop;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final String? assetPath = CropMedia.assetForCrop(crop);

    if (assetPath == null) {
      return _CropFallbackBadge(
        size: size,
        borderRadius: borderRadius,
        cropName: crop.name,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: AppOpacity.overlayStrong),
        ),
        boxShadow: AppShadows.sm,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Padding(
          padding: EdgeInsets.all(size >= 60 ? AppSpacing.xxs : 2),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            semanticLabel: 'صورة محصول ${crop.name}',
            errorBuilder: (_, _, _) {
              return _CropFallbackBadge(
                size: size,
                borderRadius: borderRadius,
                cropName: crop.name,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CropFallbackBadge extends StatelessWidget {
  const _CropFallbackBadge({
    required this.size,
    required this.borderRadius,
    required this.cropName,
  });

  final double size;
  final double borderRadius;
  final String cropName;

  @override
  Widget build(BuildContext context) {
    final double iconSize = size >= 60 ? AppSizes.iconXl : AppSizes.iconMd;
    return Semantics(
      label: 'أيقونة بديلة لمحصول $cropName',
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[AppColors.primaryLight, AppColors.mint],
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: AppColors.primary.withValues(
              alpha: AppOpacity.overlayStrong,
            ),
          ),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Icon(
              Icons.eco_outlined,
              size: iconSize,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
