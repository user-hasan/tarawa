import '../../crops/models/crop.dart';
import '../../farmers/models/farmer.dart';
import '../models/farm.dart';

/// Filter state for the farms list (TAR-09).
class FarmFilters {
  const FarmFilters({
    this.searchQuery = '',
    this.region,
    this.status,
    this.ownerId,
  });

  final String searchQuery;
  final String? region;
  final FarmStatus? status;
  final String? ownerId;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      region != null ||
      status != null ||
      ownerId != null;

  FarmFilters copyWith({
    String? searchQuery,
    Object? region = _sentinel,
    Object? status = _sentinel,
    Object? ownerId = _sentinel,
  }) {
    return FarmFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      region: identical(region, _sentinel) ? this.region : region as String?,
      status: identical(status, _sentinel)
          ? this.status
          : status as FarmStatus?,
      ownerId: identical(ownerId, _sentinel)
          ? this.ownerId
          : ownerId as String?,
    );
  }

  static const Object _sentinel = Object();
}

/// Arabic label for farm status.
String farmStatusLabel(FarmStatus status) {
  switch (status) {
    case FarmStatus.active:
      return 'نشطة';
    case FarmStatus.inactive:
      return 'غير نشطة';
    case FarmStatus.needsAttention:
      return 'تحتاج متابعة';
  }
}

/// Returns distinct non-empty regions sorted alphabetically.
List<String> farmRegions(List<Farm> farms) {
  final Set<String> values = <String>{};
  for (final Farm farm in farms) {
    final String v = farm.region.trim();
    if (v.isNotEmpty) values.add(v);
  }
  final List<String> list = values.toList()..sort();
  return list;
}

/// Returns owners that actually own at least one farm, sorted by name.
List<Farmer> farmOwners(List<Farm> farms, List<Farmer> farmers) {
  final Set<String> ownerIds = farms.map((Farm f) => f.ownerId).toSet();
  final List<Farmer> result = <Farmer>[
    for (final Farmer farmer in farmers)
      if (ownerIds.contains(farmer.id)) farmer,
  ];
  result.sort((Farmer a, Farmer b) => a.name.compareTo(b.name));
  return result;
}

/// Resolves owner display name; falls back to ownerId when missing.
String farmOwnerName(Farm farm, Map<String, Farmer> farmersById) {
  return farmersById[farm.ownerId]?.name ?? farm.ownerId;
}

/// Builds a short crops summary for a farm.
String farmCropsSummary(Farm farm, Map<String, Crop> cropsById) {
  final List<String> names = <String>[];
  for (final String cropId in farm.cropIds) {
    final Crop? crop = cropsById[cropId];
    if (crop != null) {
      names.add(crop.name);
    }
  }
  if (names.isEmpty) {
    return 'لا توجد محاصيل';
  }
  if (names.length <= 2) {
    return names.join('، ');
  }
  return '${names[0]}، ${names[1]} +${names.length - 2}';
}

/// Applies search + filters. [farmersById] is used for owner-name search.
List<Farm> applyFarmFilters(
  List<Farm> farms,
  FarmFilters filters, {
  required Map<String, Farmer> farmersById,
}) {
  final String q = filters.searchQuery.trim().toLowerCase();
  return farms.where((Farm farm) {
    if (filters.region != null && farm.region != filters.region) {
      return false;
    }
    if (filters.status != null && farm.status != filters.status) {
      return false;
    }
    if (filters.ownerId != null && farm.ownerId != filters.ownerId) {
      return false;
    }
    if (q.isNotEmpty) {
      final String ownerName = farmOwnerName(farm, farmersById).toLowerCase();
      final bool matches =
          farm.name.toLowerCase().contains(q) ||
          farm.region.toLowerCase().contains(q) ||
          ownerName.toLowerCase().contains(q);
      if (!matches) return false;
    }
    return true;
  }).toList();
}
