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

  /// Whether the demo user has entered the app.
  bool get isSignedIn => _signedIn;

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

  /// Clears the demo session. Idempotent.
  void logout() {
    if (!_signedIn) {
      return;
    }
    _signedIn = false;
    notifyListeners();
  }
}
