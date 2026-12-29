import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/farm_filters.dart';
import '../models/farm.dart';
import 'farm_thumbnail.dart';

/// Desktop table for farms (TAR-09).
class FarmTable extends StatelessWidget {
  const FarmTable({
    super.key,
    required this.farms,
    required this.ownerNameOf,
    required this.cropsSummaryOf,
    this.onFarmTap,
  });

  final List<Farm> farms;
  final String Function(Farm) ownerNameOf;
  final String Function(Farm) cropsSummaryOf;
  final ValueChanged<Farm>? onFarmTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 880),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Header(),
              const Divider(height: 1),
              for (int i = 0; i < farms.length; i++) ...<Widget>[
                _Row(
                  farm: farms[i],
                  ownerName: ownerNameOf(farms[i]),
                  cropsSummary: cropsSummaryOf(farms[i]),
                  onTap: onFarmTap == null ? null : () => onFarmTap!(farms[i]),
                ),
                if (i != farms.length - 1)
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.bold);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: AppOpacity.glassFill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: <Widget>[
            _Cell(width: 240, child: Text('المزرعة', style: style)),
            _Cell(width: 170, child: Text('المالك', style: style)),
            _Cell(width: 130, child: Text('المنطقة', style: style)),
            _Cell(width: 100, child: Text('المساحة', style: style)),
            _Cell(width: 220, child: Text('المحاصيل', style: style)),
            _Cell(width: 160, child: Text('الحالة', style: style)),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.farm,
    required this.ownerName,
    required this.cropsSummary,
    this.onTap,
  });
  final Farm farm;
  final String ownerName;
  final String cropsSummary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TextStyle? body = Theme.of(context).textTheme.bodyMedium;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: <Widget>[
            _Cell(
              width: 240,
              child: Row(
                children: <Widget>[
                  FarmThumbnail(
                    farm: farm,
                    size: 38,
                    borderRadius: AppRadius.md,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      farm.name,
                      style: body?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            _Cell(
              width: 170,
              child: Text(
                ownerName,
                style: body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _Cell(
              width: 130,
              child: Text(
                farm.region,
                style: body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _Cell(
              width: 100,
              child: Text(
                '${_formatArea(farm.areaHectares)} هكتار',
                style: body,
              ),
            ),
            _Cell(
              width: 220,
              child: Text(
                cropsSummary,
                style: body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _Cell(
              width: 160,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _FarmStatusBadge(status: farm.status),
              ),
            ),
            SizedBox(
              width: 40,
              child: onTap == null
                  ? const SizedBox.shrink()
                  : Icon(Icons.chevron_left, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatArea(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(1);
  }
}

class _FarmStatusBadge extends StatelessWidget {
  const _FarmStatusBadge({required this.status});

  final FarmStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (status) {
      FarmStatus.active => (AppColors.success, Icons.check_circle),
      FarmStatus.inactive => (
        AppColors.textSecondary,
        Icons.pause_circle_outline,
      ),
      FarmStatus.needsAttention => (
        AppColors.warning,
        Icons.warning_amber_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              farmStatusLabel(status),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.width, required this.child});
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        child: child,
      ),
    );
  }
}
