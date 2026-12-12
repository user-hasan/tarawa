/// Access role of a system user.
enum UserRole { admin, manager, technician, viewer }

/// A system user account (demo data only in TAR-03; real accounts in TAR-04).
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
    this.lastLogin,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool active;
  final DateTime? lastLogin;

  User copyWith({
    String? name,
    String? email,
    UserRole? role,
    bool? active,
    DateTime? lastLogin,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      active: active ?? this.active,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}
