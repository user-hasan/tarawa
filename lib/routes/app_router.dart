import 'package:flutter/material.dart';

import '../features/auth/data/mock_auth_service.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/crops/screens/crops_list_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/farmers/screens/farmer_details_screen.dart';
import '../features/farmers/screens/farmers_list_screen.dart';
import '../features/farms/screens/farms_list_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/splash/app_splash_screen.dart';
import '../features/water_sources/screens/water_sources_list_screen.dart';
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
  AppRouter(this.session, {AuthService? authService})
    : _authService = authService ?? MockAuthService();

  final DemoSession session;
  final AuthService _authService;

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
        // Farmer details (TAR-08) is a standalone page with its own
        // Scaffold/AppBar by design, so it renders outside the shell
        // instead of nesting a second scaffold inside AppShell.
        page = parsed.sectionPath == AppRouteNames.farmers && parsed.isDetail
            ? FarmerDetailsScreen(farmerId: parsed.id ?? '')
            : AppShell(
                session: session,
                currentPath: resolved,
                bottomSelectedIndex: _lastBottomBarIndex,
                child: _buildSectionPage(parsed),
              );
      }
    }

    return MaterialPageRoute<dynamic>(
      builder: (BuildContext context) => page,
      settings: RouteSettings(name: resolved, arguments: settings.arguments),
    );
  }

  Widget _buildSectionPage(ParsedAppRoute parsed) {
    if (parsed.sectionPath == AppRouteNames.dashboard && !parsed.isDetail) {
      return const DashboardScreen();
    }
    if (parsed.sectionPath == AppRouteNames.crops && !parsed.isDetail) {
      return const CropsListScreen();
    }
    if (parsed.sectionPath == AppRouteNames.waterSources && !parsed.isDetail) {
      return const WaterSourcesListScreen();
    }
    if (parsed.sectionPath == AppRouteNames.farmers && !parsed.isDetail) {
      return const FarmersListScreen();
    }
    if (parsed.sectionPath == AppRouteNames.farms && !parsed.isDetail) {
      return const FarmsListScreen();
    }
    return PlaceholderPage(route: parsed);
  }
}
