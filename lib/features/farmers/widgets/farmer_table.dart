import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/farmer.dart';

class FarmerTable extends StatelessWidget {
  const FarmerTable({
    super.key,
    required this.farmers,
    required this.farmsCountByFarmerId,
    required this.onSelect,
  });

  final List<Farmer> farmers;
  final Map<String, int> farmsCountByFarmerId;
  final ValueChanged<Farmer> onSelect;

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
            constraints: const BoxConstraints(minWidth: 760),
            child: DataTable(
              showCheckboxColumn: false,
              headingRowColor: WidgetStatePropertyAll(
                colors.surfaceContainerHighest,
              ),
              columnSpacing: 28,
              horizontalMargin: 20,
              columns: const [
                DataColumn(label: Text('الاسم')),
                DataColumn(label: Text('رقم الهاتف')),
                DataColumn(label: Text('المنطقة')),
                DataColumn(label: Text('عدد المزارع')),
                DataColumn(label: Text('الحالة')),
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
                  cells: [
                    DataCell(
                      Text(
                        farmer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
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
