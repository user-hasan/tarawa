import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/farmer.dart';
import 'farmer_avatar.dart';

/// Visual rows of the card overflow menu (TAR-07).
enum _FarmerCardAction { edit, delete }

/// Modern, crisp farmer profile card displaying framed field portrait, status
/// badge, and a serene canvas-tinted metadata strip (UI #43).
class FarmerCard extends StatelessWidget {
  const FarmerCard({
    super.key,
    required this.farmer,
    required this.farmsCount,
    required this.isActive,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Farmer farmer;
  final int farmsCount;
  final bool isActive;
  final VoidCallback? onTap;

  /// Optional edit action. When both [onEdit] and [onDelete] are `null` the
  /// overflow menu is hidden.
  final VoidCallback? onEdit;

  /// Optional delete action, rendered in the danger colour.
  final VoidCallback? onDelete;

  bool get _hasActions => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = isActive ? AppColors.success : AppColors.danger;
    final String statusLabel = isActive ? 'نشط' : 'غير نشط';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: AppOpacity.overlay),
        ),
        boxShadow: AppShadows.sm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FarmerAvatar(farmer: farmer, size: 62),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            farmer.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.phone_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  farmer.phone,
                                  textDirection: TextDirection.ltr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 3,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    isActive
                                        ? Icons.check_circle_rounded
                                        : Icons.pause_circle_filled_rounded,
                                    size: 13,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    statusLabel,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_hasActions)
                      PopupMenuButton<_FarmerCardAction>(
                        tooltip: 'خيارات المزارع',
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.textSecondary,
                        ),
                        onSelected: (_FarmerCardAction action) {
                          switch (action) {
                            case _FarmerCardAction.edit:
                              onEdit?.call();
                            case _FarmerCardAction.delete:
                              onDelete?.call();
                          }
                        },
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<_FarmerCardAction>>[
                              if (onEdit != null)
                                const PopupMenuItem<_FarmerCardAction>(
                                  value: _FarmerCardAction.edit,
                                  child: _MenuRow(
                                    icon: Icons.edit_outlined,
                                    label: 'تعديل',
                                  ),
                                ),
                              if (onDelete != null)
                                const PopupMenuItem<_FarmerCardAction>(
                                  value: _FarmerCardAction.delete,
                                  child: _MenuRow(
                                    icon: Icons.delete_outline,
                                    label: 'حذف',
                                    color: AppColors.danger,
                                  ),
                                ),
                            ],
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.border.withValues(
                        alpha: AppOpacity.soft,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final bool compact = constraints.maxWidth < 260;
                            if (compact) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _MetadataBadge(
                                    icon: Icons.location_on_outlined,
                                    label: 'المنطقة',
                                    value: farmer.region,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  _MetadataBadge(
                                    icon: Icons.agriculture_outlined,
                                    label: 'المزارع',
                                    value: farmsCount.toString(),
                                    highlight: true,
                                  ),
                                ],
                              );
                            }

                            return IntrinsicHeight(
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _MetadataBadge(
                                      icon: Icons.location_on_outlined,
                                      label: 'المنطقة',
                                      value: farmer.region,
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: AppSpacing.md,
                                    thickness: 1,
                                    color: AppColors.border.withValues(
                                      alpha: AppOpacity.soft,
                                    ),
                                  ),
                                  Expanded(
                                    child: _MetadataBadge(
                                      icon: Icons.agriculture_outlined,
                                      label: 'المزارع',
                                      value: farmsCount.toString(),
                                      highlight: true,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(
                          alpha: AppOpacity.glassFill,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'عرض التفاصيل',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.chevron_right,
                              size: AppSizes.iconSm,
                              color: AppColors.primaryDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataBadge extends StatelessWidget {
  const _MetadataBadge({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: highlight ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              icon,
              size: 16,
              color: highlight ? AppColors.primaryDark : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelLarge.copyWith(
                  color: highlight
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor =
        color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      children: <Widget>[
        Icon(icon, size: AppSizes.iconSm, color: effectiveColor),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: effectiveColor),
          ),
        ),
      ],
    );
  }
}
