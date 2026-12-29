import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/water_source_media.dart';
import '../models/water_source.dart';

/// Displays a water source's field photo framed in a rounded card, or falls
/// back explicitly to an emerald water icon when no matching photo exists.
class WaterSourceThumbnail extends StatelessWidget {
  const WaterSourceThumbnail({
    super.key,
    required this.source,
    this.size = 64,
    this.borderRadius = AppRadius.lg,
  });

  final WaterSource source;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final String? assetPath = WaterSourceMedia.assetForSource(source);

    if (assetPath == null) {
      return _WaterSourceFallbackBadge(
        size: size,
        borderRadius: borderRadius,
        sourceName: source.name,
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
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          semanticLabel: 'صورة مصدر المياه ${source.name}',
          errorBuilder: (_, _, _) => _WaterSourceFallbackBadge(
            size: size,
            borderRadius: borderRadius,
            sourceName: source.name,
          ),
        ),
      ),
    );
  }
}

class _WaterSourceFallbackBadge extends StatelessWidget {
  const _WaterSourceFallbackBadge({
    required this.size,
    required this.borderRadius,
    required this.sourceName,
  });

  final double size;
  final double borderRadius;
  final String sourceName;

  @override
  Widget build(BuildContext context) {
    final double iconSize = size >= 60 ? AppSizes.iconXl : AppSizes.iconMd;
    return Semantics(
      label: 'أيقونة بديلة لمصدر المياه $sourceName',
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
              Icons.water_drop_outlined,
              size: iconSize,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
