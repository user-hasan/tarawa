import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/state/app_scope.dart';
import '../../farms/models/farm.dart';
import '../data/farmer_actions.dart';
import '../models/farmer.dart';
import '../widgets/farmer_farm_list.dart';
import '../widgets/farmer_summary_header.dart';
import 'farmer_form_screen.dart';

/// Farmer details page (TAR-08).
///
/// Route-agnostic: pass [farmerId] directly. When the Lead wires
/// `/farmers/:id` in the router, the same widget can be built from the route.
class FarmerDetailsScreen extends StatefulWidget {
  const FarmerDetailsScreen({super.key, required this.farmerId});

  final String farmerId;

  @override
  State<FarmerDetailsScreen> createState() => _FarmerDetailsScreenState();
}

class _FarmerDetailsScreenState extends State<FarmerDetailsScreen> {
  Farmer? _findFarmer(List<Farmer> farmers) {
    for (final Farmer farmer in farmers) {
      if (farmer.id == widget.farmerId) {
        return farmer;
      }
    }
    return null;
  }

  List<Farm> _linkedFarms(List<Farm> farms) {
    final List<Farm> result = <Farm>[];
    for (final Farm farm in farms) {
      if (farm.ownerId == widget.farmerId) {
        result.add(farm);
      }
    }
    result.sort((Farm a, Farm b) => a.name.compareTo(b.name));
    return result;
  }

  Future<void> _openEdit(Farmer farmer) async {
    final FarmerFormResult? result = await Navigator.of(context)
        .push<FarmerFormResult>(
          MaterialPageRoute<FarmerFormResult>(
            builder: (BuildContext context) =>
                FarmerFormScreen(farmerId: farmer.id),
          ),
        );
    if (!mounted || result == null) {
      return;
    }
    if (result == FarmerFormResult.saved) {
      _showMessage('تم تحديث بيانات المزارع بنجاح');
    } else if (result == FarmerFormResult.deleted) {
      // The form deleted the farmer; leave details (it will show not-found).
      _showMessage('تم حذف المزارع بنجاح');
    }
  }

  Future<void> _delete(Farmer farmer) async {
    final store = AppScope.of(context);
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
      context,
    );
    final bool deleted = await confirmAndDeleteFarmer(context, store, farmer);
    if (!mounted || !deleted) {
      return;
    }
    messenger?.showSnackBar(
      const SnackBar(content: Text('تم حذف المزارع بنجاح')),
    );
    Navigator.of(context).maybePop();
  }

  void _openFarm(Farm farm) {
    Navigator.of(context).pushNamed('${AppRouteNames.farms}/${farm.id}');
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
        final Farmer? farmer = _findFarmer(store.farmerList);
        final List<Farm> farms = _linkedFarms(store.farmList);
        final String title = farmer?.name ?? 'تفاصيل المزارع';

        return Scaffold(
          appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
          body: SafeArea(
            child: farmer == null
                ? _buildNotFound(context)
                : LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final double horizontal = constraints.maxWidth >= 900
                              ? AppSpacing.xl
                              : AppSpacing.md;
                          return SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              horizontal,
                              AppSpacing.lg,
                              horizontal,
                              AppSpacing.xl,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1100,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    FarmerSummaryHeader(
                                      farmer: farmer,
                                      isActive: farms.isNotEmpty,
                                      farmsCount: farms.length,
                                      onEdit: () => _openEdit(farmer),
                                      onDelete: () => _delete(farmer),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    FarmerFarmList(
                                      farms: farms,
                                      onFarmTap: _openFarm,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                  ),
          ),
        );
      },
    );
  }

  Widget _buildNotFound(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_off_outlined,
                    size: 38,
                    color: colors.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'المزارع غير موجود',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'ربما تم حذف هذا المزارع أو أن الرابط غير صحيح.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'العودة للقائمة',
                  icon: Icons.arrow_back,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
