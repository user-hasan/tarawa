import 'package:flutter/material.dart';

import '../features/auth/data/mock_auth_service.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/splash/app_splash_screen.dart';
import '../shared/state/app_scope.dart';
import '../shared/state/app_store.dart';
import 'app_routes.dart';
import 'demo_session.dart';
import 'not_found_page.dart';
import 'placeholder_page.dart';
import 'route_guard.dart';

/// Central TAR-02 router: guard resolution, path parsing and page assembly.
///
/// Every materialized route carries the *resolved* name, so back navigation
/// and shell active-section highlighting always reflect what is on screen,
/// never the name that was redirected away.
class AppRouter {
  AppRouter(this.session, {AuthService? authService, AppStore? store})
    : _authService = authService ?? MockAuthService(),
      _store = store ?? AppStore();

  final DemoSession session;
  final AuthService _authService;
  final AppStore _store;

  int _lastBottomBarIndex = 0;

  /// Last primary (bottom-bar) destination selected, kept so the floating
  /// bottom bar always has exactly one active destination — including on
  /// drawer-only sections, which keep the last primary selection.
  int get lastBottomBarIndex => _lastBottomBarIndex;

  /// Signature matches [MaterialApp.onGenerateRoute].
  Route<dynamic> generateRoute(RouteSettings settings) {
    final String requested = settings.name ?? AppRouteNames.dashboard;
    final String resolved = RouteGuard.resolve(requested, session);

    final Widget page;
    if (resolved == AppRouteNames.splash) {
      page = AppSplashScreen(session: session);
    } else if (resolved == AppRouteNames.login) {
      page = LoginScreen(session: session, authService: _authService);
    } else {
      final ParsedAppRoute parsed = parseAppRoute(resolved);
      if (!parsed.isKnown) {
        page = NotFoundPage(path: requested);
      } else {
        final int bottomIndex = bottomBarPaths.indexOf(parsed.sectionPath);
        if (bottomIndex >= 0) {
          _lastBottomBarIndex = bottomIndex;
        }
        page = AppShell(
          session: session,
          currentPath: resolved,
          bottomSelectedIndex: _lastBottomBarIndex,
          child:
              parsed.sectionPath == AppRouteNames.dashboard && parsed.id == null
              ? AppScope(store: _store, child: const DashboardScreen())
              : PlaceholderPage(route: parsed),
        );
      }
    }

    return MaterialPageRoute<dynamic>(
      builder: (BuildContext context) => page,
      settings: RouteSettings(name: resolved, arguments: settings.arguments),
    );
  }
}
