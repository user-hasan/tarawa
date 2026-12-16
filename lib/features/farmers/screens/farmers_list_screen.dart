import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/state/app_scope.dart';
import '../../farms/models/farm.dart';
import '../data/farmer_actions.dart';
import '../data/farmer_filters.dart';
import '../models/farmer.dart';
import '../screens/farmer_form_screen.dart';
import '../widgets/farmer_card.dart';
import '../widgets/farmer_table.dart';

/// Farmers list screen (TAR-06).
///
/// Reads data from AppStore only. Rendered inside AppShell by the router.
class FarmersListScreen extends StatefulWidget {
  const FarmersListScreen({super.key});

  @override
  State<FarmersListScreen> createState() => _FarmersListScreenState();
}

class _FarmersListScreenState extends State<FarmersListScreen> {
  final TextEditingController _searchController = TextEditingController();
  FarmerFilters _filters = FarmerFilters.initial;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _filters = FarmerFilters.initial;
    });
  }

  bool _isActiveFarmer(Farmer farmer, List<Farm> farms) {
    return farms.any((farm) => farm.ownerId == farmer.id);
  }

  int _farmsCountFor(Farmer farmer, List<Farm> farms) {
    var count = 0;
    for (final farm in farms) {
      if (farm.ownerId == farmer.id) count++;
    }
    return count;
  }

  List<Farmer> _applyFilters(List<Farmer> farmers, List<Farm> farms) {
    final query = _filters.query.trim().toLowerCase();
    final filtered = farmers.where((farmer) {
      final name = farmer.name.toLowerCase();
      final phone = farmer.phone.toLowerCase();
      final region = farmer.region.toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          name.contains(query) ||
          phone.contains(query) ||
          region.contains(query);

      final isActive = _isActiveFarmer(farmer, farms);
      final matchesStatus = switch (_filters.status) {
        FarmerStatusFilter.all => true,
        FarmerStatusFilter.active => isActive,
        FarmerStatusFilter.inactive => !isActive,
      };

      final matchesRegion =
          _filters.region == null || farmer.region == _filters.region;
      return matchesSearch && matchesStatus && matchesRegion;
    }).toList();

    filtered.sort((a, b) => a.name.compareTo(b.name));
    return filtered;
  }

  List<String> _regions(List<Farmer> farmers) {
    final set = <String>{};
    for (final farmer in farmers) {
      final region = farmer.region.trim();
      if (region.isNotEmpty) set.add(region);
    }
    final list = set.toList()..sort();
    return list;
  }

  void _openDetails(Farmer farmer) {
    Navigator.of(context).pushNamed('${AppRouteNames.farmers}/${farmer.id}');
  }

  Future<void> _openAdd() => _openForm();

  Future<void> _openEdit(Farmer farmer) => _openForm(farmerId: farmer.id);

  /// Opens the shared create/edit form (TAR-07).
  ///
  /// `/farmers/new` and `/farmers/:id/edit` are not in the TAR-02 router yet,
  /// so the route-agnostic [FarmerFormScreen] is pushed directly. When the
  /// Lead adds the routes, this method can be deleted without touching the
  /// screen itself.
  Future<void> _openForm({String? farmerId}) async {
    final FarmerFormResult? result = await Navigator.of(context)
        .push<FarmerFormResult>(
          MaterialPageRoute<FarmerFormResult>(
            builder: (BuildContext context) =>
                FarmerFormScreen(farmerId: farmerId),
          ),
        );

    if (!mounted || result == null) {
      return;
    }

    switch (result) {
      case FarmerFormResult.saved:
        _showMessage(
          farmerId == null
              ? 'تمت إضافة المزارع بنجاح'
              : 'تم تحديث بيانات المزارع بنجاح',
        );
      case FarmerFormResult.deleted:
        _showMessage('تم حذف المزارع بنجاح');
    }
  }

  Future<void> _deleteFarmer(Farmer farmer) async {
    final store = AppScope.of(context);
    final bool deleted = await confirmAndDeleteFarmer(context, store, farmer);
    if (!mounted || !deleted) {
      return;
    }
    _showMessage('تم حذف «${farmer.name}»');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final farmers = store.farmerList;
        final farms = store.farmList;
        final regions = _regions(farmers);
        final filtered = _applyFilters(farmers, farms);
        final farmsCountById = <String, int>{
          for (final farmer in filtered)
            farmer.id: _farmsCountFor(farmer, farms),
        };

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 900;
            final horizontal = isWide ? AppSpacing.xl : AppSpacing.md;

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
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: AppSpacing.lg),
                      _buildSearchAndActions(context),
                      const SizedBox(height: AppSpacing.sm),
                      _buildFilters(context, regions),
                      const SizedBox(height: AppSpacing.lg),
                      _buildResultsBar(context, filtered.length),
                      const SizedBox(height: AppSpacing.md),
                      if (farmers.isEmpty)
                        _buildStateCard(
                          context,
                          icon: Icons.people_outline,
                          title: 'لا يوجد مزارعون بعد',
                          message: 'ابدأ بإضافة أول مزارع لعرض القائمة هنا.',
                          actionLabel: 'إضافة مزارع',
                          onAction: _openAdd,
                        )
                      else if (filtered.isEmpty)
                        _buildStateCard(
                          context,
                          icon: Icons.search_off,
                          title: 'لا توجد نتائج',
                          message:
                              'جرّب تعديل البحث أو الفلاتر ثم أعد المحاولة.',
                          actionLabel: 'إعادة تعيين',
                          onAction: _resetFilters,
                        )
                      else if (isWide)
                        FarmerTable(
                          farmers: filtered,
                          farmsCountByFarmerId: farmsCountById,
                          onSelect: _openDetails,
                          onEdit: _openEdit,
                          onDelete: _deleteFarmer,
                        )
                      else
                        Column(
                          children: [
                            for (final farmer in filtered)
                              FarmerCard(
                                farmer: farmer,
                                farmsCount: farmsCountById[farmer.id] ?? 0,
                                isActive: _isActiveFarmer(farmer, farms),
                                onTap: () => _openDetails(farmer),
                                onEdit: () => _openEdit(farmer),
                                onDelete: () => _deleteFarmer(farmer),
                              ),
                          ],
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

  Widget _buildHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Widget identity = Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.agriculture_outlined,
            color: colors.primary,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'إدارة المزارعين',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'عرض وبحث وتصفية بيانات المزارعين',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: identity),
              const SizedBox(width: AppSpacing.md),
              AppButton(
                label: 'إضافة مزارع',
                icon: Icons.person_add_alt_1,
                onPressed: _openAdd,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            identity,
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'إضافة مزارع',
              icon: Icons.person_add_alt_1,
              expand: true,
              onPressed: _openAdd,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchAndActions(BuildContext context) {
    return AppSearchField(
      controller: _searchController,
      hintText: 'ابحث بالاسم أو الهاتف أو المنطقة',
      onChanged: (value) =>
          setState(() => _filters = _filters.copyWith(query: value)),
      onClear: () => setState(() => _filters = _filters.copyWith(query: '')),
    );
  }

  Widget _buildFilters(BuildContext context, List<String> regions) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تصفية النتائج',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<String>(
                  initialValue: regions.contains(_filters.region)
                      ? _filters.region
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'المنطقة',
                    hintText: 'كل المناطق',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('كل المناطق'),
                    ),
                    for (final region in regions)
                      DropdownMenuItem<String>(
                        value: region,
                        child: Text(region),
                      ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filters = value == null
                          ? _filters.copyWith(clearRegion: true)
                          : _filters.copyWith(region: value);
                    });
                  },
                ),
              ),
              SizedBox(
                width: 320,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الحالة',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final status in FarmerStatusFilter.values)
                          ChoiceChip(
                            label: Text(status.label),
                            selected: _filters.status == status,
                            onSelected: (_) => setState(
                              () =>
                                  _filters = _filters.copyWith(status: status),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _filters.hasActiveFilters ? _resetFilters : null,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة تعيين'),
              ),
            ],
          ),
          if (_filters.hasActiveFilters) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'الفلاتر مفعّلة',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.primary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultsBar(BuildContext context, int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'عدد النتائج: $count',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildStateCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: colors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: actionLabel,
            icon: Icons.add,
            onPressed: onAction,
            variant: AppButtonVariant.outlined,
          ),
        ],
      ),
    );
  }
}
