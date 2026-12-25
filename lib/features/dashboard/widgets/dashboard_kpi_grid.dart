import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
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
    this.tintColor,
    this.accentColor,
  });

  final String label;
  final int value;
  final IconData icon;
  final String caption;
  final VoidCallback onTap;
  final AppStatus? status;
  final Color? tintColor;
  final Color? accentColor;
}

/// Responsive KPI card grid for the dashboard (2 columns on phone/tablet,
/// 4 columns on expanded desktop, 1 column on ultra-narrow screens).
///
/// Cards size to their content inside [IntrinsicHeight] rows so all cards in
/// a row share the same height without overflowing at large text scales.
class DashboardKpiGrid extends StatelessWidget {
  const DashboardKpiGrid({super.key, required this.items});

  final List<DashboardKpiItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double textScale = MediaQuery.textScalerOf(context).scale(1);
        final int columns = width >= 1024
            ? 4
            : (width >= 300 && textScale <= 1.6 ? 2 : 1);
        const double gap = AppSpacing.md;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (
              int start = 0;
              start < items.length;
              start += columns
            ) ...<Widget>[
              if (start > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int col = 0; col < columns; col++) ...<Widget>[
                      if (col > 0) const SizedBox(width: gap),
                      Expanded(
                        child: start + col < items.length
                            ? _DashboardKpiTile(item: items[start + col])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DashboardKpiTile extends StatelessWidget {
  const _DashboardKpiTile({required this.item});

  final DashboardKpiItem item;

  @override
  Widget build(BuildContext context) {
    final Color accent =
        item.accentColor ??
        switch (item.status) {
          AppStatus.success => AppColors.success,
          AppStatus.warning => AppColors.warning,
          AppStatus.danger => AppColors.danger,
          AppStatus.info => AppColors.info,
          null => AppColors.primary,
        };
    final Color tint = item.tintColor ?? accent.withValues(alpha: 0.08);
    final String formattedValue = AppMetric(value: item.value).text(context);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${item.label}: $formattedValue',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            constraints: const BoxConstraints(minHeight: 108),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: <Color>[AppColors.surface, tint],
              ),
              border: Border.all(
                color: accent.withValues(alpha: AppOpacity.overlay),
              ),
              boxShadow: AppShadows.sm,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Stack(
                children: <Widget>[
                  PositionedDirectional(
                    bottom: -10,
                    end: -8,
                    child: IgnorePointer(
                      child: Icon(
                        item.icon,
                        size: 64,
                        color: accent.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              item.icon,
                              size: AppSizes.iconMd,
                              color: accent,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Center(
                          child: Text(
                            formattedValue,
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.caption,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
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
