import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/water_source_filters.dart';
import 'water_source_status_badge.dart';

/// Desktop data table displaying resolved water sources (TAR-15).
///
/// Built inside [AppCard] with flex columns instead of Material `DataTable` so
/// Arabic labels wrap safely without horizontal clipping at wide breakpoints.
class WaterSourceTable extends StatelessWidget {
  const WaterSourceTable({
    super.key,
    required this.items,
    required this.onSelectSource,
  });

  final List<WaterSourceListItem> items;
  final ValueChanged<WaterSourceListItem> onSelectSource;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.surfaceAlt),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  _HeaderCell(label: 'المصدر', flex: 3),
                  _HeaderCell(label: 'النوع', flex: 2),
                  _HeaderCell(label: 'المنطقة', flex: 2),
                  _HeaderCell(label: 'المزرعة', flex: 3),
                  _HeaderCell(label: 'آخر فحص', flex: 2),
                  _HeaderCell(label: 'الحالة', flex: 2),
                  const SizedBox(width: AppSizes.iconLg),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            _WaterSourceTableRow(
              item: items[i],
              onTap: () => onSelectSource(items[i]),
            ),
            if (i < items.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.label, required this.flex});

  final String label;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _WaterSourceTableRow extends StatelessWidget {
  const _WaterSourceTableRow({required this.item, required this.onTap});

  final WaterSourceListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String farmLabel = item.farm?.name ?? waterSourceNoFarmLabel;
    final String lastTestLabel = item.latestTestAt == null
        ? waterSourceNoTestLabel
        : formatWaterSourceTestDate(context, item.latestTestAt!);

    return Semantics(
      button: true,
      label:
          'عرض تفاصيل ${item.source.name}، '
          'المنطقة ${item.source.region}، '
          'الحالة ${waterSourceStatusLabel(item.source.status)}، '
          'آخر فحص $lastTestLabel',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: AppSizes.avatarSm,
                            height: AppSizes.avatarSm,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: const Icon(
                              Icons.water_drop_outlined,
                              size: AppSizes.iconSm,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              item.source.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      child: Text(
                        item.source.type,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      child: Text(
                        item.source.region,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      child: Text(
                        farmLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: item.farm == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      child: Text(
                        lastTestLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: item.latestTestAt == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: WaterSourceStatusBadge(status: item.source.status),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: AppSizes.iconLg,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
