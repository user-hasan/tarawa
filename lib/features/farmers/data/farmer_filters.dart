/// Farmer list filter options for TAR-06.
///
/// Note: Farmer model (TAR-03) has no status field. "Status" here is derived
/// from farm ownership for UI filtering only (has farms = active, none = inactive)
/// until the lead confirms the official contract.
enum FarmerStatusFilter { all, active, inactive }

extension FarmerStatusFilterX on FarmerStatusFilter {
  String get label {
    switch (this) {
      case FarmerStatusFilter.all:
        return 'الكل';
      case FarmerStatusFilter.active:
        return 'نشط';
      case FarmerStatusFilter.inactive:
        return 'غير نشط';
    }
  }
}

class FarmerFilters {
  const FarmerFilters({
    this.query = '',
    this.region,
    this.status = FarmerStatusFilter.all,
  });

  final String query;
  final String? region;
  final FarmerStatusFilter status;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      region != null ||
      status != FarmerStatusFilter.all;

  FarmerFilters copyWith({
    String? query,
    String? region,
    bool clearRegion = false,
    FarmerStatusFilter? status,
  }) {
    return FarmerFilters(
      query: query ?? this.query,
      region: clearRegion ? null : (region ?? this.region),
      status: status ?? this.status,
    );
  }

  static const FarmerFilters initial = FarmerFilters();
}
