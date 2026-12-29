import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/state/app_scope.dart';
import '../../crops/models/crop.dart';
import '../../farmers/models/farmer.dart';
import '../data/farm_filters.dart';
import '../models/farm.dart';
import '../widgets/farm_card.dart';
import '../widgets/farm_table.dart';
import '../widgets/farms_hero_banner.dart';

/// Farms list with search, interactive KPI status strip, and collapsible
/// region/owner filters (TAR-09 / UI #43).
class FarmsListScreen extends StatefulWidget {
  const FarmsListScreen({super.key});

  @override
  State<FarmsListScreen> createState() => _FarmsListScreenState();
}

class _FarmsListScreenState extends State<FarmsListScreen> {
  FarmFilters _filters = const FarmFilters();
  late final TextEditingController _searchController;
  bool _showFiltersDrawer = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilters(FarmFilters next) {
    setState(() => _filters = next);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() => _filters = const FarmFilters());
  }

  void _openAdd() {
    Navigator.of(context).pushNamed('${AppRouteNames.farms}/new');
  }

  void _openDetails(Farm farm) {
    Navigator.of(context).pushNamed('${AppRouteNames.farms}/${farm.id}');
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final List<Farm> farms = store.farmList;
        final List<Farmer> farmers = store.farmerList;
        final List<Crop> crops = store.cropList;

        final Map<String, Farmer> farmersById = <String, Farmer>{
          for (final Farmer f in farmers) f.id: f,
        };
        final Map<String, Crop> cropsById = <String, Crop>{
          for (final Crop c in crops) c.id: c,
        };

        final List<String> regions = farmRegions(farms);
        final List<Farmer> owners = farmOwners(farms, farmers);
        final String? safeRegion =
            (_filters.region != null && regions.contains(_filters.region))
            ? _filters.region
            : null;
        final String? safeOwnerId =
            (_filters.ownerId != null &&
                owners.any((Farmer f) => f.id == _filters.ownerId))
            ? _filters.ownerId
            : null;
        final FarmFilters effectiveFilters = _filters.copyWith(
          region: safeRegion,
          ownerId: safeOwnerId,
        );
        final List<Farm> filtered = applyFarmFilters(
          farms,
          effectiveFilters,
          farmersById: farmersById,
        );

        final int activeCount = farms
            .where((Farm f) => f.status == FarmStatus.active)
            .length;
        final int attentionCount = farms
            .where((Farm f) => f.status == FarmStatus.needsAttention)
            .length;

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double horizontal = constraints.maxWidth >= 900
                ? AppSpacing.xl
                : AppSpacing.md;
            final bool wide = constraints.maxWidth >= 900;

            return DecoratedBox(
              decoration: const BoxDecoration(gradient: AppGradients.mintWash),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  AppSpacing.md,
                  horizontal,
                  AppSpacing.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        FarmsHeroBanner(
                          title: 'المزارع',
                          subtitle: 'إدارة ومتابعة المزارع والمدرجات الزراعية ومصادرها.',
                          countLabel: '${farms.length} مزرعة',
                          actionLabel: 'إضافة مزرعة',
                          onAction: _openAdd,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _FarmsKpiStrip(
                          totalCount: farms.length,
                          activeCount: activeCount,
                          attentionCount: attentionCount,
                          selectedStatus: _filters.status,
                          onSelectStatus: (FarmStatus? status) =>
                              _updateFilters(_filters.copyWith(status: status)),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildCompactSearchBar(
                          context,
                          hasDropdownFilters:
                              safeRegion != null || safeOwnerId != null,
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: _showFiltersDrawer
                              ? Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.sm,
                                  ),
                                  child: _buildFiltersDrawer(
                                    context,
                                    regions: regions,
                                    owners: owners,
                                    safeRegion: safeRegion,
                                    safeOwnerId: safeOwnerId,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'عدد النتائج: ${filtered.length}',
                                style: AppTextStyles.titleSmall.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (effectiveFilters.hasActiveFilters)
                              TextButton.icon(
                                onPressed: _clearFilters,
                                icon: const Icon(Icons.close_rounded, size: 16),
                                label: const Text('مسح الفلاتر'),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (farms.isEmpty)
                          _buildEmptyState(context)
                        else if (filtered.isEmpty)
                          _buildNoResults(context)
                        else
                          _buildList(
                            context,
                            filtered: filtered,
                            farmersById: farmersById,
                            cropsById: cropsById,
                            wide: wide,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCompactSearchBar(
    BuildContext context, {
    required bool hasDropdownFilters,
  }) {
    final bool active = _showFiltersDrawer || hasDropdownFilters;
    return Row(
      children: <Widget>[
        Expanded(
          child: AppSearchField(
            controller: _searchController,
            hintText: 'ابحث باسم المزرعة أو المالك أو المنطقة',
            onChanged: (String value) =>
                _updateFilters(_filters.copyWith(searchQuery: value)),
            onClear: () {
              _searchController.clear();
              _updateFilters(_filters.copyWith(searchQuery: ''));
            },
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Material(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            onTap: () =>
                setState(() => _showFiltersDrawer = !_showFiltersDrawer),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                ),
                boxShadow: AppShadows.sm,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Icon(
                    Icons.tune_rounded,
                    color: active ? AppColors.onPrimary : AppColors.primaryDark,
                  ),
                  if (hasDropdownFilters)
                    const Positioned(
                      top: 9,
                      left: 9,
                      child: CircleAvatar(
                        radius: 4,
                        backgroundColor: AppColors.warning,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersDrawer(
    BuildContext context, {
    required List<String> regions,
    required List<Farmer> owners,
    required String? safeRegion,
    required String? safeOwnerId,
  }) {
    return SoftCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: <Widget>[
              SizedBox(
                width: 220,
                child: _Dropdown<String?>(
                  label: 'المنطقة',
                  value: safeRegion,
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('كل المناطق'),
                    ),
                    for (final String region in regions)
                      DropdownMenuItem<String?>(
                        value: region,
                        child: Text(region),
                      ),
                  ],
                  onChanged: (String? value) =>
                      _updateFilters(_filters.copyWith(region: value)),
                ),
              ),
              SizedBox(
                width: 220,
                child: _Dropdown<FarmStatus?>(
                  label: 'الحالة',
                  value: _filters.status,
                  items: <DropdownMenuItem<FarmStatus?>>[
                    const DropdownMenuItem<FarmStatus?>(
                      value: null,
                      child: Text('كل الحالات'),
                    ),
                    for (final FarmStatus status in FarmStatus.values)
                      DropdownMenuItem<FarmStatus?>(
                        value: status,
                        child: Text(farmStatusLabel(status)),
                      ),
                  ],
                  onChanged: (FarmStatus? value) =>
                      _updateFilters(_filters.copyWith(status: value)),
                ),
              ),
              SizedBox(
                width: 240,
                child: _Dropdown<String?>(
                  label: 'المالك',
                  value: safeOwnerId,
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('كل الملاك'),
                    ),
                    for (final Farmer owner in owners)
                      DropdownMenuItem<String?>(
                        value: owner.id,
                        child: Text(owner.name),
                      ),
                  ],
                  onChanged: (String? value) =>
                      _updateFilters(_filters.copyWith(ownerId: value)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context, {
    required List<Farm> filtered,
    required Map<String, Farmer> farmersById,
    required Map<String, Crop> cropsById,
    required bool wide,
  }) {
    if (wide) {
      return FarmTable(
        farms: filtered,
        ownerNameOf: (Farm farm) => farmOwnerName(farm, farmersById),
        cropsSummaryOf: (Farm farm) => farmCropsSummary(farm, cropsById),
        onFarmTap: _openDetails,
      );
    }

    return Column(
      children: <Widget>[
        for (final Farm farm in filtered)
          FarmCard(
            farm: farm,
            ownerName: farmOwnerName(farm, farmersById),
            cropsSummary: farmCropsSummary(farm, cropsById),
            onTap: () => _openDetails(farm),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const AppEmptyState(
            icon: Icons.agriculture_outlined,
            message: 'لا توجد مزارع مسجلة بعد. أضف أول مزرعة للبدء.',
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'إضافة مزرعة', icon: Icons.add, onPressed: _openAdd),
        ],
      ),
    );
  }

  Widget _buildNoResults(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const AppEmptyState(
            icon: Icons.search_off,
            message: 'لا توجد نتائج مطابقة لبحثك أو الفلاتر المحددة.',
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'مسح الفلاتر',
            icon: Icons.clear,
            variant: AppButtonVariant.outlined,
            onPressed: _clearFilters,
          ),
        ],
      ),
    );
  }
}

class _FarmsKpiStrip extends StatelessWidget {
  const _FarmsKpiStrip({
    required this.totalCount,
    required this.activeCount,
    required this.attentionCount,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  final int totalCount;
  final int activeCount;
  final int attentionCount;
  final FarmStatus? selectedStatus;
  final ValueChanged<FarmStatus?> onSelectStatus;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _KpiFilterPill(
              label: 'الكل',
              count: totalCount,
              icon: Icons.landscape_outlined,
              accent: AppColors.primary,
              selected: selectedStatus == null,
              onTap: () => onSelectStatus(null),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _KpiFilterPill(
              label: 'نشطة',
              count: activeCount,
              icon: Icons.check_circle_outline,
              accent: AppColors.success,
              selected: selectedStatus == FarmStatus.active,
              onTap: () => onSelectStatus(FarmStatus.active),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _KpiFilterPill(
              label: 'تحتاج متابعة',
              count: attentionCount,
              icon: Icons.warning_amber_rounded,
              accent: AppColors.warning,
              selected: selectedStatus == FarmStatus.needsAttention,
              onTap: () => onSelectStatus(FarmStatus.needsAttention),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiFilterPill extends StatelessWidget {
  const _KpiFilterPill({
    required this.label,
    required this.count,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.12) : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected
                  ? accent
                  : AppColors.border.withValues(alpha: AppOpacity.soft),
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected ? null : AppShadows.sm,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 16, color: accent),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: selected ? accent : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                count.toString(),
                style: AppTextStyles.titleMedium.copyWith(
                  color: selected ? accent : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }
}
