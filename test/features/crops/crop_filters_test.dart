import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/features/crops/data/crop_filters.dart';
import 'package:tarawa/shared/shared.dart';

void main() {
  group('CropFilters', () {
    test(
      'resolveValidItems joins farms and water sources and drops missing farms',
      () {
        final List<Crop> crops = <Crop>[
          ...MockSeed.crops,
          Crop(
            id: 'crop-orphan',
            name: 'محصول يتيم',
            type: 'قمح',
            farmId: 'farm-missing',
            plantedAt: DateTime(2026, 5, 1),
            status: CropStatus.growing,
          ),
        ];

        final List<CropListItem> items = CropFilters.resolveValidItems(
          crops: crops,
          farms: MockSeed.farms,
          waterSources: MockSeed.waterSources,
        );

        expect(items, hasLength(MockSeed.crops.length));
        expect(
          items.any((CropListItem item) => item.crop.id == 'crop-orphan'),
          isFalse,
        );

        final CropListItem coffee = items.firstWhere(
          (CropListItem item) => item.crop.id == 'crop-001',
        );
        expect(coffee.farm.name, 'مزرعة السحول الأولى');
        expect(coffee.waterSource?.name, 'بئر السحول');

        final CropListItem potatoes = items.firstWhere(
          (CropListItem item) => item.crop.id == 'crop-009',
        );
        expect(potatoes.waterSource, isNull);
      },
    );

    test('resolveValidItems sorts crops alphabetically by name', () {
      final List<CropListItem> items = CropFilters.resolveValidItems(
        crops: MockSeed.crops,
        farms: MockSeed.farms,
        waterSources: MockSeed.waterSources,
      );

      for (int i = 0; i < items.length - 1; i++) {
        expect(
          items[i].crop.name.compareTo(items[i + 1].crop.name),
          lessThanOrEqualTo(0),
        );
      }
    });

    test('search matches crop name, farm name, and crop type', () {
      final List<CropListItem> items = CropFilters.resolveValidItems(
        crops: MockSeed.crops,
        farms: MockSeed.farms,
        waterSources: MockSeed.waterSources,
      );

      final List<CropListItem> byCropName = CropFilters.apply(
        items,
        const CropFilterCriteria(searchQuery: '  طماطم  '),
      );
      expect(byCropName.map((CropListItem i) => i.crop.id), <String>[
        'crop-006',
      ]);

      final List<CropListItem> byFarmName = CropFilters.apply(
        items,
        const CropFilterCriteria(searchQuery: 'مادبا الغربية'),
      );
      expect(byFarmName.map((CropListItem i) => i.crop.id), <String>[
        'crop-007',
      ]);

      final List<CropListItem> byType = CropFilters.apply(
        items,
        const CropFilterCriteria(searchQuery: 'بن'),
      );
      expect(
        byType.map((CropListItem i) => i.crop.id),
        containsAll(<String>['crop-001', 'crop-003']),
      );
    });

    test('combines type, status, farm, and search with AND logic', () {
      final List<CropListItem> items = CropFilters.resolveValidItems(
        crops: MockSeed.crops,
        farms: MockSeed.farms,
        waterSources: MockSeed.waterSources,
      );

      final CropFilterCriteria criteria = const CropFilterCriteria(
        searchQuery: 'بن',
        selectedType: 'بن',
        selectedStatus: CropStatus.growing,
        selectedFarmId: 'farm-001',
      );

      expect(criteria.activeFilterCount, 3);
      expect(criteria.hasAnyFilter, isTrue);

      final List<CropListItem> filtered = CropFilters.apply(items, criteria);
      expect(filtered.map((CropListItem i) => i.crop.id), <String>['crop-001']);
    });

    test('countByStatus computes accurate counts per status', () {
      final List<CropListItem> items = CropFilters.resolveValidItems(
        crops: MockSeed.crops,
        farms: MockSeed.farms,
        waterSources: MockSeed.waterSources,
      );

      final Map<CropStatus, int> counts = CropFilters.countByStatus(items);
      expect(counts[CropStatus.growing], 5);
      expect(counts[CropStatus.harvested], 3);
      expect(counts[CropStatus.atRisk], 2);
    });
  });
}
