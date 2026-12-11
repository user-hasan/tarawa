import 'package:flutter/material.dart';

import '../features/login/login_page.dart';
import '../features/shell/app_shell.dart';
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
  AppRouter(this.session);

  final DemoSession session;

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
    if (resolved == AppRouteNames.login) {
      page = LoginPage(session: session);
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
          child: PlaceholderPage(route: parsed),
        );
      }
    }

    return MaterialPageRoute<dynamic>(
      builder: (BuildContext context) => page,
      settings: RouteSettings(name: resolved, arguments: settings.arguments),
    );
  }
}
