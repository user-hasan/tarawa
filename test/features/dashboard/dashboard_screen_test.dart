import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/features/dashboard/screens/dashboard_screen.dart';
import 'package:tarawa/features/dashboard/widgets/dashboard_kpi_grid.dart';
import 'package:tarawa/features/farmers/screens/farmers_list_screen.dart';
import 'package:tarawa/main.dart';
import 'package:tarawa/routes/demo_session.dart';
import 'package:tarawa/shared/shared.dart';

Future<void> pumpDashboard(
  WidgetTester tester, {
  AppStore? store,
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    TarawaApp(session: DemoSession(signedIn: true), store: store),
  );
  await tester.pumpAndSettle();
}

AppStore emptyStore() => AppStore(
  farmerRepository: InMemoryFarmerRepository(<Farmer>[]),
  farmRepository: InMemoryFarmRepository(<Farm>[]),
  cropRepository: InMemoryCropRepository(<Crop>[]),
  waterSourceRepository: InMemoryWaterSourceRepository(<WaterSource>[]),
  waterTestRepository: InMemoryWaterTestRepository(<WaterTest>[]),
  labResultRepository: InMemoryLabResultRepository(<LabResult>[]),
  alertRepository: InMemoryAlertRepository(<Alert>[]),
  userRepository: InMemoryUserRepository(<User>[]),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  testWidgets('shows hero, KPI grid, summary, chart and feeds', (
    WidgetTester tester,
  ) async {
    await pumpDashboard(tester);

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(DashboardKpiGrid), findsOneWidget);
    expect(find.text('مرحبًا بك في طراوة'), findsOneWidget);
    expect(find.text('المزارعون'), findsWidgets);
    expect(find.text('ملخص جودة المياه'), findsOneWidget);
    expect(find.textContaining('غير معتمدة علميًا'), findsOneWidget);
    expect(find.text('توزيع نتائج الفحوصات'), findsOneWidget);
    expect(find.text('أحدث التنبيهات'), findsOneWidget);
    expect(find.text('آخر الأنشطة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('KPI values come from the store and update after CRUD', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final AppStore store = AppStore();
    await pumpDashboard(tester, store: store);

    final BuildContext context = tester.element(find.byType(DashboardScreen));
    final String eight = formatAppMetric(context, 8);
    expect(find.bySemanticsLabel('المزارعون: $eight'), findsOneWidget);

    await store.addFarmer(
      Farmer(
        id: 'farmer-new',
        name: 'مزارع جديد',
        phone: '+967770000000',
        email: 'new@tarawa.example',
        region: 'إب',
        joinedAt: DateTime(2026, 12, 1),
      ),
    );
    await tester.pumpAndSettle();

    final String nine = formatAppMetric(context, 9);
    expect(find.bySemanticsLabel('المزارعون: $nine'), findsOneWidget);
    expect(find.bySemanticsLabel('المزارعون: $eight'), findsNothing);
    expect(tester.takeException(), isNull);

    handle.dispose();
  });

  testWidgets('tapping a KPI card navigates to its section', (
    WidgetTester tester,
  ) async {
    await pumpDashboard(tester);

    await tester.tap(find.text('المزارعون').first);
    await tester.pumpAndSettle();

    expect(find.byType(FarmersListScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a recent alert opens its detail route', (
    WidgetTester tester,
  ) async {
    await pumpDashboard(tester, size: const Size(1280, 900));

    await tester.scrollUntilVisible(
      find.text('نتيجة مختبر مُبلَّغة لبئر السحول'),
      300,
      scrollable: find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('نتيجة مختبر مُبلَّغة لبئر السحول'));
    await tester.pumpAndSettle();

    expect(find.text('/alerts/alert-010'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty store shows the empty state instead of zeroes', (
    WidgetTester tester,
  ) async {
    await pumpDashboard(tester, store: emptyStore());

    expect(find.textContaining('لا توجد بيانات لعرضها بعد'), findsOneWidget);
    expect(find.byType(DashboardKpiGrid), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard fits 360, 768 and 1280 widths', (
    WidgetTester tester,
  ) async {
    for (final Size size in <Size>[
      const Size(360, 800),
      const Size(768, 1024),
      const Size(1280, 900),
    ]) {
      await pumpDashboard(tester, size: size);
      expect(
        find.byType(DashboardScreen),
        findsOneWidget,
        reason: 'size $size',
      );
      expect(tester.takeException(), isNull, reason: 'size $size');
    }
  });
}
