import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_opacity.dart';
import 'package:tarawa/features/farmers/screens/farmers_list_screen.dart';
import 'package:tarawa/features/shell/app_logo.dart';
import 'package:tarawa/main.dart';
import 'package:tarawa/routes/demo_session.dart';

/// Pumps the signed-in app at an exact surface size.
Future<void> pumpAtSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(TarawaApp(session: DemoSession(signedIn: true)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  testWidgets('phone 360px uses the bottom bar and the drawer', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(360, 800));

    expect(find.byType(NavigationRail), findsNothing);
    // Floating pill bar: five circular destinations, home active (filled).
    // The placeholder header also shows the outlined home icon, so only the
    // filled selected icon is unique to the bar.
    expect(find.byIcon(Icons.home), findsOneWidget);
    // Bottom-bar destinations are identified by their NAV labels: the TAR-05
    // dashboard KPI cards reuse some of the same icons, so icon-only finders
    // are no longer unique (their semantics labels include the value).
    expect(find.bySemanticsLabel('المزارعون'), findsOneWidget);
    expect(find.bySemanticsLabel('المزارع'), findsOneWidget);
    expect(find.byIcon(Icons.eco_outlined), findsOneWidget);
    // The alerts icon appears in the top bar too, so it is not unique.
    expect(find.byIcon(Icons.notifications_outlined), findsWidgets);
    expect(tester.takeException(), isNull);

    // The drawer is the only way to reach non-bottom-bar sections.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    // Real frosted glass: a BackdropFilter blurs the page behind the panel.
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(find.text('المحاصيل'), findsWidgets);
    expect(find.byType(TarawaLogo), findsWidgets);
    expect(tester.takeException(), isNull);

    // Navigating from the drawer closes it and activates the section. The
    // last destination sits below the fold of the lazy drawer list, so scroll
    // it into view before tapping.
    await tester.drag(
      find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات').last);
    await tester.pumpAndSettle();
    expect(find.text('/settings'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom bar tap activates the destination', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(360, 800));

    await tester.tap(find.bySemanticsLabel('المزارعون'));
    await tester.pumpAndSettle();

    expect(find.byType(FarmersListScreen), findsOneWidget);
    // Active state moved: farmers now shows its filled icon in the bar, and
    // the filled home icon is gone (outlined copies remain in the bar and in
    // placeholder headers, so uniqueness is asserted on the filled icons).
    expect(find.byIcon(Icons.people), findsOneWidget);
    expect(find.byIcon(Icons.home), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('glass curved drawer fits 393px and 432px widths', (
    WidgetTester tester,
  ) async {
    for (final double width in <double>[393, 432]) {
      await pumpAtSize(tester, Size(width, 800));

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsOneWidget, reason: 'width $width');
      expect(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
        reason: 'width $width',
      );
      expect(find.byType(TarawaLogo), findsWidgets);
      expect(tester.takeException(), isNull, reason: 'width $width');

      // Close via the barrier and confirm the page is interactable again.
      await tester.tapAt(const Offset(16, 400));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
    }
  });

  testWidgets('drawer glass uses the lighter scrim, larger logo and text', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(360, 800));

    // The barrier behind the frosted glass is lighter than the standard
    // scrim so the backdrop blur stays bright instead of turning grey.
    final Scaffold scaffold = tester.widget<Scaffold>(
      find.byType(Scaffold).first,
    );
    expect(
      scaffold.drawerScrimColor?.a,
      closeTo(AppOpacity.drawerScrim, 0.001),
    );
    expect(AppOpacity.drawerScrim, lessThan(AppOpacity.scrim));

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    // The drawer logo renders the bundled asset larger than before (88px).
    final TarawaLogo logo = tester.widget<TarawaLogo>(
      find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(TarawaLogo),
          )
          .first,
    );
    expect(logo.height, 88);

    // Destination labels use the enlarged 16px style.
    final Text label = tester.widget<Text>(
      find
          .descendant(of: find.byType(Drawer), matching: find.text('المحاصيل'))
          .first,
    );
    expect(label.style?.fontSize, 16);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected drawer pill wraps content, icon flush in corner', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(360, 800));

    // The tile widget is shared by all eleven destinations, so checking the
    // selected state for two different sections covers every drawer button:
    // the pill must shrink-wrap its label instead of filling the row width
    // out to the arc, and the badge must sit in its start corner with no
    // visible margin to the pill border.
    Future<void> checkSelected(
      String label,
      IconData icon,
      IconData inactiveIcon,
    ) async {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      final Finder drawer = find.byType(Drawer);
      final Finder pill = find.ancestor(
        of: find.descendant(of: drawer, matching: find.text(label)),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = widget.decoration;
          return decoration is BoxDecoration &&
              decoration.shape == BoxShape.rectangle &&
              decoration.color == AppColors.mint &&
              decoration.border?.top.color == AppColors.primary;
        }),
      );
      expect(pill, findsOneWidget, reason: label);
      final Rect pillRect = tester.getRect(pill);

      final Finder badge = find.ancestor(
        of: find.descendant(of: drawer, matching: find.byIcon(icon)),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = widget.decoration;
          return decoration is BoxDecoration &&
              decoration.shape == BoxShape.circle &&
              decoration.color == AppColors.mint;
        }),
      );
      expect(badge, findsOneWidget, reason: label);
      final Rect badgeRect = tester.getRect(badge);

      // Icon flush in the pill corner: only the border + xxs start padding
      // separate the badge edge from the pill edge.
      final double cornerGap = pillRect.right - badgeRect.right;
      expect(cornerGap, greaterThan(0), reason: label);
      expect(cornerGap, lessThanOrEqualTo(6), reason: label);

      // The pill shrink-wraps its content; it does not fill the list width.
      final double listWidth = tester
          .getSize(find.descendant(of: drawer, matching: find.byType(ListView)))
          .width;
      expect(pillRect.width, lessThan(listWidth), reason: label);

      // Inactive badges share the active badge's vertical line: the flush
      // corner padding is identical on every row.
      final Finder inactiveBadge = find.ancestor(
        of: find.descendant(of: drawer, matching: find.byIcon(inactiveIcon)),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = widget.decoration;
          return decoration is BoxDecoration &&
              decoration.shape == BoxShape.circle &&
              decoration.color == AppColors.mint;
        }),
      );
      expect(inactiveBadge, findsOneWidget, reason: label);
      expect(
        tester.getRect(inactiveBadge).right,
        closeTo(badgeRect.right, 1.0),
        reason: label,
      );

      // Close the drawer via the barrier for the next selection.
      await tester.tapAt(const Offset(16, 400));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
    }

    await checkSelected('الرئيسية', Icons.home, Icons.people_outlined);

    // Activate a different section from the bottom bar, then re-check: the
    // same corner treatment must apply to whichever row is selected, and
    // inactive badges stay on the same vertical line as the active one.
    await tester.tap(find.bySemanticsLabel('المزارعون'));
    await tester.pumpAndSettle();
    await checkSelected('المزارعون', Icons.people, Icons.home_outlined);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawer scrolls on a short viewport without overlap', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(360, 640));

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Logo and user card stay pinned outside the scrollable list, so the
    // last destination is reached by scrolling the list itself.
    await tester.drag(
      find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات').last);
    await tester.pumpAndSettle();
    expect(find.text('/settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet 768px uses the navigation rail', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(768, 1024));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(TarawaLogo), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop 1280px uses the fixed sidebar with logo', (
    WidgetTester tester,
  ) async {
    await pumpAtSize(tester, const Size(1280, 800));

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(TarawaLogo), findsWidgets);

    // Every destination exists in the sidebar; the last ones are below the
    // fold of the lazy list at 800px height, so scroll them into view first.
    await tester.scrollUntilVisible(
      find.text('المستخدمون'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('المستخدمون'), findsWidgets);
    expect(find.text('النتائج المخبرية'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shell survives 2.0 text scale at phone width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(TarawaApp(session: DemoSession(signedIn: true)));
    await tester.pumpAndSettle();

    // The dashboard screen (TAR-05) and its content remain reachable
    // (scrollable) with no framework overflow at a 2.0 text scale.
    expect(find.text('مرحبًا بك في طراوة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
