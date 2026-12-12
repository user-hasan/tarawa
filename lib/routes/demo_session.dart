import 'package:flutter/foundation.dart';

/// Temporary, testable demo session for TAR-02.
///
/// This is **not** an authentication system: there are no credentials, tokens
/// or persistence. It only records whether the demo user has "entered" the
/// app so [RouteGuard] can keep every protected route behind the demo login
/// page. Real authentication belongs to TAR-04.
class DemoSession extends ChangeNotifier {
  DemoSession({this._signedIn = false});

  bool _signedIn;
  String? _email;
  bool _rememberMe = false;

  /// Whether the demo user has entered the app.
  bool get isSignedIn => _signedIn;

  /// Authenticated email after a credential sign-in, when applicable.
  String? get email => _email;

  /// Whether "remember me" was selected at sign-in (session-scoped only).
  bool get rememberMe => _rememberMe;

  /// Display name of the single demo user used across the shell.
  static const String demoUserName = 'مستخدم تجريبي';

  /// Short label shown next to the demo user.
  static const String demoUserRole = 'حساب تجريبي';

  /// Marks the demo user as entered. Idempotent.
  void loginAsDemo() {
    if (_signedIn) {
      return;
    }
    _signedIn = true;
    notifyListeners();
  }

  /// Marks a credential sign-in (TAR-04) as entered, keeping the
  /// authenticated [email] and remember-me choice for this session only.
  /// No credentials are retained beyond the email.
  void signIn({required String email, required bool rememberMe}) {
    _email = email;
    _rememberMe = rememberMe;
    if (!_signedIn) {
      _signedIn = true;
      notifyListeners();
    }
  }

  /// Clears the demo session. Idempotent.
  void logout() {
    if (!_signedIn) {
      return;
    }
    _signedIn = false;
    _email = null;
    _rememberMe = false;
    notifyListeners();
  }
}
