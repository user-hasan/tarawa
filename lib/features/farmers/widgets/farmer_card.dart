import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../models/farmer.dart';

/// Visual rows of the card overflow menu (TAR-07).
enum _FarmerCardAction { edit, delete }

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
  /// overflow menu is hidden and the card looks exactly like TAR-06.
  final VoidCallback? onEdit;

  /// Optional delete action, rendered in the danger colour.
  final VoidCallback? onDelete;

  bool get _hasActions => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = isActive ? AppColors.success : AppColors.danger;
    final statusLabel = isActive ? 'نشط' : 'غير نشط';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant, width: 0.7),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.person_outline,
                      color: colors.primary,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          farmer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          farmer.phone,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (_hasActions)
                    PopupMenuButton<_FarmerCardAction>(
                      tooltip: 'خيارات المزارع',
                      icon: const Icon(Icons.more_vert),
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
                  const Icon(Icons.chevron_left, size: 20),
                ],
              ),
              const SizedBox(height: 18),
              Divider(color: colors.outlineVariant, height: 1),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InfoItem(
                      icon: Icons.location_on_outlined,
                      title: 'المنطقة',
                      value: farmer.region,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InfoItem(
                      icon: Icons.agriculture_outlined,
                      title: 'المزارع',
                      value: farmsCount.toString(),
                      highlight: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'الحالة',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? Icons.check_circle : Icons.cancel,
                          size: 15,
                          color: statusColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.title,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: highlight
            ? colors.primaryContainer.withValues(alpha: 0.5)
            : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
