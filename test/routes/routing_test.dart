import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/features/auth/screens/login_screen.dart';
import 'package:tarawa/features/crops/screens/crops_list_screen.dart';
import 'package:tarawa/features/dashboard/screens/dashboard_screen.dart';
import 'package:tarawa/features/farmers/screens/farmer_details_screen.dart';
import 'package:tarawa/features/farmers/screens/farmers_list_screen.dart';
import 'package:tarawa/features/farms/screens/farms_list_screen.dart';
import 'package:tarawa/features/shell/app_shell.dart';
import 'package:tarawa/features/water_sources/screens/water_sources_list_screen.dart';
import 'package:tarawa/main.dart';
import 'package:tarawa/routes/app_routes.dart';
import 'package:tarawa/routes/demo_session.dart';
import 'package:tarawa/routes/not_found_page.dart';
import 'package:tarawa/routes/placeholder_page.dart';
import 'package:tarawa/routes/route_guard.dart';
import 'package:tarawa/shared/shared.dart';

/// Pumps the real app at a phone-sized surface with the given session.
Future<void> pumpApp(
  WidgetTester tester, {
  required DemoSession session,
  AppStore? store,
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(TarawaApp(session: session, store: store));
  await tester.pumpAndSettle();
}

NavigatorState navigatorOf(WidgetTester tester) {
  return tester.state<NavigatorState>(find.byType(Navigator).first);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  group('RouteGuard policy', () {
    test('signed-out sessions are redirected to login', () {
      final DemoSession session = DemoSession();
      expect(RouteGuard.resolve('/dashboard', session), '/login');
      expect(RouteGuard.resolve('/farmers/42', session), '/login');
      expect(RouteGuard.resolve('/login', session), '/login');
      expect(RouteGuard.isProtected('/users'), isTrue);
      expect(RouteGuard.isPublic('/login'), isTrue);
    });

    test('signed-in sessions pass through and leave login', () {
      final DemoSession session = DemoSession(signedIn: true);
      expect(RouteGuard.resolve('/farms', session), '/farms');
      expect(RouteGuard.resolve('/unknown', session), '/unknown');
      expect(RouteGuard.resolve('/login', session), '/dashboard');
    });
  });

  group('parseAppRoute', () {
    test('parses sections and detail ids', () {
      expect(parseAppRoute('/farmers').isKnown, isTrue);
      expect(parseAppRoute('/farmers').id, isNull);

      final ParsedAppRoute detail = parseAppRoute('/farmers/42');
      expect(detail.isKnown, isTrue);
      expect(detail.id, '42');
      expect(detail.sectionPath, '/farmers');

      expect(parseAppRoute('/water-sources/7').id, '7');
    });

    test('rejects unknown and malformed paths', () {
      expect(parseAppRoute('/nope').isKnown, isFalse);
      expect(parseAppRoute('/reports/1').isKnown, isFalse);
      expect(parseAppRoute('/farmers/1/extra').isKnown, isFalse);
      expect(parseAppRoute('/login/extra').isKnown, isFalse);
      expect(parseAppRoute('/').isKnown, isFalse);
    });
  });

  testWidgets('signed-out start lands on login, never the dashboard', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession());

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(PlaceholderPage), findsNothing);
    expect(find.byType(AppShell), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guard blocks deep links while signed out', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession());

    navigatorOf(tester).pushNamed('/users');
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(PlaceholderPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo login opens the dashboard inside the shell', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession());

    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@tarawa.app',
    );
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.text('تسجيل الدخول').last);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed-in session can open protected routes directly', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession(signedIn: true));

    navigatorOf(tester).pushNamed('/water-tests/9');
    await tester.pumpAndSettle();

    expect(find.text('/water-tests/9'), findsOneWidget);
    expect(find.text('معرّف تجريبي: 9'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail opens from a section and back returns to it', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession(signedIn: true));

    navigatorOf(tester).pushNamed('/water-tests');
    await tester.pumpAndSettle();
    expect(find.text('/water-tests'), findsOneWidget);

    await tester.tap(find.text('فتح صفحة تفاصيل تجريبية'));
    await tester.pumpAndSettle();
    expect(find.text('/water-tests/demo-1'), findsOneWidget);
    expect(navigatorOf(tester).canPop(), isTrue);

    await tester.tap(find.text('العودة'));
    await tester.pumpAndSettle();
    expect(find.text('/water-tests'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown routes show NotFound and can go home', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession(signedIn: true));

    navigatorOf(tester).pushNamed('/does-not-exist');
    await tester.pumpAndSettle();

    expect(find.byType(NotFoundPage), findsOneWidget);
    expect(find.text('الصفحة غير موجودة'), findsOneWidget);

    await tester.tap(find.text('الذهاب إلى الرئيسية').first);
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every registered section route resolves', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, session: DemoSession(signedIn: true));

    for (final AppDestination destination in appDestinations) {
      navigatorOf(tester).pushNamed(destination.path);
      await tester.pumpAndSettle();
      if (destination.path == AppRouteNames.dashboard) {
        // TAR-05: the dashboard renders its real screen, not a placeholder.
        expect(
          find.byType(DashboardScreen),
          findsOneWidget,
          reason: destination.path,
        );
      } else if (destination.path == AppRouteNames.crops) {
        expect(find.byType(CropsListScreen), findsOneWidget);
        expect(find.byType(PlaceholderPage), findsNothing);
        expect(find.text('المحاصيل الزراعية'), findsOneWidget);
      } else if (destination.path == AppRouteNames.waterSources) {
        expect(find.byType(WaterSourcesListScreen), findsOneWidget);
        expect(find.byType(PlaceholderPage), findsNothing);
        expect(find.text('مصادر المياه'), findsWidgets);
      } else if (destination.path == AppRouteNames.farmers) {
        expect(find.byType(FarmersListScreen), findsOneWidget);
        expect(find.byType(PlaceholderPage), findsNothing);
        expect(find.text('إدارة المزارعين'), findsWidgets);
      } else if (destination.path == AppRouteNames.farms) {
        expect(find.byType(FarmsListScreen), findsOneWidget);
        expect(find.byType(PlaceholderPage), findsNothing);
        expect(find.text('المزارع'), findsWidgets);
      } else {
        expect(
          find.byType(PlaceholderPage),
          findsOneWidget,
          reason: destination.path,
        );
        expect(find.text(destination.path), findsOneWidget);
      }
      navigatorOf(tester).pop();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'crops route renders CropsListScreen backed by AppScope and keeps detail placeholder',
    (WidgetTester tester) async {
      await pumpApp(tester, session: DemoSession(signedIn: true));

      navigatorOf(tester).pushNamed(AppRouteNames.crops);
      await tester.pumpAndSettle();

      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(CropsListScreen), findsOneWidget);
      expect(find.text('المحاصيل الزراعية'), findsOneWidget);
      expect(find.text('بن يمني'), findsOneWidget);

      navigatorOf(tester).pushNamed('${AppRouteNames.crops}/crop-1');
      await tester.pumpAndSettle();

      expect(find.byType(PlaceholderPage), findsOneWidget);
      expect(find.text('/crops/crop-1'), findsOneWidget);

      navigatorOf(tester).pop();
      await tester.pumpAndSettle();
      expect(find.byType(CropsListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'farmer details route renders standalone details page and back returns to list',
    (WidgetTester tester) async {
      await pumpApp(tester, session: DemoSession(signedIn: true));

      navigatorOf(tester).pushNamed(AppRouteNames.farmers);
      await tester.pumpAndSettle();
      expect(find.byType(FarmersListScreen), findsOneWidget);

      navigatorOf(tester).pushNamed('${AppRouteNames.farmers}/farmer-001');
      await tester.pumpAndSettle();

      expect(find.byType(FarmerDetailsScreen), findsOneWidget);
      expect(find.text('أحمد الحداد'), findsWidgets);

      navigatorOf(tester).pop();
      await tester.pumpAndSettle();
      expect(find.byType(FarmersListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('logout from the user menu returns to login', (
    WidgetTester tester,
  ) async {
    final DemoSession session = DemoSession(signedIn: true);
    await pumpApp(tester, session: session);

    await tester.tap(find.byType(CircleAvatar).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج').last);
    await tester.pumpAndSettle();

    expect(session.isSignedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
