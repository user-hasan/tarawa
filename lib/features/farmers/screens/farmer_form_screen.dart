import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../shared/state/app_scope.dart';
import '../data/farmer_actions.dart';
import '../models/farmer.dart';
import '../models/farmer_form_data.dart';
import '../widgets/farmer_form.dart';

/// Outcome returned to the caller so it can show the matching SnackBar.
enum FarmerFormResult { saved, deleted }

/// Create/edit farmer screen (TAR-07).
///
/// The screen is route-agnostic: pass [farmerId] to edit, omit it to add.
/// Today it is pushed with a [MaterialPageRoute]; when the Lead extends the
/// router with `/farmers/new` and `/farmers/:id/edit`, the same widget can be
/// built from those routes without changes.
class FarmerFormScreen extends StatefulWidget {
  const FarmerFormScreen({super.key, this.farmerId});

  /// `null` creates a new farmer; otherwise edits the farmer with this id.
  final String? farmerId;

  @override
  State<FarmerFormScreen> createState() => _FarmerFormScreenState();
}

class _FarmerFormScreenState extends State<FarmerFormScreen> {
  bool _saving = false;
  String? _errorMessage;

  bool get _isEditing => widget.farmerId != null;

  Farmer? _findFarmer(List<Farmer> farmers) {
    for (final Farmer farmer in farmers) {
      if (farmer.id == widget.farmerId) {
        return farmer;
      }
    }
    return null;
  }

  /// Produces `farmer-009`-style ids without depending on list length, so
  /// deleting a record can never cause a duplicate id.
  String _nextFarmerId(List<Farmer> farmers) {
    int highest = 0;
    for (final Farmer farmer in farmers) {
      final int? value = int.tryParse(farmer.id.replaceFirst('farmer-', ''));
      if (value != null && value > highest) {
        highest = value;
      }
    }
    return 'farmer-${(highest + 1).toString().padLeft(3, '0')}';
  }

  Future<void> _save(FarmerFormData data) async {
    final store = AppScope.of(context);
    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        final Farmer? existing = _findFarmer(store.farmerList);
        if (existing == null) {
          throw StateError('Farmer ${widget.farmerId} no longer exists');
        }
        await store.updateFarmer(
          data.toFarmer(id: existing.id, joinedAt: existing.joinedAt),
        );
      } else {
        await store.addFarmer(
          data.toFarmer(
            id: _nextFarmerId(store.farmerList),
            joinedAt: DateTime.now(),
          ),
        );
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(FarmerFormResult.saved);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _errorMessage = 'تعذّر حفظ البيانات. تحقق من الحقول وحاول مرة أخرى.';
      });
    }
  }

  Future<void> _delete(Farmer farmer) async {
    final store = AppScope.of(context);

    // No spinner while the confirmation dialog is open: an indeterminate
    // progress indicator never settles and the user is still deciding.
    final bool deleted = await confirmAndDeleteFarmer(context, store, farmer);
    if (!mounted || !deleted) {
      return;
    }
    Navigator.of(context).pop(FarmerFormResult.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final Farmer? farmer = _isEditing ? _findFarmer(store.farmerList) : null;
    final bool missing = _isEditing && farmer == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل بيانات المزارع' : 'إضافة مزارع'),
      ),
      body: SafeArea(
        child: missing
            ? _buildNotFound(context)
            : LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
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
                        constraints: const BoxConstraints(maxWidth: 840),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: FarmerForm(
                                initialData: farmer == null
                                    ? const FarmerFormData(
                                        name: '',
                                        phone: '',
                                        email: '',
                                        region: '',
                                      )
                                    : FarmerFormData.fromFarmer(farmer),
                                isSaving: _saving,
                                onSubmit: _save,
                                onCancel: () =>
                                    Navigator.of(context).maybePop(),
                                deleteAction: farmer == null
                                    ? null
                                    : AppButton(
                                        label: 'حذف',
                                        icon: Icons.delete_outline,
                                        variant: AppButtonVariant.danger,
                                        onPressed: _saving
                                            ? null
                                            : () => _delete(farmer),
                                      ),
                              ),
                            ),
                            if (_errorMessage != null) ...<Widget>[
                              const SizedBox(height: AppSpacing.md),
                              _buildErrorBanner(context, _errorMessage!),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.error_outline, color: AppColors.danger),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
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
                  label: 'العودة',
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
