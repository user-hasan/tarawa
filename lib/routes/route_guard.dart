import 'app_routes.dart';
import 'demo_session.dart';

/// TAR-02 route protection, kept deliberately small and testable.
///
/// Policy:
/// * every route except `/login` is protected;
/// * a signed-out session is always redirected to `/login`;
/// * a signed-in session asking for `/login` is sent to `/dashboard`.
///
/// The guard never invents a session and never bypasses protection for
/// convenience. Real authentication replaces [DemoSession] in TAR-04 without
/// changing this contract.
abstract final class RouteGuard {
  /// The only public paths: the one-time splash and the login page.
  static const String loginPath = AppRouteNames.login;
  static const String splashPath = AppRouteNames.splash;

  /// Whether [path] can be reached without a demo session.
  static bool isPublic(String path) => path == loginPath || path == splashPath;

  /// Whether [path] requires a signed-in demo session.
  static bool isProtected(String path) => !isPublic(path);

  /// Resolves a requested path to the path that may actually be shown for
  /// [session]. Unknown paths are returned untouched so the router can render
  /// the NotFound page (once signed in).
  static String resolve(String requestedPath, DemoSession session) {
    if (!session.isSignedIn && isProtected(requestedPath)) {
      return loginPath;
    }
    if (session.isSignedIn && requestedPath == loginPath) {
      return AppRouteNames.dashboard;
    }
    return requestedPath;
  }
}
