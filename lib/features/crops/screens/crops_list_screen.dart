import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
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

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _CropsHeader(onAddCrop: _handleAddCrop),
                  const SizedBox(height: AppSpacing.lg),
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
                    ),
                    const SizedBox(height: AppSpacing.lg),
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
                      const SizedBox(height: AppSpacing.lg),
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
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('المحاصيل الزراعية', style: AppTextStyles.headlineMedium),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'عرض المحاصيل المرتبطة بالمزارع ومصادر المياه ومتابعة حالتها.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );

        final Widget addButton = AppButton(
          label: 'إضافة محصول',
          icon: Icons.add,
          onPressed: onAddCrop,
        );

        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              heading,
              const SizedBox(height: AppSpacing.md),
              addButton,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: heading),
            const SizedBox(width: AppSpacing.md),
            addButton,
          ],
        );
      },
    );
  }
}

class _CropsSummaryStrip extends StatelessWidget {
  const _CropsSummaryStrip({
    required this.totalCount,
    required this.growingCount,
    required this.harvestedCount,
    required this.atRiskCount,
  });

  final int totalCount;
  final int growingCount;
  final int harvestedCount;
  final int atRiskCount;

  @override
  Widget build(BuildContext context) {
    final List<Widget> cards = <Widget>[
      StatCard(
        label: 'إجمالي المحاصيل',
        icon: Icons.eco_outlined,
        metric: AppMetric(value: totalCount),
      ),
      StatCard(
        label: 'قيد النمو',
        icon: Icons.spa_outlined,
        status: AppStatus.success,
        metric: AppMetric(value: growingCount),
      ),
      StatCard(
        label: 'تم الحصاد',
        icon: Icons.inventory_2_outlined,
        status: AppStatus.info,
        metric: AppMetric(value: harvestedCount),
      ),
      StatCard(
        label: 'معرّضة للخطر',
        icon: Icons.warning_amber_rounded,
        status: AppStatus.danger,
        metric: AppMetric(value: atRiskCount),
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
              for (int i = 0; i < cards.length; i++) ...<Widget>[
                cards[i],
                if (i < cards.length - 1) const SizedBox(height: AppSpacing.sm),
              ],
            ],
          );
        }

        if (columns == 2) {
          return Column(
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: cards[0]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: cards[2]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int i = 0; i < cards.length; i++) ...<Widget>[
              Expanded(child: cards[i]),
              if (i < cards.length - 1) const SizedBox(width: AppSpacing.sm),
            ],
          ],
        );
      },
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

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSearchField(
            controller: searchController,
            hintText: 'ابحث باسم المحصول أو المزرعة أو النوع',
            onChanged: onSearchChanged,
            semanticsLabel: 'بحث في المحاصيل',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              ChoiceChip(
                label: const Text('الكل'),
                selected: criteria.selectedStatus == null,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => onStatusSelected(null),
              ),
              for (final CropStatus status in CropStatus.values)
                ChoiceChip(
                  label: Text(cropStatusLabel(status)),
                  selected: criteria.selectedStatus == status,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (bool selected) {
                    onStatusSelected(selected ? status : null);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget typeField = DropdownButtonFormField<String?>(
                key: ValueKey<String?>('crop-type-${criteria.selectedType}'),
                initialValue: criteria.selectedType,
                isExpanded: true,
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
                key: ValueKey<String?>('crop-farm-${criteria.selectedFarmId}'),
                initialValue: criteria.selectedFarmId,
                isExpanded: true,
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

              if (constraints.maxWidth < 560) {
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
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppEmptyState(
              icon: Icons.search_off_rounded,
              message: 'لا توجد محاصيل مطابقة لخيارات البحث أو التصفية',
            ),
            const SizedBox(height: AppSpacing.md),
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
