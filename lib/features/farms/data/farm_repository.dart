import '../../../shared/mock_data/mock_seed.dart';
import '../models/farm.dart';

/// Contract for farm persistence. See `FarmerRepository` for the shared
/// duplicate/missing-id semantics.
abstract class FarmRepository {
  List<Farm> getAll();
  Farm? getById(String id);
  Future<void> add(Farm farm);
  Future<void> update(Farm farm);
  Future<void> delete(String id);
}

/// In-memory [FarmRepository] backed by [MockSeed.farms] by default.
class InMemoryFarmRepository implements FarmRepository {
  InMemoryFarmRepository([List<Farm>? seed])
    : _items = List<Farm>.of(seed ?? MockSeed.farms);

  final List<Farm> _items;

  @override
  List<Farm> getAll() => List<Farm>.unmodifiable(_items);

  @override
  Farm? getById(String id) {
    for (final Farm farm in _items) {
      if (farm.id == id) {
        return farm;
      }
    }
    return null;
  }

  @override
  Future<void> add(Farm farm) async {
    if (getById(farm.id) != null) {
      throw ArgumentError.value(farm.id, 'farm.id', 'Duplicate farm id');
    }
    _items.add(farm);
  }

  @override
  Future<void> update(Farm farm) async {
    final int index = _items.indexWhere((Farm item) => item.id == farm.id);
    if (index < 0) {
      throw ArgumentError.value(farm.id, 'farm.id', 'Farm not found');
    }
    _items[index] = farm;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((Farm item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Farm not found');
    }
    _items.removeAt(index);
  }
}
