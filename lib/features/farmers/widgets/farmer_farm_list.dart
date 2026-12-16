import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../farms/models/farm.dart';

/// Linked farms section for the farmer details page (TAR-08).
class FarmerFarmList extends StatelessWidget {
  const FarmerFarmList({super.key, required this.farms, this.onFarmTap});

  final List<Farm> farms;
  final ValueChanged<Farm>? onFarmTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'المزارع المرتبطة',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              _CountBadge(count: farms.length),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (farms.isEmpty)
            const AppEmptyState(
              icon: Icons.agriculture_outlined,
              message: 'لا توجد مزارع مرتبطة بهذا المزارع.',
            )
          else
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool wide = constraints.maxWidth >= 720;
                if (!wide) {
                  return Column(
                    children: <Widget>[
                      for (final Farm farm in farms)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _FarmTile(
                            farm: farm,
                            onTap: onFarmTap == null
                                ? null
                                : () => onFarmTap!(farm),
                          ),
                        ),
                    ],
                  );
                }

                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: <Widget>[
                    for (final Farm farm in farms)
                      SizedBox(
                        width: (constraints.maxWidth - AppSpacing.md) / 2,
                        child: _FarmTile(
                          farm: farm,
                          onTap: onFarmTap == null
                              ? null
                              : () => onFarmTap!(farm),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count',
        style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _FarmTile extends StatelessWidget {
  const _FarmTile({required this.farm, this.onTap});

  final Farm farm;
  final VoidCallback? onTap;

  static (String, Color) _status(FarmStatus status) {
    switch (status) {
      case FarmStatus.active:
        return ('نشطة', AppColors.success);
      case FarmStatus.inactive:
        return ('غير نشطة', AppColors.danger);
      case FarmStatus.needsAttention:
        return ('تحتاج متابعة', AppColors.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final (String statusLabel, Color statusColor) = _status(farm.status);

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.landscape_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            farm.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      farm.region,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${farm.areaHectares} هكتار',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.chevron_left, color: colors.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
