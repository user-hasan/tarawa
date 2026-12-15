import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';

/// One KPI entry shown by [DashboardKpiGrid].
class DashboardKpiItem {
  const DashboardKpiItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.caption,
    required this.onTap,
    this.status,
  });

  final String label;
  final int value;
  final IconData icon;
  final String caption;
  final VoidCallback onTap;
  final AppStatus? status;
}

/// Responsive KPI card grid for the dashboard (1/2/4 columns).
///
/// Column count follows the TAR-05 acceptance layout: one column on phones,
/// two on medium widths, and four on expanded widths. Cards size to their
/// content (no fixed aspect ratio), so large text scales wrap instead of
/// overflowing.
class DashboardKpiGrid extends StatelessWidget {
  const DashboardKpiGrid({super.key, required this.items});

  final List<DashboardKpiItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final int columns = width >= 1024 ? 4 : (width >= 600 ? 2 : 1);
        final double gap = AppSpacing.md;
        final double itemWidth = (width - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final DashboardKpiItem item in items)
              SizedBox(
                width: itemWidth,
                child: StatCard(
                  label: item.label,
                  icon: item.icon,
                  caption: item.caption,
                  status: item.status,
                  onTap: item.onTap,
                  semanticsLabel:
                      '${item.label}: ${AppMetric(value: item.value).text(context)}',
                  metric: AppMetric(value: item.value),
                ),
              ),
          ],
        );
      },
    );
  }
}
