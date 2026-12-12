import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/shared/shared.dart';

void main() {
  group('AppStore', () {
    test('default store is seeded from MockSeed', () {
      final AppStore store = AppStore();
      expect(store.farmerList, hasLength(MockSeed.farmers.length));
      expect(store.farmList, hasLength(MockSeed.farms.length));
      expect(store.cropList, hasLength(MockSeed.crops.length));
      expect(store.waterSourceList, hasLength(MockSeed.waterSources.length));
      expect(store.waterTestList, hasLength(MockSeed.waterTests.length));
      expect(store.labResultList, hasLength(MockSeed.labResults.length));
      expect(store.alertList, hasLength(MockSeed.alerts.length));
      expect(store.userList, hasLength(MockSeed.users.length));
    });

    test('mutations notify listeners exactly once per operation', () async {
      final AppStore store = AppStore();
      int notifications = 0;
      store.addListener(() => notifications++);

      final Farmer extra = Farmer(
        id: 'farmer-new',
        name: 'جديد',
        phone: '+967770000000',
        email: 'new@tarawa.example',
        region: 'إب',
        joinedAt: DateTime(2026, 12, 1),
      );
      await store.addFarmer(extra);
      expect(notifications, 1);
      expect(store.farmers.getById('farmer-new'), isNotNull);

      await store.updateFarmer(extra.copyWith(name: 'محدّث'));
      expect(notifications, 2);
      expect(store.farmers.getById('farmer-new')?.name, 'محدّث');

      await store.deleteFarmer('farmer-new');
      expect(notifications, 3);
      expect(store.farmers.getById('farmer-new'), isNull);
    });

    test('failed mutations do not notify', () async {
      final AppStore store = AppStore(
        farmerRepository: InMemoryFarmerRepository(<Farmer>[]),
      );
      int notifications = 0;
      store.addListener(() => notifications++);

      await expectLater(
        store.updateFarmer(
          Farmer(
            id: 'farmer-missing',
            name: 'مفقود',
            phone: '0',
            email: 'm@example.com',
            region: 'إب',
            joinedAt: DateTime(2026),
          ),
        ),
        throwsArgumentError,
      );
      expect(notifications, 0);
    });

    test('a fresh store re-seeds (restart reset semantics)', () async {
      final AppStore first = AppStore();
      final int seededCount = first.farmerList.length;
      await first.deleteFarmer(first.farmerList.first.id);
      expect(first.farmerList, hasLength(seededCount - 1));

      final AppStore restarted = AppStore();
      expect(restarted.farmerList, hasLength(seededCount));
      expect(restarted.farmers.getById(MockSeed.farmers.first.id), isNotNull);
    });

    test('store CRUD works for a non-farmer entity (water tests)', () async {
      final AppStore store = AppStore();
      int notifications = 0;
      store.addListener(() => notifications++);

      final WaterTest test = WaterTest(
        id: 'wt-new',
        sourceId: MockSeed.waterSources.first.id,
        date: DateTime(2026, 12, 5),
        ph: 7.2,
        salinity: 0.9,
        turbidity: 4,
        temperature: 23,
        inspector: 'سارة الحداد',
        status: WaterTestStatus.good,
      );
      await store.addWaterTest(test);
      expect(store.waterTests.getById('wt-new'), isNotNull);
      expect(notifications, 1);

      await store.deleteWaterTest('wt-new');
      expect(store.waterTests.getById('wt-new'), isNull);
      expect(notifications, 2);
    });
  });
}
