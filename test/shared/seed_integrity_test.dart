import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/shared/shared.dart';

Set<String> _ids<T>(List<T> items, String Function(T item) idOf) =>
    items.map(idOf).toSet();

void main() {
  group('MockSeed integrity', () {
    test('meets the minimum seed sizes', () {
      expect(MockSeed.farmers.length, greaterThanOrEqualTo(8));
      expect(MockSeed.farms.length, greaterThanOrEqualTo(10));
      expect(MockSeed.crops.length, greaterThanOrEqualTo(10));
      expect(MockSeed.waterSources.length, greaterThanOrEqualTo(6));
      expect(MockSeed.waterTests.length, greaterThanOrEqualTo(12));
      expect(MockSeed.labResults.length, greaterThanOrEqualTo(8));
      expect(MockSeed.alerts.length, greaterThanOrEqualTo(10));
      expect(MockSeed.users.length, greaterThanOrEqualTo(4));
    });

    test('all ids are present and unique per entity', () {
      void check<T>(List<T> items, String Function(T) idOf, String label) {
        final Set<String> ids = _ids<T>(items, idOf);
        expect(ids.length, items.length, reason: '$label ids must be unique');
        expect(ids.every((String id) => id.isNotEmpty), isTrue);
      }

      check<Farmer>(MockSeed.farmers, (Farmer f) => f.id, 'farmer');
      check<Farm>(MockSeed.farms, (Farm f) => f.id, 'farm');
      check<Crop>(MockSeed.crops, (Crop c) => c.id, 'crop');
      check<WaterSource>(
        MockSeed.waterSources,
        (WaterSource s) => s.id,
        'water source',
      );
      check<WaterTest>(
        MockSeed.waterTests,
        (WaterTest t) => t.id,
        'water test',
      );
      check<LabResult>(
        MockSeed.labResults,
        (LabResult r) => r.id,
        'lab result',
      );
      check<Alert>(MockSeed.alerts, (Alert a) => a.id, 'alert');
      check<User>(MockSeed.users, (User u) => u.id, 'user');
    });

    test('every relationship points at an existing record', () {
      final Set<String> farmerIds = _ids<Farmer>(
        MockSeed.farmers,
        (Farmer f) => f.id,
      );
      final Set<String> farmIds = _ids<Farm>(MockSeed.farms, (Farm f) => f.id);
      final Set<String> cropIds = _ids<Crop>(MockSeed.crops, (Crop c) => c.id);
      final Set<String> sourceIds = _ids<WaterSource>(
        MockSeed.waterSources,
        (WaterSource s) => s.id,
      );

      for (final Farm farm in MockSeed.farms) {
        expect(
          farmerIds.contains(farm.ownerId),
          isTrue,
          reason: '${farm.id} owner ${farm.ownerId} must exist',
        );
        for (final String cropId in farm.cropIds) {
          expect(
            cropIds.contains(cropId),
            isTrue,
            reason: '${farm.id} crop $cropId',
          );
        }
        for (final String sourceId in farm.waterSourceIds) {
          expect(
            sourceIds.contains(sourceId),
            isTrue,
            reason: '${farm.id} source $sourceId',
          );
        }
      }

      for (final Crop crop in MockSeed.crops) {
        expect(farmIds.contains(crop.farmId), isTrue, reason: crop.id);
        if (crop.waterSourceId != null) {
          expect(
            sourceIds.contains(crop.waterSourceId),
            isTrue,
            reason: crop.id,
          );
        }
        // The farm must list the crop back (bidirectional consistency).
        final Farm farm = MockSeed.farms.firstWhere(
          (Farm f) => f.id == crop.farmId,
        );
        expect(farm.cropIds.contains(crop.id), isTrue, reason: crop.id);
      }

      for (final WaterSource source in MockSeed.waterSources) {
        if (source.farmId != null) {
          expect(farmIds.contains(source.farmId), isTrue, reason: source.id);
          final Farm farm = MockSeed.farms.firstWhere(
            (Farm f) => f.id == source.farmId,
          );
          expect(
            farm.waterSourceIds.contains(source.id),
            isTrue,
            reason: source.id,
          );
        }
      }

      for (final WaterTest test in MockSeed.waterTests) {
        expect(sourceIds.contains(test.sourceId), isTrue, reason: test.id);
      }
      for (final LabResult result in MockSeed.labResults) {
        expect(sourceIds.contains(result.sourceId), isTrue, reason: result.id);
      }
      for (final Alert alert in MockSeed.alerts) {
        expect(sourceIds.contains(alert.sourceId), isTrue, reason: alert.id);
      }
    });

    test('statuses cover success, warning, danger and unknown', () {
      final Set<WaterTestStatus> testStatuses = MockSeed.waterTests
          .map((WaterTest t) => t.status)
          .toSet();
      expect(testStatuses, contains(WaterTestStatus.good));
      expect(testStatuses, contains(WaterTestStatus.warning));
      expect(testStatuses, contains(WaterTestStatus.danger));
      expect(testStatuses, contains(WaterTestStatus.unknown));

      final Set<FarmStatus> farmStatuses = MockSeed.farms
          .map((Farm f) => f.status)
          .toSet();
      expect(farmStatuses, containsAll(FarmStatus.values));
    });

    test('ids follow the documented stable prefixes', () {
      expect(MockSeed.farmers.first.id, startsWith('farmer-'));
      expect(MockSeed.farms.first.id, startsWith('farm-'));
      expect(MockSeed.crops.first.id, startsWith('crop-'));
      expect(MockSeed.waterSources.first.id, startsWith('ws-'));
      expect(MockSeed.waterTests.first.id, startsWith('wt-'));
      expect(MockSeed.labResults.first.id, startsWith('lab-'));
      expect(MockSeed.alerts.first.id, startsWith('alert-'));
      expect(MockSeed.users.first.id, startsWith('user-'));
    });
  });
}
