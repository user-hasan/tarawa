import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/state/app_scope.dart';
import '../../crops/models/crop.dart';
import '../../farmers/models/farmer.dart';
import '../data/farm_filters.dart';
import '../models/farm.dart';
import '../widgets/farm_card.dart';
import '../widgets/farm_table.dart';

/// Farms list with search and filters (TAR-09).
class FarmsListScreen extends StatefulWidget {
  const FarmsListScreen({super.key});

  @override
  State<FarmsListScreen> createState() => _FarmsListScreenState();
}

class _FarmsListScreenState extends State<FarmsListScreen> {
  FarmFilters _filters = const FarmFilters();
  late final TextEditingController _searchController;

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
    // TAR-10 will provide the real form; route is recognized by router (placeholder for now).
    Navigator.of(context).pushNamed('${AppRouteNames.farms}/new');
  }

  void _openDetails(Farm farm) {
    // TAR-11 will provide the real details screen; route is recognized by router.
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

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double horizontal = constraints.maxWidth >= 900
                ? AppSpacing.xl
                : AppSpacing.md;
            final bool wide = constraints.maxWidth >= 900;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.lg,
                horizontal,
                AppSpacing.xl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHeader(
                        context,
                        total: farms.length,
                        shown: filtered.length,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _buildFilters(
                        context,
                        regions: regions,
                        owners: owners,
                        safeRegion: safeRegion,
                        safeOwnerId: safeOwnerId,
                      ),
                      const SizedBox(height: AppSpacing.md),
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
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required int total,
    required int shown,
  }) {
    final ThemeData theme = Theme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 700;
        final Widget titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'المزارع',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _filters.hasActiveFilters
                  ? 'عرض $shown من أصل $total مزرعة'
                  : 'إدارة ومتابعة المزارع المسجلة ($total)',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
        final Widget addButton = AppButton(
          label: 'إضافة مزرعة',
          icon: Icons.add,
          onPressed: _openAdd,
        );
        if (!wide) {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: titleBlock),
            const SizedBox(width: AppSpacing.md),
            addButton,
          ],
        );
      },
    );
  }

  Widget _buildFilters(
    BuildContext context, {
    required List<String> regions,
    required List<Farmer> owners,
    required String? safeRegion,
    required String? safeOwnerId,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: _searchController,
            label: 'بحث',
            hint: 'ابحث باسم المزرعة أو المالك أو المنطقة',
            prefixIcon: Icons.search,
            onChanged: (String value) =>
                _updateFilters(_filters.copyWith(searchQuery: value)),
          ),
          const SizedBox(height: AppSpacing.md),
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
              if (_filters.hasActiveFilters)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AppButton(
                    label: 'مسح الفلاتر',
                    icon: Icons.clear,
                    variant: AppButtonVariant.outlined,
                    onPressed: _clearFilters,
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
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: FarmCard(
              farm: farm,
              ownerName: farmOwnerName(farm, farmersById),
              cropsSummary: farmCropsSummary(farm, cropsById),
              onTap: () => _openDetails(farm),
            ),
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
      decoration: InputDecoration(labelText: label),
      items: items,
      onChanged: onChanged,
    );
  }
}
