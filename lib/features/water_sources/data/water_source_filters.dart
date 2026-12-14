import '../../farms/models/farm.dart';
import '../../water_tests/models/water_test.dart';
import '../models/water_source.dart';

/// Resolved water-source row pairing a [WaterSource] with its optional linked
/// [Farm] and its latest known test date.
///
/// The join is centralized here so cards and tables never duplicate repository
/// lookups. Unlike crops, a source with a missing or unset `farmId` is still
/// displayed (with `farm == null`) because water sources can exist without a
/// linked farm.
class WaterSourceListItem {
  const WaterSourceListItem({
    required this.source,
    this.farm,
    this.latestTestAt,
    this.waterTestCount = 0,
  });

  final WaterSource source;
  final Farm? farm;

  /// Latest known test date for this source, resolved from the source's own
  /// `lastTestAt` and any linked [WaterTest] records.
  final DateTime? latestTestAt;

  /// Number of linked water tests used to resolve [latestTestAt].
  final int waterTestCount;

  /// Whether the source has ever been tested.
  bool get hasTest => latestTestAt != null;
}

/// Local screen filter criteria for the water sources list.
///
/// Kept local to the feature screen rather than inside `AppStore`, so filter
/// selections stay isolated to the UI view.
class WaterSourceFilterCriteria {
  const WaterSourceFilterCriteria({
    this.searchQuery = '',
    this.selectedType,
    this.selectedStatus,
    this.selectedRegion,
  });

  static const WaterSourceFilterCriteria empty = WaterSourceFilterCriteria();

  final String searchQuery;
  final String? selectedType;
  final WaterSourceStatus? selectedStatus;
  final String? selectedRegion;

  /// Number of discrete filter facets (type, status, region) currently active.
  int get activeFilterCount {
    int count = 0;
    if (selectedType != null) {
      count++;
    }
    if (selectedStatus != null) {
      count++;
    }
    if (selectedRegion != null) {
      count++;
    }
    return count;
  }

  /// Whether any search text or filter facet is currently applied.
  bool get hasAnyFilter =>
      searchQuery.trim().isNotEmpty || activeFilterCount > 0;

  WaterSourceFilterCriteria copyWith({
    String? searchQuery,
    String? selectedType,
    bool clearType = false,
    WaterSourceStatus? selectedStatus,
    bool clearStatus = false,
    String? selectedRegion,
    bool clearRegion = false,
  }) {
    return WaterSourceFilterCriteria(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedStatus: clearStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      selectedRegion: clearRegion
          ? null
          : (selectedRegion ?? this.selectedRegion),
    );
  }
}

/// Pure filtering, resolution and sorting logic for the water sources list
/// (TAR-15).
///
/// This data-layer utility deliberately imports no Flutter widgets so it can
/// be unit-tested directly without pumping a widget tree.
abstract final class WaterSourceFilters {
  /// Resolves sources against existing [farms] and [waterTests], and sorts the
  /// result by source name.
  ///
  /// The effective last-test date is whichever is latest of the source's
  /// stored `lastTestAt` and the dates of linked [waterTests]. A source with
  /// neither is treated as "not tested yet".
  static List<WaterSourceListItem> resolveItems({
    required List<WaterSource> sources,
    required List<Farm> farms,
    List<WaterTest> waterTests = const <WaterTest>[],
  }) {
    final Map<String, Farm> farmsById = <String, Farm>{
      for (final Farm farm in farms) farm.id: farm,
    };

    final Map<String, DateTime> latestTestBySource = <String, DateTime>{};
    final Map<String, int> testCountBySource = <String, int>{};
    for (final WaterTest test in waterTests) {
      testCountBySource[test.sourceId] =
          (testCountBySource[test.sourceId] ?? 0) + 1;
      final DateTime? existing = latestTestBySource[test.sourceId];
      if (existing == null || test.date.isAfter(existing)) {
        latestTestBySource[test.sourceId] = test.date;
      }
    }

    final List<WaterSourceListItem> items = <WaterSourceListItem>[];
    for (final WaterSource source in sources) {
      final DateTime? sourceDate = source.lastTestAt;
      final DateTime? testDate = latestTestBySource[source.id];
      final DateTime? latestTestAt;
      if (sourceDate == null) {
        latestTestAt = testDate;
      } else if (testDate == null || !testDate.isAfter(sourceDate)) {
        latestTestAt = sourceDate;
      } else {
        latestTestAt = testDate;
      }

      items.add(
        WaterSourceListItem(
          source: source,
          farm: source.farmId == null ? null : farmsById[source.farmId],
          latestTestAt: latestTestAt,
          waterTestCount: testCountBySource[source.id] ?? 0,
        ),
      );
    }

    items.sort(
      (WaterSourceListItem a, WaterSourceListItem b) =>
          a.source.name.compareTo(b.source.name),
    );
    return items;
  }

  /// Unique sorted source types present in [items].
  static List<String> availableTypes(List<WaterSourceListItem> items) {
    final Set<String> types = <String>{
      for (final WaterSourceListItem item in items)
        if (item.source.type.trim().isNotEmpty) item.source.type.trim(),
    };
    final List<String> sorted = types.toList()..sort();
    return sorted;
  }

  /// Unique sorted regions present in [items].
  static List<String> availableRegions(List<WaterSourceListItem> items) {
    final Set<String> regions = <String>{
      for (final WaterSourceListItem item in items)
        if (item.source.region.trim().isNotEmpty) item.source.region.trim(),
    };
    final List<String> sorted = regions.toList()..sort();
    return sorted;
  }

  /// Applies search (source name, region) and facet filters (type, status,
  /// region) with AND logic.
  static List<WaterSourceListItem> apply(
    List<WaterSourceListItem> items,
    WaterSourceFilterCriteria criteria,
  ) {
    final String normalizedQuery = criteria.searchQuery.trim().toLowerCase();

    return items
        .where((WaterSourceListItem item) {
          if (criteria.selectedType != null &&
              item.source.type != criteria.selectedType) {
            return false;
          }
          if (criteria.selectedStatus != null &&
              item.source.status != criteria.selectedStatus) {
            return false;
          }
          if (criteria.selectedRegion != null &&
              item.source.region != criteria.selectedRegion) {
            return false;
          }
          if (normalizedQuery.isNotEmpty) {
            final bool matchesName = item.source.name.toLowerCase().contains(
              normalizedQuery,
            );
            final bool matchesRegion = item.source.region
                .toLowerCase()
                .contains(normalizedQuery);
            if (!matchesName && !matchesRegion) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  /// Counts items per [WaterSourceStatus] for summary KPI cards.
  static Map<WaterSourceStatus, int> countByStatus(
    List<WaterSourceListItem> items,
  ) {
    final Map<WaterSourceStatus, int> counts = <WaterSourceStatus, int>{
      for (final WaterSourceStatus status in WaterSourceStatus.values)
        status: 0,
    };
    for (final WaterSourceListItem item in items) {
      counts[item.source.status] = (counts[item.source.status] ?? 0) + 1;
    }
    return counts;
  }
}
