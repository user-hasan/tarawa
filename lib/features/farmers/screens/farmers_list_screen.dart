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
import '../../farms/models/farm.dart';
import '../data/farmer_actions.dart';
import '../data/farmer_filters.dart';
import '../models/farmer.dart';
import '../screens/farmer_form_screen.dart';
import '../widgets/farmer_card.dart';
import '../widgets/farmer_table.dart';
import '../widgets/farmers_field_banner.dart';

/// Farmers list screen (TAR-06 / UI #43).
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
  bool _showRegionFilter = false;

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
      final r = farmer.region.trim();
      if (r.isNotEmpty) set.add(r);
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
        final int activeCount = farmers
            .where((Farmer f) => _isActiveFarmer(f, farms))
            .length;
        final int inactiveCount = farmers.length - activeCount;
        final farmsCountById = <String, int>{
          for (final farmer in filtered)
            farmer.id: _farmsCountFor(farmer, farms),
        };

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 900;
            final horizontal = isWide ? AppSpacing.xl : AppSpacing.md;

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
                      children: [
                        FarmersFieldBanner(
                          title: 'المزارعون',
                          subtitle: 'إدارة بيانات المزارعين وحقولهم ومصادر المياه المرتبطة بهم.',
                          countLabel: '${farmers.length} مزارع',
                          actionLabel: 'إضافة مزارع',
                          onAction: _openAdd,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _FarmersKpiStrip(
                          totalCount: farmers.length,
                          activeCount: activeCount,
                          inactiveCount: inactiveCount,
                          selectedStatus: _filters.status,
                          onSelectStatus: (FarmerStatusFilter status) {
                            setState(() {
                              _filters = _filters.copyWith(status: status);
                            });
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildCompactSearchBar(context),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: _showRegionFilter
                              ? Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.sm,
                                  ),
                                  child: _buildRegionFilterDrawer(
                                    context,
                                    regions,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildResultsBar(context, filtered.length),
                        const SizedBox(height: AppSpacing.sm),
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
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCompactSearchBar(BuildContext context) {
    final bool hasRegion = _filters.region != null;
    return Row(
      children: <Widget>[
        Expanded(
          child: AppSearchField(
            controller: _searchController,
            hintText: 'ابحث بالاسم أو الهاتف أو المنطقة',
            onChanged: (value) =>
                setState(() => _filters = _filters.copyWith(query: value)),
            onClear: () =>
                setState(() => _filters = _filters.copyWith(query: '')),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Material(
          color: (_showRegionFilter || hasRegion)
              ? AppColors.primary
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            onTap: () => setState(() => _showRegionFilter = !_showRegionFilter),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: (_showRegionFilter || hasRegion)
                      ? AppColors.primary
                      : AppColors.border,
                ),
                boxShadow: AppShadows.sm,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Icon(
                    Icons.tune_rounded,
                    color: (_showRegionFilter || hasRegion)
                        ? AppColors.onPrimary
                        : AppColors.primaryDark,
                  ),
                  if (hasRegion)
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

  Widget _buildRegionFilterDrawer(BuildContext context, List<String> regions) {
    return SoftCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: regions.contains(_filters.region)
                  ? _filters.region
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'المنطقة',
                hintText: 'كل المناطق',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              items: <DropdownMenuItem<String>>[
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('كل المناطق'),
                ),
                for (final String region in regions)
                  DropdownMenuItem<String>(value: region, child: Text(region)),
              ],
              onChanged: (String? value) {
                setState(() {
                  _filters = value == null
                      ? _filters.copyWith(clearRegion: true)
                      : _filters.copyWith(region: value);
                });
              },
            ),
          ),
          if (_filters.hasActiveFilters) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            TextButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('إعادة تعيين'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultsBar(BuildContext context, int count) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'عدد النتائج: $count',
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (_filters.hasActiveFilters)
          TextButton.icon(
            onPressed: _resetFilters,
            icon: const Icon(Icons.close_rounded, size: 16),
            label: const Text('مسح الفلاتر'),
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

class _FarmersKpiStrip extends StatelessWidget {
  const _FarmersKpiStrip({
    required this.totalCount,
    required this.activeCount,
    required this.inactiveCount,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  final int totalCount;
  final int activeCount;
  final int inactiveCount;
  final FarmerStatusFilter selectedStatus;
  final ValueChanged<FarmerStatusFilter> onSelectStatus;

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
              icon: Icons.groups_outlined,
              accent: AppColors.primary,
              selected: selectedStatus == FarmerStatusFilter.all,
              onTap: () => onSelectStatus(FarmerStatusFilter.all),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _KpiFilterPill(
              label: 'نشطون',
              count: activeCount,
              icon: Icons.verified_user_outlined,
              accent: AppColors.success,
              selected: selectedStatus == FarmerStatusFilter.active,
              onTap: () => onSelectStatus(FarmerStatusFilter.active),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _KpiFilterPill(
              label: 'غير نشطين',
              count: inactiveCount,
              icon: Icons.person_off_outlined,
              accent: AppColors.warning,
              selected: selectedStatus == FarmerStatusFilter.inactive,
              onTap: () => onSelectStatus(FarmerStatusFilter.inactive),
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
