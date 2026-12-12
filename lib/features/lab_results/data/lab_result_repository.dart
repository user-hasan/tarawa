import '../../../shared/mock_data/mock_seed.dart';
import '../models/lab_result.dart';

/// Contract for lab-result persistence. See `FarmerRepository` for the shared
/// duplicate/missing-id semantics.
abstract class LabResultRepository {
  List<LabResult> getAll();
  LabResult? getById(String id);
  Future<void> add(LabResult result);
  Future<void> update(LabResult result);
  Future<void> delete(String id);
}

/// In-memory [LabResultRepository] backed by [MockSeed.labResults].
class InMemoryLabResultRepository implements LabResultRepository {
  InMemoryLabResultRepository([List<LabResult>? seed])
    : _items = List<LabResult>.of(seed ?? MockSeed.labResults);

  final List<LabResult> _items;

  @override
  List<LabResult> getAll() => List<LabResult>.unmodifiable(_items);

  @override
  LabResult? getById(String id) {
    for (final LabResult result in _items) {
      if (result.id == id) {
        return result;
      }
    }
    return null;
  }

  @override
  Future<void> add(LabResult result) async {
    if (getById(result.id) != null) {
      throw ArgumentError.value(
        result.id,
        'result.id',
        'Duplicate lab result id',
      );
    }
    _items.add(result);
  }

  @override
  Future<void> update(LabResult result) async {
    final int index = _items.indexWhere(
      (LabResult item) => item.id == result.id,
    );
    if (index < 0) {
      throw ArgumentError.value(result.id, 'result.id', 'Lab result not found');
    }
    _items[index] = result;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((LabResult item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Lab result not found');
    }
    _items.removeAt(index);
  }
}
