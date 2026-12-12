import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/features/alerts/data/alert_repository.dart';
import 'package:tarawa/features/alerts/models/alert.dart';
import 'package:tarawa/features/crops/data/crop_repository.dart';
import 'package:tarawa/features/crops/models/crop.dart';
import 'package:tarawa/features/farmers/data/farmer_repository.dart';
import 'package:tarawa/features/farmers/models/farmer.dart';
import 'package:tarawa/features/farms/data/farm_repository.dart';
import 'package:tarawa/features/farms/models/farm.dart';
import 'package:tarawa/features/lab_results/data/lab_result_repository.dart';
import 'package:tarawa/features/lab_results/models/lab_result.dart';
import 'package:tarawa/features/users/data/user_repository.dart';
import 'package:tarawa/features/users/models/user.dart';
import 'package:tarawa/features/water_sources/data/water_source_repository.dart';
import 'package:tarawa/features/water_sources/models/water_source.dart';
import 'package:tarawa/features/water_tests/data/water_test_repository.dart';
import 'package:tarawa/features/water_tests/models/water_test.dart';

/// Runs the shared CRUD contract against one in-memory repository.
Future<void> runCrudContract<T>({
  required List<T> Function() all,
  required T? Function(String id) byId,
  required Future<void> Function(T item) add,
  required Future<void> Function(T item) update,
  required Future<void> Function(String id) delete,
  required T first,
  required T second,
  required T third,
  required T updatedFirst,
  required String Function(T item) idOf,
}) async {
  expect(all(), hasLength(2));
  expect(byId(idOf(first))?.runtimeType, first.runtimeType);

  await add(third);
  expect(all(), hasLength(3));
  expect(byId(idOf(third)), isNotNull);

  await expectLater(add(third), throwsArgumentError);

  await update(updatedFirst);
  expect(byId(idOf(updatedFirst)), same(updatedFirst));

  final T missing = second;
  await delete(idOf(missing));
  expect(all(), hasLength(2));
  expect(byId(idOf(missing)), isNull);

  await expectLater(delete(idOf(missing)), throwsArgumentError);
  await expectLater(update(missing), throwsArgumentError);
}

void main() {
  group('In-memory repositories', () {
    test('farmer repository CRUD', () async {
      final Farmer a = Farmer(
        id: 'farmer-t1',
        name: 'أ',
        phone: '1',
        email: 'a@example.com',
        region: 'إب',
        joinedAt: DateTime(2026),
      );
      final Farmer b = Farmer(
        id: 'farmer-t2',
        name: 'ب',
        phone: '2',
        email: 'b@example.com',
        region: 'تعز',
        joinedAt: DateTime(2026),
      );
      final InMemoryFarmerRepository repo = InMemoryFarmerRepository(<Farmer>[
        a,
        b,
      ]);
      await runCrudContract<Farmer>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: a,
        second: b,
        third: Farmer(
          id: 'farmer-t3',
          name: 'ج',
          phone: '3',
          email: 'c@example.com',
          region: 'ذمار',
          joinedAt: DateTime(2026),
        ),
        updatedFirst: a.copyWith(name: 'أ محدّث'),
        idOf: (Farmer f) => f.id,
      );
      expect(repo.getById(a.id)?.name, 'أ محدّث');
    });

    test('farm repository CRUD', () async {
      Farm farm(String id) => Farm(
        id: id,
        name: id,
        ownerId: 'farmer-001',
        region: 'إب',
        areaHectares: 1,
        cropIds: const <String>[],
        waterSourceIds: const <String>[],
        status: FarmStatus.active,
      );
      final InMemoryFarmRepository repo = InMemoryFarmRepository(<Farm>[
        farm('farm-t1'),
        farm('farm-t2'),
      ]);
      await runCrudContract<Farm>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: farm('farm-t1'),
        second: farm('farm-t2'),
        third: farm('farm-t3'),
        updatedFirst: farm('farm-t1').copyWith(name: 'محدّثة'),
        idOf: (Farm f) => f.id,
      );
    });

    test('crop repository CRUD', () async {
      Crop crop(String id) => Crop(
        id: id,
        name: id,
        type: 'بن',
        farmId: 'farm-001',
        plantedAt: DateTime(2026),
        status: CropStatus.growing,
      );
      final InMemoryCropRepository repo = InMemoryCropRepository(<Crop>[
        crop('crop-t1'),
        crop('crop-t2'),
      ]);
      await runCrudContract<Crop>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: crop('crop-t1'),
        second: crop('crop-t2'),
        third: crop('crop-t3'),
        updatedFirst: crop('crop-t1').copyWith(status: CropStatus.harvested),
        idOf: (Crop c) => c.id,
      );
    });

    test('water source repository CRUD', () async {
      WaterSource source(String id) => WaterSource(
        id: id,
        name: id,
        type: 'بئر',
        region: 'إب',
        status: WaterSourceStatus.active,
      );
      final InMemoryWaterSourceRepository repo = InMemoryWaterSourceRepository(
        <WaterSource>[source('ws-t1'), source('ws-t2')],
      );
      await runCrudContract<WaterSource>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: source('ws-t1'),
        second: source('ws-t2'),
        third: source('ws-t3'),
        updatedFirst: source('ws-t1')
            .copyWith(status: WaterSourceStatus.inactive),
        idOf: (WaterSource s) => s.id,
      );
    });

    test('water test repository CRUD', () async {
      WaterTest wt(String id) => WaterTest(
        id: id,
        sourceId: 'ws-001',
        date: DateTime(2026),
        ph: 7,
        salinity: 1,
        turbidity: 3,
        temperature: 24,
        inspector: 'سارة',
        status: WaterTestStatus.good,
      );
      final InMemoryWaterTestRepository repo = InMemoryWaterTestRepository(
        <WaterTest>[wt('wt-t1'), wt('wt-t2')],
      );
      await runCrudContract<WaterTest>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: wt('wt-t1'),
        second: wt('wt-t2'),
        third: wt('wt-t3'),
        updatedFirst: wt('wt-t1').copyWith(status: WaterTestStatus.warning),
        idOf: (WaterTest t) => t.id,
      );
    });

    test('lab result repository CRUD', () async {
      LabResult lab(String id) => LabResult(
        id: id,
        reportNo: 'LAB-T-$id',
        sourceId: 'ws-001',
        date: DateTime(2026),
        labName: 'مختبر',
        indicators: 'pH 7',
        status: LabResultStatus.pending,
      );
      final InMemoryLabResultRepository repo = InMemoryLabResultRepository(
        <LabResult>[lab('lab-t1'), lab('lab-t2')],
      );
      await runCrudContract<LabResult>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: lab('lab-t1'),
        second: lab('lab-t2'),
        third: lab('lab-t3'),
        updatedFirst: lab('lab-t1').copyWith(status: LabResultStatus.completed),
        idOf: (LabResult r) => r.id,
      );
    });

    test('alert repository CRUD', () async {
      Alert alert(String id) => Alert(
        id: id,
        title: id,
        description: 'وصف',
        severity: AlertSeverity.low,
        type: 'عكارة',
        date: DateTime(2026),
        sourceId: 'ws-001',
        status: AlertStatus.open,
      );
      final InMemoryAlertRepository repo = InMemoryAlertRepository(<Alert>[
        alert('alert-t1'),
        alert('alert-t2'),
      ]);
      await runCrudContract<Alert>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: alert('alert-t1'),
        second: alert('alert-t2'),
        third: alert('alert-t3'),
        updatedFirst: alert('alert-t1').copyWith(status: AlertStatus.resolved),
        idOf: (Alert a) => a.id,
      );
    });

    test('user repository CRUD', () async {
      User user(String id) => User(
        id: id,
        name: id,
        email: '$id@example.com',
        role: UserRole.viewer,
        active: true,
      );
      final InMemoryUserRepository repo = InMemoryUserRepository(<User>[
        user('user-t1'),
        user('user-t2'),
      ]);
      await runCrudContract<User>(
        all: repo.getAll,
        byId: repo.getById,
        add: repo.add,
        update: repo.update,
        delete: repo.delete,
        first: user('user-t1'),
        second: user('user-t2'),
        third: user('user-t3'),
        updatedFirst: user('user-t1').copyWith(active: false),
        idOf: (User u) => u.id,
      );
    });

    test('getAll returns an unmodifiable snapshot', () {
      final InMemoryFarmerRepository repo = InMemoryFarmerRepository(<Farmer>[
        Farmer(
          id: 'farmer-t1',
          name: 'أ',
          phone: '1',
          email: 'a@example.com',
          region: 'إب',
          joinedAt: DateTime(2026),
        ),
      ]);
      expect(() => repo.getAll().clear(), throwsUnsupportedError);
      expect(repo.getAll(), hasLength(1));
    });
  });
}
