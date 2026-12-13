import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/crop_filters.dart';
import 'crop_status_badge.dart';

/// Desktop data table displaying resolved crops (TAR-12).
///
/// Built inside [AppCard] with flex columns instead of Material `DataTable` so
/// Arabic labels wrap safely without horizontal clipping at wide breakpoints.
class CropTable extends StatelessWidget {
  const CropTable({super.key, required this.items, required this.onSelectCrop});

  final List<CropListItem> items;
  final ValueChanged<CropListItem> onSelectCrop;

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
                  _HeaderCell(label: 'المحصول', flex: 3),
                  _HeaderCell(label: 'النوع', flex: 2),
                  _HeaderCell(label: 'المزرعة', flex: 3),
                  _HeaderCell(label: 'مصدر المياه', flex: 3),
                  _HeaderCell(label: 'تاريخ الزراعة', flex: 2),
                  _HeaderCell(label: 'الحالة', flex: 2),
                  const SizedBox(width: AppSizes.iconLg),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            _CropTableRow(item: items[i], onTap: () => onSelectCrop(items[i])),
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

class _CropTableRow extends StatelessWidget {
  const _CropTableRow({required this.item, required this.onTap});

  final CropListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String waterSourceLabel = item.waterSource?.name ?? 'غير محدد';
    final String plantedDateLabel = formatCropDate(
      context,
      item.crop.plantedAt,
    );

    return Semantics(
      button: true,
      label:
          'عرض تفاصيل ${item.crop.name} في ${item.farm.name}، '
          'الحالة ${cropStatusLabel(item.crop.status)}',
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
                              Icons.eco_outlined,
                              size: AppSizes.iconSm,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              item.crop.name,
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
                        item.crop.type,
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
                        item.farm.name,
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
                        waterSourceLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: item.waterSource == null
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
                        plantedDateLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CropStatusBadge(status: item.crop.status),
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
