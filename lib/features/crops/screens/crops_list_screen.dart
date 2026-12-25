import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/components/buttons_theme.dart';
import '../../../core/theme/components/feedback_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/shared.dart';
import '../data/crop_filters.dart';
import '../widgets/crop_card.dart';
import '../widgets/crop_status_badge.dart';
import '../widgets/crop_table.dart';

/// Main crops list screen with search, filters, summary KPIs, and responsive
/// cards/table presentation (TAR-12, route `/crops`).
///
/// Rendered inside [AppShell], so this screen never builds its own [Scaffold].
/// Filter selections stay local to the screen while crop, farm, and water
/// source records are read reactively from [AppStore].
class CropsListScreen extends StatefulWidget {
  const CropsListScreen({
    super.key,
    this.store,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onAddCrop,
    this.onOpenCrop,
  });

  /// Optional explicit store for isolated tests; defaults to `AppScope.of`.
  final AppStore? store;

  /// Displays the loading state when `true`.
  final bool isLoading;

  /// Non-null message displays the error state with an optional retry button.
  final String? errorMessage;

  /// Retry callback shown in the error state when supplied.
  final VoidCallback? onRetry;

  /// Optional override for the add-crop CTA (defaults to `/crops/new`).
  final VoidCallback? onAddCrop;

  /// Optional override when tapping a crop item (defaults to `/crops/:id`).
  final ValueChanged<CropListItem>? onOpenCrop;

  @override
  State<CropsListScreen> createState() => _CropsListScreenState();
}

class _CropsListScreenState extends State<CropsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  CropFilterCriteria _criteria = CropFilterCriteria.empty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() => _criteria = CropFilterCriteria.empty);
  }

  void _handleAddCrop() {
    if (widget.onAddCrop != null) {
      widget.onAddCrop!();
      return;
    }
    Navigator.of(context).pushNamed('${AppRouteNames.crops}/new');
  }

  void _handleOpenCrop(CropListItem item) {
    if (widget.onOpenCrop != null) {
      widget.onOpenCrop!(item);
      return;
    }
    Navigator.of(context).pushNamed('${AppRouteNames.crops}/${item.crop.id}');
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = widget.store ?? AppScope.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final List<Farm> farms = CropFilters.availableFarms(store.farmList);
        final List<CropListItem> allValidItems = CropFilters.resolveValidItems(
          crops: store.cropList,
          farms: farms,
          waterSources: store.waterSourceList,
        );
        final List<String> types = CropFilters.availableTypes(allValidItems);

        // Guard against stale filter values if underlying records change.
        final String? safeSelectedType = types.contains(_criteria.selectedType)
            ? _criteria.selectedType
            : null;
        final String? safeSelectedFarmId =
            farms.any((Farm farm) => farm.id == _criteria.selectedFarmId)
            ? _criteria.selectedFarmId
            : null;
        final CropFilterCriteria effectiveCriteria = CropFilterCriteria(
          searchQuery: _criteria.searchQuery,
          selectedType: safeSelectedType,
          selectedStatus: _criteria.selectedStatus,
          selectedFarmId: safeSelectedFarmId,
        );

        final List<CropListItem> filteredItems = CropFilters.apply(
          allValidItems,
          effectiveCriteria,
        );
        final Map<CropStatus, int> statusCounts = CropFilters.countByStatus(
          allValidItems,
        );

        return DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.mintWash),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.contentMax,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _CropsHeader(onAddCrop: _handleAddCrop),
                    const SizedBox(height: AppSpacing.md),
                    if (widget.isLoading)
                      const _CropsLoadingState()
                    else if (widget.errorMessage != null)
                      _CropsErrorState(
                        message: widget.errorMessage!,
                        onRetry: widget.onRetry,
                      )
                    else ...<Widget>[
                      _CropsSummaryStrip(
                        totalCount: allValidItems.length,
                        growingCount: statusCounts[CropStatus.growing] ?? 0,
                        harvestedCount: statusCounts[CropStatus.harvested] ?? 0,
                        atRiskCount: statusCounts[CropStatus.atRisk] ?? 0,
                        selectedStatus: effectiveCriteria.selectedStatus,
                        onSelectStatus: (CropStatus? status) {
                          setState(() {
                            _criteria = effectiveCriteria.copyWith(
                              selectedStatus: status,
                              clearStatus: status == null,
                            );
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (allValidItems.isEmpty)
                        _CropsEmptyState(onAddCrop: _handleAddCrop)
                      else ...<Widget>[
                        _CropsFilterPanel(
                          searchController: _searchController,
                          criteria: effectiveCriteria,
                          types: types,
                          farms: farms,
                          totalCount: allValidItems.length,
                          filteredCount: filteredItems.length,
                          onSearchChanged: (String value) {
                            setState(() {
                              _criteria = effectiveCriteria.copyWith(
                                searchQuery: value,
                              );
                            });
                          },
                          onStatusSelected: (CropStatus? status) {
                            setState(() {
                              _criteria = effectiveCriteria.copyWith(
                                selectedStatus: status,
                                clearStatus: status == null,
                              );
                            });
                          },
                          onTypeChanged: (String? type) {
                            setState(() {
                              _criteria = effectiveCriteria.copyWith(
                                selectedType: type,
                                clearType: type == null,
                              );
                            });
                          },
                          onFarmChanged: (String? farmId) {
                            setState(() {
                              _criteria = effectiveCriteria.copyWith(
                                selectedFarmId: farmId,
                                clearFarm: farmId == null,
                              );
                            });
                          },
                          onReset: _resetFilters,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (filteredItems.isEmpty)
                          _CropsNoResultsState(onReset: _resetFilters)
                        else
                          _CropsResponsiveCollection(
                            items: filteredItems,
                            onSelectCrop: _handleOpenCrop,
                          ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CropsHeader extends StatelessWidget {
  const _CropsHeader({required this.onAddCrop});

  final VoidCallback onAddCrop;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Widget titleBlock = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.primary.withValues(
                      alpha: AppOpacity.overlayStrong,
                    ),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  child: Icon(
                    Icons.eco_outlined,
                    size: AppSizes.iconXl,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'المحاصيل الزراعية',
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'عرض المحاصيل المرتبطة بالمزارع ومصادر المياه ومتابعة حالتها.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final Widget addButton = DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.hero,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: AppShadows.glow,
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                filledButtonTheme: FilledButtonThemeData(
                  style: AppButtons.primary.copyWith(
                    backgroundColor: const WidgetStatePropertyAll<Color?>(
                      AppColors.transparent,
                    ),
                    shape: const WidgetStatePropertyAll<OutlinedBorder>(
                      StadiumBorder(),
                    ),
                  ),
                ),
              ),
              child: AppButton(
                label: 'إضافة محصول',
                icon: Icons.add,
                onPressed: onAddCrop,
              ),
            ),
          );

          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                titleBlock,
                const SizedBox(height: AppSpacing.md),
                addButton,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: titleBlock),
              const SizedBox(width: AppSpacing.md),
              addButton,
            ],
          );
        },
      ),
    );
  }
}

class _CropsSummaryStrip extends StatelessWidget {
  const _CropsSummaryStrip({
    required this.totalCount,
    required this.growingCount,
    required this.harvestedCount,
    required this.atRiskCount,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  final int totalCount;
  final int growingCount;
  final int harvestedCount;
  final int atRiskCount;
  final CropStatus? selectedStatus;
  final ValueChanged<CropStatus?> onSelectStatus;

  Widget _buildTileRow(List<Widget> rowTiles) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < rowTiles.length; i++) ...<Widget>[
            Expanded(child: rowTiles[i]),
            if (i < rowTiles.length - 1) const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<_CropKpiData> items = <_CropKpiData>[
      _CropKpiData(
        label: 'إجمالي المحاصيل',
        count: totalCount,
        icon: Icons.eco_outlined,
      ),
      _CropKpiData(
        label: 'قيد النمو',
        count: growingCount,
        icon: Icons.spa_outlined,
        status: AppStatus.success,
        filterStatus: CropStatus.growing,
      ),
      _CropKpiData(
        label: 'تم الحصاد',
        count: harvestedCount,
        icon: Icons.inventory_2_outlined,
        status: AppStatus.info,
        filterStatus: CropStatus.harvested,
      ),
      _CropKpiData(
        label: 'معرّضة للخطر',
        count: atRiskCount,
        icon: Icons.warning_amber_rounded,
        status: AppStatus.danger,
        filterStatus: CropStatus.atRisk,
      ),
    ];

    final List<Widget> tiles = <Widget>[
      for (final _CropKpiData item in items)
        _CropKpiTile(
          item: item,
          isSelected:
              item.filterStatus != null && selectedStatus == item.filterStatus,
          onTap: () {
            if (item.filterStatus == null) {
              onSelectStatus(null);
              return;
            }
            onSelectStatus(
              selectedStatus == item.filterStatus ? null : item.filterStatus,
            );
          },
        ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double textScale = MediaQuery.textScalerOf(context).scale(1);
        final int columns;
        if (constraints.maxWidth >= 900) {
          columns = 4;
        } else if (constraints.maxWidth >= 480 || textScale <= 1.4) {
          columns = 2;
        } else {
          // Single column under extreme text magnification on phones prevents
          // cramped KPI titles.
          columns = 1;
        }

        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < tiles.length; i++) ...<Widget>[
                tiles[i],
                if (i < tiles.length - 1) const SizedBox(height: AppSpacing.sm),
              ],
            ],
          );
        }

        if (columns == 2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildTileRow(<Widget>[tiles[0], tiles[1]]),
              const SizedBox(height: AppSpacing.sm),
              _buildTileRow(<Widget>[tiles[2], tiles[3]]),
            ],
          );
        }

        return _buildTileRow(tiles);
      },
    );
  }
}

@immutable
class _CropKpiData {
  const _CropKpiData({
    required this.label,
    required this.count,
    required this.icon,
    this.status,
    this.filterStatus,
  });

  final String label;
  final int count;
  final IconData icon;
  final AppStatus? status;
  final CropStatus? filterStatus;
}

class _CropKpiTile extends StatelessWidget {
  const _CropKpiTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _CropKpiData item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color iconBg = item.status == null
        ? AppColors.mint
        : AppFeedback.statusBackground(item.status);
    final Color iconFg = item.status == null
        ? AppColors.primaryDark
        : AppFeedback.statusForeground(item.status);
    final Color metricColor = item.status == null
        ? AppColors.primaryDark
        : iconFg;
    final String formattedCount = formatAppMetric(context, item.count);

    final Color surfaceColor = isSelected
        ? Color.lerp(AppColors.surface, iconBg, 0.45) ?? AppColors.surface
        : AppColors.surface;
    final Color borderColor = isSelected
        ? iconFg
        : AppColors.primary.withValues(alpha: AppOpacity.overlayStrong);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 92),
      child: CardChrome(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
          boxShadow: isSelected ? AppShadows.md : AppShadows.sm,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        semanticsLabel: isSelected
            ? '${item.label}: $formattedCount، محدد للتصفية'
            : '${item.label}: $formattedCount',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Icon(
                      item.icon,
                      size: AppSizes.iconMd,
                      color: iconFg,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      formattedCount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: metricColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropsFilterPanel extends StatelessWidget {
  const _CropsFilterPanel({
    required this.searchController,
    required this.criteria,
    required this.types,
    required this.farms,
    required this.totalCount,
    required this.filteredCount,
    required this.onSearchChanged,
    required this.onStatusSelected,
    required this.onTypeChanged,
    required this.onFarmChanged,
    required this.onReset,
  });

  final TextEditingController searchController;
  final CropFilterCriteria criteria;
  final List<String> types;
  final List<Farm> farms;
  final int totalCount;
  final int filteredCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<CropStatus?> onStatusSelected;
  final ValueChanged<String?> onTypeChanged;
  final ValueChanged<String?> onFarmChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final String resultsLabel =
        'النتائج: ${formatAppMetric(context, filteredCount)} '
        'من ${formatAppMetric(context, totalCount)}';

    final ThemeData baseTheme = Theme.of(context);
    final BorderRadius dropdownFieldRadius = BorderRadius.circular(
      AppRadius.xxl,
    );
    final ThemeData roundedFilterTheme = baseTheme.copyWith(
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        fillColor: AppColors.canvas,
        prefixIconColor: AppColors.primaryDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: dropdownFieldRadius,
          borderSide: BorderSide(
            color: AppColors.primary.withValues(
              alpha: AppOpacity.overlayStrong,
            ),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: dropdownFieldRadius,
          borderSide: BorderSide(
            color: AppColors.primary.withValues(
              alpha: AppOpacity.overlayStrong,
            ),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: dropdownFieldRadius,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );

    return SoftCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSearchField(
            controller: searchController,
            hintText: 'ابحث باسم المحصول أو المزرعة أو النوع',
            onChanged: onSearchChanged,
            semanticsLabel: 'بحث في المحاصيل',
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              ChoiceChip(
                label: const Text('الكل'),
                selected: criteria.selectedStatus == null,
                selectedColor: AppColors.mint,
                backgroundColor: AppColors.canvas,
                shape: const StadiumBorder(),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => onStatusSelected(null),
              ),
              for (final CropStatus status in CropStatus.values)
                ChoiceChip(
                  label: Text(cropStatusLabel(status)),
                  selected: criteria.selectedStatus == status,
                  selectedColor: AppColors.mint,
                  backgroundColor: AppColors.canvas,
                  shape: const StadiumBorder(),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (bool selected) {
                    onStatusSelected(selected ? status : null);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Theme(
            data: roundedFilterTheme,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double textScale = MediaQuery.textScalerOf(context)
                    .scale(1);
                final BorderRadius menuRadius = BorderRadius.circular(
                  AppRadius.card,
                );

                final Widget typeField = DropdownButtonFormField<String?>(
                  key: ValueKey<String?>('crop-type-${criteria.selectedType}'),
                  initialValue: criteria.selectedType,
                  isExpanded: true,
                  borderRadius: menuRadius,
                  dropdownColor: AppColors.canvas,
                  menuMaxHeight: 320,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primaryDark,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'نوع المحصول',
                    prefixIcon: Icon(
                      Icons.category_outlined,
                      size: AppSizes.iconMd,
                    ),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        'جميع الأنواع',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final String type in types)
                      DropdownMenuItem<String?>(
                        value: type,
                        child: Text(
                          type,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: onTypeChanged,
                );

                final Widget farmField = DropdownButtonFormField<String?>(
                  key: ValueKey<String?>(
                    'crop-farm-${criteria.selectedFarmId}',
                  ),
                  initialValue: criteria.selectedFarmId,
                  isExpanded: true,
                  borderRadius: menuRadius,
                  dropdownColor: AppColors.canvas,
                  menuMaxHeight: 320,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primaryDark,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'المزرعة',
                    prefixIcon: Icon(
                      Icons.agriculture_outlined,
                      size: AppSizes.iconMd,
                    ),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        'جميع المزارع',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final Farm farm in farms)
                      DropdownMenuItem<String?>(
                        value: farm.id,
                        child: Text(
                          farm.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: onFarmChanged,
                );

                if (constraints.maxWidth < 460 || textScale > 1.35) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      typeField,
                      const SizedBox(height: AppSpacing.sm),
                      farmField,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: typeField),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: farmField),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  Text(resultsLabel, style: AppTextStyles.bodySmall),
                  if (criteria.activeFilterCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        'فلاتر نشطة: ${formatAppMetric(context, criteria.activeFilterCount)}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                ],
              ),
              if (criteria.hasAnyFilter)
                AppButton(
                  label: 'إعادة تعيين الفلاتر',
                  variant: AppButtonVariant.text,
                  icon: Icons.filter_alt_off_outlined,
                  onPressed: onReset,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CropsResponsiveCollection extends StatelessWidget {
  const _CropsResponsiveCollection({
    required this.items,
    required this.onSelectCrop,
  });

  final List<CropListItem> items;
  final ValueChanged<CropListItem> onSelectCrop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 820) {
          return CropTable(items: items, onSelectCrop: onSelectCrop);
        }

        if (constraints.maxWidth >= 560) {
          final List<Widget> rows = <Widget>[];
          for (int i = 0; i < items.length; i += 2) {
            final CropListItem first = items[i];
            final CropListItem? second = i + 1 < items.length
                ? items[i + 1]
                : null;
            rows.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: CropCard(
                      item: first,
                      onTap: () => onSelectCrop(first),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: second == null
                        ? const SizedBox.shrink()
                        : CropCard(
                            item: second,
                            onTap: () => onSelectCrop(second),
                          ),
                  ),
                ],
              ),
            );
            if (i + 2 < items.length) {
              rows.add(const SizedBox(height: AppSpacing.md));
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < items.length; i++) ...<Widget>[
              CropCard(item: items[i], onTap: () => onSelectCrop(items[i])),
              if (i < items.length - 1) const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}

class _CropsLoadingState extends StatelessWidget {
  const _CropsLoadingState();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text(
                'جارٍ تحميل قائمة المحاصيل…',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropsErrorState extends StatelessWidget {
  const _CropsErrorState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AlertBanner(
      status: AppStatus.danger,
      title: 'تعذّر تحميل المحاصيل',
      message: message,
      action: onRetry == null
          ? null
          : AppButton(
              label: 'إعادة المحاولة',
              variant: AppButtonVariant.outlined,
              icon: Icons.refresh,
              onPressed: onRetry,
            ),
    );
  }
}

class _CropsEmptyState extends StatelessWidget {
  const _CropsEmptyState({required this.onAddCrop});

  final VoidCallback onAddCrop;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppEmptyState(
              icon: Icons.eco_outlined,
              message: 'لا توجد محاصيل مسجّلة حاليًا',
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'إضافة أول محصول',
              icon: Icons.add,
              onPressed: onAddCrop,
            ),
          ],
        ),
      ),
    );
  }
}

class _CropsNoResultsState extends StatelessWidget {
  const _CropsNoResultsState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppEmptyState(
              icon: Icons.search_off_rounded,
              message: 'لا توجد محاصيل مطابقة لخيارات البحث أو التصفية',
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'إعادة تعيين الفلاتر',
              variant: AppButtonVariant.outlined,
              icon: Icons.filter_alt_off_outlined,
              onPressed: onReset,
            ),
          ],
        ),
      ),
    );
  }
}
