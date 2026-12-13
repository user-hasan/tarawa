import '../../farms/models/farm.dart';
import '../../water_sources/models/water_source.dart';
import '../models/crop.dart';

/// Resolved crop row pairing a [Crop] with its verified [Farm] and optional
/// [WaterSource].
///
/// Centralizing this join prevents individual cards and tables from duplicating
/// repository lookups and guarantees that orphaned crops (whose `farmId` does
/// not exist in the farm store) are filtered out before display.
class CropListItem {
  const CropListItem({
    required this.crop,
    required this.farm,
    this.waterSource,
  });

  final Crop crop;
  final Farm farm;
  final WaterSource? waterSource;
}

/// Local screen filter criteria for the crops list.
///
/// Kept local to the feature screen rather than inside `AppStore`, so filter
/// selections stay isolated to the UI view.
class CropFilterCriteria {
  const CropFilterCriteria({
    this.searchQuery = '',
    this.selectedType,
    this.selectedStatus,
    this.selectedFarmId,
  });

  static const CropFilterCriteria empty = CropFilterCriteria();

  final String searchQuery;
  final String? selectedType;
  final CropStatus? selectedStatus;
  final String? selectedFarmId;

  /// Number of discrete filter facets (type, status, farm) currently active.
  int get activeFilterCount {
    int count = 0;
    if (selectedType != null) {
      count++;
    }
    if (selectedStatus != null) {
      count++;
    }
    if (selectedFarmId != null) {
      count++;
    }
    return count;
  }

  /// Whether any search text or filter facet is currently applied.
  bool get hasAnyFilter =>
      searchQuery.trim().isNotEmpty || activeFilterCount > 0;

  CropFilterCriteria copyWith({
    String? searchQuery,
    String? selectedType,
    bool clearType = false,
    CropStatus? selectedStatus,
    bool clearStatus = false,
    String? selectedFarmId,
    bool clearFarm = false,
  }) {
    return CropFilterCriteria(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedStatus: clearStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      selectedFarmId: clearFarm
          ? null
          : (selectedFarmId ?? this.selectedFarmId),
    );
  }
}

/// Pure filtering, resolution and sorting logic for the crops list (TAR-12).
///
/// This data-layer utility deliberately imports no Flutter widgets so it can be
/// unit-tested directly without pumping a widget tree.
abstract final class CropFilters {
  /// Resolves crops against existing [farms] and [waterSources], dropping any
  /// crop whose linked farm does not exist, and sorts the result by crop name.
  static List<CropListItem> resolveValidItems({
    required List<Crop> crops,
    required List<Farm> farms,
    required List<WaterSource> waterSources,
  }) {
    final Map<String, Farm> farmsById = <String, Farm>{
      for (final Farm farm in farms) farm.id: farm,
    };
    final Map<String, WaterSource> sourcesById = <String, WaterSource>{
      for (final WaterSource source in waterSources) source.id: source,
    };

    final List<CropListItem> items = <CropListItem>[];
    for (final Crop crop in crops) {
      final Farm? farm = farmsById[crop.farmId];
      if (farm == null) {
        // Issue #12 requirement: never display a crop linked to a missing farm.
        continue;
      }
      final WaterSource? source = crop.waterSourceId == null
          ? null
          : sourcesById[crop.waterSourceId];
      items.add(CropListItem(crop: crop, farm: farm, waterSource: source));
    }

    items.sort(
      (CropListItem a, CropListItem b) => a.crop.name.compareTo(b.crop.name),
    );
    return items;
  }

  /// Unique sorted crop types present in [items].
  static List<String> availableTypes(List<CropListItem> items) {
    final Set<String> types = <String>{
      for (final CropListItem item in items)
        if (item.crop.type.trim().isNotEmpty) item.crop.type.trim(),
    };
    final List<String> sorted = types.toList()..sort();
    return sorted;
  }

  /// Unique sorted farms from [farms] for the farm filter selector.
  static List<Farm> availableFarms(List<Farm> farms) {
    final List<Farm> sorted = List<Farm>.of(farms)
      ..sort((Farm a, Farm b) => a.name.compareTo(b.name));
    return sorted;
  }

  /// Applies search (crop name, farm name, crop type) and facet filters with
  /// AND logic.
  static List<CropListItem> apply(
    List<CropListItem> items,
    CropFilterCriteria criteria,
  ) {
    final String normalizedQuery = criteria.searchQuery.trim().toLowerCase();

    return items
        .where((CropListItem item) {
          if (criteria.selectedType != null &&
              item.crop.type != criteria.selectedType) {
            return false;
          }
          if (criteria.selectedStatus != null &&
              item.crop.status != criteria.selectedStatus) {
            return false;
          }
          if (criteria.selectedFarmId != null &&
              item.crop.farmId != criteria.selectedFarmId) {
            return false;
          }
          if (normalizedQuery.isNotEmpty) {
            final bool matchesName = item.crop.name.toLowerCase().contains(
              normalizedQuery,
            );
            final bool matchesFarm = item.farm.name.toLowerCase().contains(
              normalizedQuery,
            );
            final bool matchesType = item.crop.type.toLowerCase().contains(
              normalizedQuery,
            );
            if (!matchesName && !matchesFarm && !matchesType) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  /// Counts items per [CropStatus] for summary KPI cards.
  static Map<CropStatus, int> countByStatus(List<CropListItem> items) {
    final Map<CropStatus, int> counts = <CropStatus, int>{
      for (final CropStatus status in CropStatus.values) status: 0,
    };
    for (final CropListItem item in items) {
      counts[item.crop.status] = (counts[item.crop.status] ?? 0) + 1;
    }
    return counts;
  }
}
