import '../../../shared/mock_data/mock_seed.dart';
import '../models/water_test.dart';

/// Contract for water-test persistence. See `FarmerRepository` for the shared
/// duplicate/missing-id semantics.
abstract class WaterTestRepository {
  List<WaterTest> getAll();
  WaterTest? getById(String id);
  Future<void> add(WaterTest test);
  Future<void> update(WaterTest test);
  Future<void> delete(String id);
}

/// In-memory [WaterTestRepository] backed by [MockSeed.waterTests].
class InMemoryWaterTestRepository implements WaterTestRepository {
  InMemoryWaterTestRepository([List<WaterTest>? seed])
    : _items = List<WaterTest>.of(seed ?? MockSeed.waterTests);

  final List<WaterTest> _items;

  @override
  List<WaterTest> getAll() => List<WaterTest>.unmodifiable(_items);

  @override
  WaterTest? getById(String id) {
    for (final WaterTest test in _items) {
      if (test.id == id) {
        return test;
      }
    }
    return null;
  }

  @override
  Future<void> add(WaterTest test) async {
    if (getById(test.id) != null) {
      throw ArgumentError.value(test.id, 'test.id', 'Duplicate water test id');
    }
    _items.add(test);
  }

  @override
  Future<void> update(WaterTest test) async {
    final int index = _items.indexWhere((WaterTest item) => item.id == test.id);
    if (index < 0) {
      throw ArgumentError.value(test.id, 'test.id', 'Water test not found');
    }
    _items[index] = test;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((WaterTest item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Water test not found');
    }
    _items.removeAt(index);
  }
}
