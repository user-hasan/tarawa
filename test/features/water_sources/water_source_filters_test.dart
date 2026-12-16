import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/features/water_sources/data/water_source_filters.dart';
import 'package:tarawa/shared/shared.dart';

void main() {
  group('WaterSourceFilters', () {
    test(
      'resolveItems joins farms, keeps orphaned sources and sorts by name',
      () {
        final List<WaterSource> sources = <WaterSource>[
          ...MockSeed.waterSources,
          const WaterSource(
            id: 'ws-orphan',
            name: 'بئر بلا مزرعة',
            type: 'بئر',
            region: 'إب',
            farmId: 'farm-missing',
            status: WaterSourceStatus.active,
          ),
        ];

        final List<WaterSourceListItem> items = WaterSourceFilters.resolveItems(
          sources: sources,
          farms: MockSeed.farms,
          waterTests: MockSeed.waterTests,
        );

        expect(items, hasLength(sources.length));

        final WaterSourceListItem orphan = items.firstWhere(
          (WaterSourceListItem item) => item.source.id == 'ws-orphan',
        );
        expect(orphan.farm, isNull);
        expect(orphan.latestTestAt, isNull);
        expect(orphan.hasTest, isFalse);

        final WaterSourceListItem well = items.firstWhere(
          (WaterSourceListItem item) => item.source.id == 'ws-001',
        );
        expect(well.farm?.name, 'مزرعة السحول الأولى');
        expect(well.waterTestCount, 2);
        expect(well.latestTestAt, DateTime(2026, 11, 20));

        final List<String> names = items
            .map((WaterSourceListItem item) => item.source.name)
            .toList(growable: false);
        final List<String> sorted = List<String>.of(names)..sort();
        expect(names, sorted);
      },
    );

    test(
      'resolveItems uses the latest of lastTestAt and linked test dates',
      () {
        final WaterSource source = WaterSource(
          id: 'ws-latest',
          name: 'بئر الاختبار',
          type: 'بئر',
          region: 'تعز',
          status: WaterSourceStatus.active,
          lastTestAt: DateTime(2026, 1, 10),
        );

        final List<WaterSourceListItem> items = WaterSourceFilters.resolveItems(
          sources: <WaterSource>[source],
          farms: const <Farm>[],
          waterTests: <WaterTest>[
            WaterTest(
              id: 'wt-a',
              sourceId: 'ws-latest',
              date: DateTime(2026, 2, 1),
              ph: 7,
              salinity: 1,
              turbidity: 3,
              temperature: 22,
              inspector: 'مفتش',
              status: WaterTestStatus.good,
            ),
          ],
        );

        expect(items.single.latestTestAt, DateTime(2026, 2, 1));
        expect(items.single.waterTestCount, 1);
      },
    );

    test('availableTypes and availableRegions are unique and sorted', () {
      final List<WaterSourceListItem> items = WaterSourceFilters.resolveItems(
        sources: MockSeed.waterSources,
        farms: MockSeed.farms,
      );

      expect(WaterSourceFilters.availableTypes(items), <String>[
        'بئر',
        'خزان تجميع',
        'عين ماء',
        'قناة ري',
        'مضخة',
      ]);
      expect(WaterSourceFilters.availableRegions(items), <String>[
        'إب',
        'مادبا',
        'وادي الأردن',
      ]);
    });

    test('apply searches name and region with case-insensitive matching', () {
      final List<WaterSourceListItem> items = WaterSourceFilters.resolveItems(
        sources: MockSeed.waterSources,
        farms: MockSeed.farms,
      );

      final List<WaterSourceListItem> byName = WaterSourceFilters.apply(
        items,
        const WaterSourceFilterCriteria(searchQuery: 'بئر'),
      );
      expect(byName.map((WaterSourceListItem item) => item.source.id), <String>[
        'ws-001',
        'ws-005',
      ]);

      final List<WaterSourceListItem> byRegion = WaterSourceFilters.apply(
        items,
        const WaterSourceFilterCriteria(searchQuery: 'مادبا'),
      );
      expect(
        byRegion.map((WaterSourceListItem item) => item.source.id),
        <String>['ws-005'],
      );
    });

    test('apply combines facets with AND logic', () {
      final List<WaterSourceListItem> items = WaterSourceFilters.resolveItems(
        sources: MockSeed.waterSources,
        farms: MockSeed.farms,
      );

      final List<WaterSourceListItem> filtered = WaterSourceFilters.apply(
        items,
        const WaterSourceFilterCriteria(
          selectedType: 'بئر',
          selectedRegion: 'إب',
        ),
      );
      expect(
        filtered.map((WaterSourceListItem item) => item.source.id),
        <String>['ws-001'],
      );

      final List<WaterSourceListItem> maintenance = WaterSourceFilters.apply(
        items,
        const WaterSourceFilterCriteria(
          selectedStatus: WaterSourceStatus.maintenance,
        ),
      );
      expect(
        maintenance.map((WaterSourceListItem item) => item.source.id),
        <String>['ws-003'],
      );

      final List<WaterSourceListItem> none = WaterSourceFilters.apply(
        items,
        const WaterSourceFilterCriteria(
          searchQuery: 'بئر',
          selectedStatus: WaterSourceStatus.maintenance,
        ),
      );
      expect(none, isEmpty);
    });

    test('countByStatus counts every status, including zeroes', () {
      final List<WaterSourceListItem> items = WaterSourceFilters.resolveItems(
        sources: MockSeed.waterSources,
        farms: MockSeed.farms,
      );

      final Map<WaterSourceStatus, int> counts =
          WaterSourceFilters.countByStatus(items);

      expect(counts[WaterSourceStatus.active], 4);
      expect(counts[WaterSourceStatus.maintenance], 1);
      expect(counts[WaterSourceStatus.inactive], 1);
      expect(counts.length, WaterSourceStatus.values.length);
    });

    test('criteria tracks active facets, search and copyWith resets', () {
      const WaterSourceFilterCriteria criteria = WaterSourceFilterCriteria(
        searchQuery: '  إب ',
        selectedType: 'بئر',
        selectedStatus: WaterSourceStatus.active,
        selectedRegion: 'إب',
      );

      expect(criteria.activeFilterCount, 3);
      expect(criteria.hasAnyFilter, isTrue);
      expect(WaterSourceFilterCriteria.empty.hasAnyFilter, isFalse);

      final WaterSourceFilterCriteria reset = criteria.copyWith(
        searchQuery: '',
        clearType: true,
        clearStatus: true,
        clearRegion: true,
      );
      expect(reset.activeFilterCount, 0);
      expect(reset.hasAnyFilter, isFalse);
      expect(reset.selectedType, isNull);
      expect(reset.selectedStatus, isNull);
      expect(reset.selectedRegion, isNull);
    });
  });
}
