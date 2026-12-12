import 'package:flutter/material.dart';

/// Canonical TARAWA route paths (TAR-02).
///
/// This is the single registry every navigation surface (bottom bar, rail,
/// sidebar, drawer) reads from, so a destination can never drift between the
/// shell and the router.
abstract final class AppRouteNames {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String farmers = '/farmers';
  static const String farms = '/farms';
  static const String crops = '/crops';
  static const String waterSources = '/water-sources';
  static const String waterTests = '/water-tests';
  static const String labResults = '/lab-results';
  static const String alerts = '/alerts';
  static const String reports = '/reports';
  static const String users = '/users';
  static const String settings = '/settings';
}

/// One navigable destination in the app shell.
class AppDestination {
  const AppDestination({
    required this.path,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.selectedIcon,
  });

  /// Canonical section path, e.g. `/farmers`.
  final String path;

  /// Full Arabic label used in the sidebar, drawer and top bar.
  final String label;

  /// Compact label for the phone bottom bar, where five always-visible labels
  /// must fit in 360px without clipping.
  final String shortLabel;

  final IconData icon;
  final IconData selectedIcon;
}

/// Every main destination, in shell order.
const List<AppDestination> appDestinations = <AppDestination>[
  AppDestination(
    path: AppRouteNames.dashboard,
    label: 'الرئيسية',
    shortLabel: 'الرئيسية',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  AppDestination(
    path: AppRouteNames.farmers,
    label: 'المزارعون',
    shortLabel: 'المزارعون',
    icon: Icons.people_outlined,
    selectedIcon: Icons.people,
  ),
  AppDestination(
    path: AppRouteNames.farms,
    label: 'المزارع',
    shortLabel: 'المزارع',
    icon: Icons.agriculture_outlined,
    selectedIcon: Icons.agriculture,
  ),
  AppDestination(
    path: AppRouteNames.crops,
    label: 'المحاصيل',
    shortLabel: 'المحاصيل',
    icon: Icons.eco_outlined,
    selectedIcon: Icons.eco,
  ),
  AppDestination(
    path: AppRouteNames.waterSources,
    label: 'مصادر المياه',
    shortLabel: 'المصادر',
    icon: Icons.waves_outlined,
    selectedIcon: Icons.waves,
  ),
  AppDestination(
    path: AppRouteNames.waterTests,
    label: 'فحوصات المياه',
    shortLabel: 'الفحوصات',
    icon: Icons.water_drop_outlined,
    selectedIcon: Icons.water_drop,
  ),
  AppDestination(
    path: AppRouteNames.labResults,
    label: 'النتائج المخبرية',
    shortLabel: 'المخبرية',
    icon: Icons.biotech_outlined,
    selectedIcon: Icons.biotech,
  ),
  AppDestination(
    path: AppRouteNames.alerts,
    label: 'التنبيهات',
    shortLabel: 'التنبيهات',
    icon: Icons.notifications_outlined,
    selectedIcon: Icons.notifications,
  ),
  AppDestination(
    path: AppRouteNames.reports,
    label: 'التقارير',
    shortLabel: 'التقارير',
    icon: Icons.assessment_outlined,
    selectedIcon: Icons.assessment,
  ),
  AppDestination(
    path: AppRouteNames.users,
    label: 'المستخدمون',
    shortLabel: 'المستخدمون',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
  ),
  AppDestination(
    path: AppRouteNames.settings,
    label: 'الإعدادات',
    shortLabel: 'الإعدادات',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  ),
];

/// The five destinations pinned to the phone bottom navigation bar.
///
/// Everything else stays one tap away in the drawer, exactly as specified for
/// the <600px layout.
const List<String> bottomBarPaths = <String>[
  AppRouteNames.dashboard,
  AppRouteNames.farmers,
  AppRouteNames.farms,
  AppRouteNames.crops,
  AppRouteNames.alerts,
];

/// Bottom-bar destinations in display order.
List<AppDestination> get bottomBarDestinations => <AppDestination>[
  for (final String path in bottomBarPaths) destinationForPath(path)!,
];

/// Sections that have a `<section>/:id` detail route in TAR-02.
const Set<String> detailSectionPaths = <String>{
  AppRouteNames.farmers,
  AppRouteNames.farms,
  AppRouteNames.crops,
  AppRouteNames.waterSources,
  AppRouteNames.waterTests,
  AppRouteNames.labResults,
  AppRouteNames.alerts,
};

/// Result of parsing a raw route name into a section plus optional id.
class ParsedAppRoute {
  const ParsedAppRoute({
    required this.sectionPath,
    this.id,
    required this.isKnown,
  });

  /// Canonical section path (`/farmers`), or the first segment itself when the
  /// route is unknown.
  final String sectionPath;

  /// Detail identifier for `<section>/:id` routes, otherwise `null`.
  final String? id;

  /// Whether the path matches a registered TAR-02 route.
  final bool isKnown;

  bool get isDetail => id != null;

  /// The [AppDestination] owning this section, if any.
  AppDestination? get destination => destinationForPath(sectionPath);
}

/// Parses `/farmers` and `/farmers/42` style paths.
///
/// Anything else (unknown section, extra segments, detail id on a section
/// without details) is reported as unknown so the router can show the
/// NotFound page instead of guessing.
ParsedAppRoute parseAppRoute(String rawPath) {
  final List<String> segments = rawPath
      .split('/')
      .where((String segment) => segment.isNotEmpty)
      .toList(growable: false);

  if (segments.isEmpty) {
    return const ParsedAppRoute(sectionPath: '/', isKnown: false);
  }

  final String sectionPath = '/${segments.first}';
  final bool sectionKnown =
      appDestinations.any(
        (AppDestination destination) => destination.path == sectionPath,
      ) ||
      sectionPath == AppRouteNames.login;

  if (!sectionKnown) {
    return ParsedAppRoute(sectionPath: sectionPath, isKnown: false);
  }

  if (segments.length == 1) {
    return ParsedAppRoute(sectionPath: sectionPath, isKnown: true);
  }

  if (segments.length == 2 && detailSectionPaths.contains(sectionPath)) {
    return ParsedAppRoute(
      sectionPath: sectionPath,
      id: segments[1],
      isKnown: true,
    );
  }

  return ParsedAppRoute(sectionPath: sectionPath, isKnown: false);
}

/// Finds a destination by its canonical section [path].
AppDestination? destinationForPath(String path) {
  for (final AppDestination destination in appDestinations) {
    if (destination.path == path) {
      return destination;
    }
  }
  return null;
}

/// The section path owning [rawPath] (detail ids stripped).
String sectionPathOf(String rawPath) => parseAppRoute(rawPath).sectionPath;
