import '../../../shared/mock_data/mock_seed.dart';
import '../models/user.dart';

/// Contract for user persistence. See `FarmerRepository` for the shared
/// duplicate/missing-id semantics.
abstract class UserRepository {
  List<User> getAll();
  User? getById(String id);
  Future<void> add(User user);
  Future<void> update(User user);
  Future<void> delete(String id);
}

/// In-memory [UserRepository] backed by [MockSeed.users].
class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository([List<User>? seed])
    : _items = List<User>.of(seed ?? MockSeed.users);

  final List<User> _items;

  @override
  List<User> getAll() => List<User>.unmodifiable(_items);

  @override
  User? getById(String id) {
    for (final User user in _items) {
      if (user.id == id) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<void> add(User user) async {
    if (getById(user.id) != null) {
      throw ArgumentError.value(user.id, 'user.id', 'Duplicate user id');
    }
    _items.add(user);
  }

  @override
  Future<void> update(User user) async {
    final int index = _items.indexWhere((User item) => item.id == user.id);
    if (index < 0) {
      throw ArgumentError.value(user.id, 'user.id', 'User not found');
    }
    _items[index] = user;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((User item) => item.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'User not found');
    }
    _items.removeAt(index);
  }
}
