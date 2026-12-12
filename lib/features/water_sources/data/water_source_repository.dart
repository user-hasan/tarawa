import '../../../shared/mock_data/mock_seed.dart';
import '../models/water_source.dart';

/// Contract for water-source persistence. See `FarmerRepository` for the
/// shared duplicate/missing-id semantics.
abstract class WaterSourceRepository {
  List<WaterSource> getAll();
  WaterSource? getById(String id);
  Future<void> add(WaterSource source);
  Future<void> update(WaterSource source);
  Future<void> delete(String id);
}

/// In-memory [WaterSourceRepository] backed by [MockSeed.waterSources].
class InMemoryWaterSourceRepository implements WaterSourceRepository {
  InMemoryWaterSourceRepository([List<WaterSource>? seed])
    : _items = List<WaterSource>.of(seed ?? MockSeed.waterSources);

  final List<WaterSource> _items;

  @override
  List<WaterSource> getAll() => List<WaterSource>.unmodifiable(_items);

  @override
  WaterSource? getById(String id) {
    for (final WaterSource source in _items) {
      if (source.id == id) {
        return source;
      }
    }
    return null;
  }

  @override
  Future<void> add(WaterSource source) async {
    if (getById(source.id) != null) {
      throw ArgumentError.value(
        source.id,
        'source.id',
        'Duplicate water source id',
      );
    }
    _items.add(source);
  }

  @override
  Future<void> update(WaterSource source) async {
    final int index = _items.indexWhere(
      (WaterSource item) => item.id == source.id,
    );
    if (index < 0) {
      throw ArgumentError.value(
        source.id,
        'source.id',
        'Water source not found',
      );
    }
    _items[index] = source;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((WaterSource item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Water source not found');
    }
    _items.removeAt(index);
  }
}
