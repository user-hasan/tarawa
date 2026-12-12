import '../../../shared/mock_data/mock_seed.dart';
import '../models/alert.dart';

/// Contract for alert persistence. See `FarmerRepository` for the shared
/// duplicate/missing-id semantics.
abstract class AlertRepository {
  List<Alert> getAll();
  Alert? getById(String id);
  Future<void> add(Alert alert);
  Future<void> update(Alert alert);
  Future<void> delete(String id);
}

/// In-memory [AlertRepository] backed by [MockSeed.alerts].
class InMemoryAlertRepository implements AlertRepository {
  InMemoryAlertRepository([List<Alert>? seed])
    : _items = List<Alert>.of(seed ?? MockSeed.alerts);

  final List<Alert> _items;

  @override
  List<Alert> getAll() => List<Alert>.unmodifiable(_items);

  @override
  Alert? getById(String id) {
    for (final Alert alert in _items) {
      if (alert.id == id) {
        return alert;
      }
    }
    return null;
  }

  @override
  Future<void> add(Alert alert) async {
    if (getById(alert.id) != null) {
      throw ArgumentError.value(alert.id, 'alert.id', 'Duplicate alert id');
    }
    _items.add(alert);
  }

  @override
  Future<void> update(Alert alert) async {
    final int index = _items.indexWhere((Alert item) => item.id == alert.id);
    if (index < 0) {
      throw ArgumentError.value(alert.id, 'alert.id', 'Alert not found');
    }
    _items[index] = alert;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((Alert item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Alert not found');
    }
    _items.removeAt(index);
  }
}
