/// Outcome of a mock sign-in attempt.
class AuthResult {
  const AuthResult._({required this.success, this.email, this.message});

  const AuthResult.success(String email) : this._(success: true, email: email);

  const AuthResult.failure(String message)
    : this._(success: false, message: message);

  final bool success;

  /// Authenticated email when [success] is true.
  final String? email;

  /// Arabic user-facing error when [success] is false.
  final String? message;
}

/// Credential-checking contract for the demo authentication flow (TAR-04).
///
/// Real authentication (TAR-06+) will implement this same contract against a
/// backend; the login UI and session handling do not change.
abstract class AuthService {
  Future<AuthResult> signIn({required String email, required String password});
}

/// In-memory [AuthService] for the prototype.
///
/// Validates only the documented demo account
/// (`admin@tarawa.app` / `123456`, shown on the login screen for the demo).
/// Passwords are never stored anywhere: the expected password lives only as
/// a comparison constant inside this demo checker, and a short artificial
/// delay keeps the loading state honest. Any other credential pair fails
/// with a generic Arabic error.
class MockAuthService implements AuthService {
  const MockAuthService({this.delay = const Duration(milliseconds: 900)});

  /// Artificial latency applied in the data layer (never in widgets).
  final Duration delay;

  static const String demoEmail = 'admin@tarawa.app';
  static const String _demoPassword = '123456';

  /// Generic credential error shown to the user.
  static const String invalidCredentialsMessage =
      'بيانات الاعتماد غير صحيحة. تحقق من البريد وكلمة المرور وحاول مجددًا.';

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final String normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == demoEmail && password == _demoPassword) {
      return AuthResult.success(normalizedEmail);
    }
    return const AuthResult.failure(invalidCredentialsMessage);
  }
}
