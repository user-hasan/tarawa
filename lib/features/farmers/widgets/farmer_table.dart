import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_spacing.dart';
import '../models/farmer.dart';
import 'farmer_avatar.dart';

class FarmerTable extends StatelessWidget {
  const FarmerTable({
    super.key,
    required this.farmers,
    required this.farmsCountByFarmerId,
    required this.onSelect,
    this.onEdit,
    this.onDelete,
  });

  final List<Farmer> farmers;
  final Map<String, int> farmsCountByFarmerId;
  final ValueChanged<Farmer> onSelect;

  /// Optional row actions (TAR-07). When both are `null` the table renders the
  /// exact TAR-06 column set.
  final ValueChanged<Farmer>? onEdit;
  final ValueChanged<Farmer>? onDelete;

  bool get _hasActions => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: _hasActions ? 840 : 760),
            child: DataTable(
              showCheckboxColumn: false,
              headingRowColor: WidgetStatePropertyAll(
                AppColors.mint.withValues(alpha: AppOpacity.glassFill),
              ),
              columnSpacing: 28,
              horizontalMargin: 20,
              columns: <DataColumn>[
                const DataColumn(label: Text('الاسم')),
                const DataColumn(label: Text('رقم الهاتف')),
                const DataColumn(label: Text('المنطقة')),
                const DataColumn(label: Text('عدد المزارع')),
                const DataColumn(label: Text('الحالة')),
                if (_hasActions) const DataColumn(label: Text('إجراءات')),
              ],
              rows: farmers.map((farmer) {
                final farmsCount = farmsCountByFarmerId[farmer.id] ?? 0;
                final isActive = farmsCount > 0;
                final statusColor = isActive
                    ? AppColors.success
                    : AppColors.danger;
                final statusLabel = isActive ? 'نشط' : 'غير نشط';

                return DataRow(
                  onSelectChanged: (_) => onSelect(farmer),
                  cells: <DataCell>[
                    DataCell(
                      Row(
                        children: <Widget>[
                          FarmerAvatar(
                            farmer: farmer,
                            size: 36,
                            borderRadius: AppRadius.md,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Text(
                              farmer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(farmer.phone, textDirection: TextDirection.ltr),
                    ),
                    DataCell(Text(farmer.region)),
                    DataCell(Text(farmsCount.toString())),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (_hasActions)
                      DataCell(
                        PopupMenuButton<_FarmerTableAction>(
                          tooltip: 'خيارات المزارع',
                          icon: const Icon(Icons.more_vert),
                          onSelected: (_FarmerTableAction action) {
                            switch (action) {
                              case _FarmerTableAction.edit:
                                onEdit?.call(farmer);
                              case _FarmerTableAction.delete:
                                onDelete?.call(farmer);
                            }
                          },
                          itemBuilder: (BuildContext context) =>
                              <PopupMenuEntry<_FarmerTableAction>>[
                                if (onEdit != null)
                                  const PopupMenuItem<_FarmerTableAction>(
                                    value: _FarmerTableAction.edit,
                                    child: _TableMenuRow(
                                      icon: Icons.edit_outlined,
                                      label: 'تعديل',
                                    ),
                                  ),
                                if (onDelete != null)
                                  const PopupMenuItem<_FarmerTableAction>(
                                    value: _FarmerTableAction.delete,
                                    child: _TableMenuRow(
                                      icon: Icons.delete_outline,
                                      label: 'حذف',
                                      color: AppColors.danger,
                                    ),
                                  ),
                              ],
                        ),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

enum _FarmerTableAction { edit, delete }

class _TableMenuRow extends StatelessWidget {
  const _TableMenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor =
        color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: effectiveColor),
        const SizedBox(width: 8),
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
