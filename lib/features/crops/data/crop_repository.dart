import '../../../shared/mock_data/mock_seed.dart';
import '../models/crop.dart';

/// Contract for crop persistence. See `FarmerRepository` for the shared
/// duplicate/missing-id semantics.
abstract class CropRepository {
  List<Crop> getAll();
  Crop? getById(String id);
  Future<void> add(Crop crop);
  Future<void> update(Crop crop);
  Future<void> delete(String id);
}

/// In-memory [CropRepository] backed by [MockSeed.crops] by default.
class InMemoryCropRepository implements CropRepository {
  InMemoryCropRepository([List<Crop>? seed])
    : _items = List<Crop>.of(seed ?? MockSeed.crops);

  final List<Crop> _items;

  @override
  List<Crop> getAll() => List<Crop>.unmodifiable(_items);

  @override
  Crop? getById(String id) {
    for (final Crop crop in _items) {
      if (crop.id == id) {
        return crop;
      }
    }
    return null;
  }

  @override
  Future<void> add(Crop crop) async {
    if (getById(crop.id) != null) {
      throw ArgumentError.value(crop.id, 'crop.id', 'Duplicate crop id');
    }
    _items.add(crop);
  }

  @override
  Future<void> update(Crop crop) async {
    final int index = _items.indexWhere((Crop item) => item.id == crop.id);
    if (index < 0) {
      throw ArgumentError.value(crop.id, 'crop.id', 'Crop not found');
    }
    _items[index] = crop;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((Crop item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Crop not found');
    }
    _items.removeAt(index);
  }
}
