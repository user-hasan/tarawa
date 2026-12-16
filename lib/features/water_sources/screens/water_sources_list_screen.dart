import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/shared.dart';
import '../data/water_source_filters.dart';
import '../widgets/water_source_card.dart';
import '../widgets/water_source_status_badge.dart';
import '../widgets/water_source_table.dart';

/// Main water sources list screen with search, filters, summary KPIs, and
/// responsive cards/table presentation (TAR-15, route `/water-sources`).
///
/// Rendered inside [AppShell], so this screen never builds its own [Scaffold].
/// Filter selections stay local to the screen while water source, farm, and
/// water test records are read reactively from [AppStore].
class WaterSourcesListScreen extends StatefulWidget {
  const WaterSourcesListScreen({
    super.key,
    this.store,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onAddSource,
    this.onOpenSource,
  });

  /// Optional explicit store for isolated tests; defaults to `AppScope.of`.
  final AppStore? store;

  /// Displays the loading state when `true`.
  final bool isLoading;

  /// Non-null message displays the error state with an optional retry button.
  final String? errorMessage;

  /// Retry callback shown in the error state when supplied.
  final VoidCallback? onRetry;

  /// Optional override for the add-source CTA (defaults to `/water-sources/new`).
  final VoidCallback? onAddSource;

  /// Optional override when tapping a source item (defaults to
  /// `/water-sources/:id`).
  final ValueChanged<WaterSourceListItem>? onOpenSource;

  @override
  State<WaterSourcesListScreen> createState() => _WaterSourcesListScreenState();
}

class _WaterSourcesListScreenState extends State<WaterSourcesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  WaterSourceFilterCriteria _criteria = WaterSourceFilterCriteria.empty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() => _criteria = WaterSourceFilterCriteria.empty);
  }

  void _handleAddSource() {
    if (widget.onAddSource != null) {
      widget.onAddSource!();
      return;
    }
    Navigator.of(context).pushNamed('${AppRouteNames.waterSources}/new');
  }

  void _handleOpenSource(WaterSourceListItem item) {
    if (widget.onOpenSource != null) {
      widget.onOpenSource!(item);
      return;
    }
    Navigator.of(context)
        .pushNamed('${AppRouteNames.waterSources}/${item.source.id}');
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = widget.store ?? AppScope.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final List<WaterSourceListItem> allItems =
            WaterSourceFilters.resolveItems(
              sources: store.waterSourceList,
              farms: store.farmList,
              waterTests: store.waterTestList,
            );
        final List<String> types = WaterSourceFilters.availableTypes(allItems);
        final List<String> regions = WaterSourceFilters.availableRegions(
          allItems,
        );

        // Guard against stale filter values if underlying records change.
        final String? safeSelectedType = types.contains(_criteria.selectedType)
            ? _criteria.selectedType
            : null;
        final String? safeSelectedRegion =
            regions.contains(_criteria.selectedRegion)
            ? _criteria.selectedRegion
            : null;
        final WaterSourceFilterCriteria effectiveCriteria =
            WaterSourceFilterCriteria(
              searchQuery: _criteria.searchQuery,
              selectedType: safeSelectedType,
              selectedStatus: _criteria.selectedStatus,
              selectedRegion: safeSelectedRegion,
            );

        final List<WaterSourceListItem> filteredItems =
            WaterSourceFilters.apply(allItems, effectiveCriteria);
        final Map<WaterSourceStatus, int> statusCounts =
            WaterSourceFilters.countByStatus(allItems);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _WaterSourcesHeader(onAddSource: _handleAddSource),
                  const SizedBox(height: AppSpacing.lg),
                  if (widget.isLoading)
                    const _WaterSourcesLoadingState()
                  else if (widget.errorMessage != null)
                    _WaterSourcesErrorState(
                      message: widget.errorMessage!,
                      onRetry: widget.onRetry,
                    )
                  else ...<Widget>[
                    _WaterSourcesSummaryStrip(
                      totalCount: allItems.length,
                      activeCount: statusCounts[WaterSourceStatus.active] ?? 0,
                      maintenanceCount:
                          statusCounts[WaterSourceStatus.maintenance] ?? 0,
                      inactiveCount:
                          statusCounts[WaterSourceStatus.inactive] ?? 0,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (allItems.isEmpty)
                      _WaterSourcesEmptyState(onAddSource: _handleAddSource)
                    else ...<Widget>[
                      _WaterSourcesFilterPanel(
                        searchController: _searchController,
                        criteria: effectiveCriteria,
                        types: types,
                        regions: regions,
                        totalCount: allItems.length,
                        filteredCount: filteredItems.length,
                        onSearchChanged: (String value) {
                          setState(() {
                            _criteria = effectiveCriteria.copyWith(
                              searchQuery: value,
                            );
                          });
                        },
                        onStatusSelected: (WaterSourceStatus? status) {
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
                        onRegionChanged: (String? region) {
                          setState(() {
                            _criteria = effectiveCriteria.copyWith(
                              selectedRegion: region,
                              clearRegion: region == null,
                            );
                          });
                        },
                        onReset: _resetFilters,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (filteredItems.isEmpty)
                        _WaterSourcesNoResultsState(onReset: _resetFilters)
                      else
                        _WaterSourcesResponsiveCollection(
                          items: filteredItems,
                          onSelectSource: _handleOpenSource,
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

class _WaterSourcesHeader extends StatelessWidget {
  const _WaterSourcesHeader({required this.onAddSource});

  final VoidCallback onAddSource;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('مصادر المياه', style: AppTextStyles.headlineMedium),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'متابعة الآبار والعيون والقنوات والخزانات المسجّلة وحالة آخر فحص لها.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );

        final Widget addButton = AppButton(
          label: 'إضافة مصدر مياه',
          icon: Icons.add,
          onPressed: onAddSource,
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

class _WaterSourcesSummaryStrip extends StatelessWidget {
  const _WaterSourcesSummaryStrip({
    required this.totalCount,
    required this.activeCount,
    required this.maintenanceCount,
    required this.inactiveCount,
  });

  final int totalCount;
  final int activeCount;
  final int maintenanceCount;
  final int inactiveCount;

  @override
  Widget build(BuildContext context) {
    final List<Widget> cards = <Widget>[
      StatCard(
        label: 'إجمالي المصادر',
        icon: Icons.waves_outlined,
        metric: AppMetric(value: totalCount),
      ),
      StatCard(
        label: 'مصادر نشطة',
        icon: Icons.check_circle_outline,
        status: AppStatus.success,
        metric: AppMetric(value: activeCount),
      ),
      StatCard(
        label: 'تحت الصيانة',
        icon: Icons.build_outlined,
        status: AppStatus.warning,
        metric: AppMetric(value: maintenanceCount),
      ),
      StatCard(
        label: 'غير نشطة',
        icon: Icons.pause_circle_outline,
        status: AppStatus.info,
        metric: AppMetric(value: inactiveCount),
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

class _WaterSourcesFilterPanel extends StatelessWidget {
  const _WaterSourcesFilterPanel({
    required this.searchController,
    required this.criteria,
    required this.types,
    required this.regions,
    required this.totalCount,
    required this.filteredCount,
    required this.onSearchChanged,
    required this.onStatusSelected,
    required this.onTypeChanged,
    required this.onRegionChanged,
    required this.onReset,
  });

  final TextEditingController searchController;
  final WaterSourceFilterCriteria criteria;
  final List<String> types;
  final List<String> regions;
  final int totalCount;
  final int filteredCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<WaterSourceStatus?> onStatusSelected;
  final ValueChanged<String?> onTypeChanged;
  final ValueChanged<String?> onRegionChanged;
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
            hintText: 'ابحث باسم المصدر أو المنطقة',
            onChanged: onSearchChanged,
            semanticsLabel: 'بحث في مصادر المياه',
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
              for (final WaterSourceStatus status in WaterSourceStatus.values)
                ChoiceChip(
                  label: Text(waterSourceStatusLabel(status)),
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
                key: ValueKey<String?>(
                  'water-source-type-${criteria.selectedType}',
                ),
                initialValue: criteria.selectedType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'نوع المصدر',
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    size: AppSizes.iconMd,
                  ),
                ),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      'كل الأنواع',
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

              final Widget regionField = DropdownButtonFormField<String?>(
                key: ValueKey<String?>(
                  'water-source-region-${criteria.selectedRegion}',
                ),
                initialValue: criteria.selectedRegion,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'المنطقة',
                  prefixIcon: Icon(Icons.place_outlined, size: AppSizes.iconMd),
                ),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      'كل المناطق',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final String region in regions)
                    DropdownMenuItem<String?>(
                      value: region,
                      child: Text(
                        region,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: onRegionChanged,
              );

              if (constraints.maxWidth < 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    typeField,
                    const SizedBox(height: AppSpacing.sm),
                    regionField,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: typeField),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: regionField),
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
                        'الفلاتر النشطة: '
                        '${formatAppMetric(context, criteria.activeFilterCount)}',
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

class _WaterSourcesResponsiveCollection extends StatelessWidget {
  const _WaterSourcesResponsiveCollection({
    required this.items,
    required this.onSelectSource,
  });

  final List<WaterSourceListItem> items;
  final ValueChanged<WaterSourceListItem> onSelectSource;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 900) {
          return WaterSourceTable(items: items, onSelectSource: onSelectSource);
        }

        if (constraints.maxWidth >= 560) {
          final List<Widget> rows = <Widget>[];
          for (int i = 0; i < items.length; i += 2) {
            final WaterSourceListItem first = items[i];
            final WaterSourceListItem? second = i + 1 < items.length
                ? items[i + 1]
                : null;
            rows.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: WaterSourceCard(
                      item: first,
                      onTap: () => onSelectSource(first),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: second == null
                        ? const SizedBox.shrink()
                        : WaterSourceCard(
                            item: second,
                            onTap: () => onSelectSource(second),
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
              WaterSourceCard(
                item: items[i],
                onTap: () => onSelectSource(items[i]),
              ),
              if (i < items.length - 1) const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}

class _WaterSourcesLoadingState extends StatelessWidget {
  const _WaterSourcesLoadingState();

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
                'جارٍ تحميل مصادر المياه…',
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

class _WaterSourcesErrorState extends StatelessWidget {
  const _WaterSourcesErrorState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AlertBanner(
      status: AppStatus.danger,
      title: 'تعذّر تحميل مصادر المياه',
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

class _WaterSourcesEmptyState extends StatelessWidget {
  const _WaterSourcesEmptyState({required this.onAddSource});

  final VoidCallback onAddSource;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppEmptyState(
              icon: Icons.water_drop_outlined,
              message: 'لا توجد مصادر مياه مسجّلة حاليًا',
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'إضافة أول مصدر مياه',
              icon: Icons.add,
              onPressed: onAddSource,
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterSourcesNoResultsState extends StatelessWidget {
  const _WaterSourcesNoResultsState({required this.onReset});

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
              message: 'لا توجد مصادر مياه مطابقة لخيارات البحث أو التصفية',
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
