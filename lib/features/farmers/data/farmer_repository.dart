import '../../../shared/mock_data/mock_seed.dart';
import '../models/farmer.dart';

/// Contract for farmer persistence.
///
/// Implementations must reject duplicate ids on [add] and unknown ids on
/// [update]/[delete] with an [ArgumentError].
abstract class FarmerRepository {
  List<Farmer> getAll();
  Farmer? getById(String id);
  Future<void> add(Farmer farmer);
  Future<void> update(Farmer farmer);
  Future<void> delete(String id);
}

/// In-memory [FarmerRepository] backed by [MockSeed.farmers] by default.
///
/// Mutations live only for the lifetime of this instance; a fresh instance
/// starts again from the seed (intentional for the prototype).
class InMemoryFarmerRepository implements FarmerRepository {
  InMemoryFarmerRepository([List<Farmer>? seed])
    : _items = List<Farmer>.of(seed ?? MockSeed.farmers);

  final List<Farmer> _items;

  @override
  List<Farmer> getAll() => List<Farmer>.unmodifiable(_items);

  @override
  Farmer? getById(String id) {
    for (final Farmer farmer in _items) {
      if (farmer.id == id) {
        return farmer;
      }
    }
    return null;
  }

  @override
  Future<void> add(Farmer farmer) async {
    if (getById(farmer.id) != null) {
      throw ArgumentError.value(farmer.id, 'farmer.id', 'Duplicate farmer id');
    }
    _items.add(farmer);
  }

  @override
  Future<void> update(Farmer farmer) async {
    final int index = _items.indexWhere((Farmer item) => item.id == farmer.id);
    if (index < 0) {
      throw ArgumentError.value(farmer.id, 'farmer.id', 'Farmer not found');
    }
    _items[index] = farmer;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((Farmer item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Farmer not found');
    }
    _items.removeAt(index);
  }
}
