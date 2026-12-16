import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/core/constants/app_constants.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/features/shell/app_shell.dart';
import 'package:tarawa/features/water_sources/screens/water_sources_list_screen.dart';
import 'package:tarawa/features/water_sources/widgets/water_source_card.dart';
import 'package:tarawa/features/water_sources/widgets/water_source_status_badge.dart';
import 'package:tarawa/features/water_sources/widgets/water_source_table.dart';
import 'package:tarawa/routes/app_routes.dart';
import 'package:tarawa/routes/demo_session.dart';
import 'package:tarawa/shared/shared.dart';

Future<void> _pumpWaterSourcesScreen(
  WidgetTester tester, {
  required AppStore store,
  Size size = const Size(360, 800),
  double textScale = 1.0,
  bool isLoading = false,
  String? errorMessage,
  VoidCallback? onRetry,
  List<String>? pushedRoutes,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    AppScope(
      store: store,
      child: MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: AppConstants.defaultLocale,
        supportedLocales: AppConstants.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: AppShell(
          session: DemoSession(signedIn: true),
          currentPath: AppRouteNames.waterSources,
          bottomSelectedIndex: 0,
          child: WaterSourcesListScreen(
            isLoading: isLoading,
            errorMessage: errorMessage,
            onRetry: onRetry,
          ),
        ),
        onGenerateRoute: (RouteSettings settings) {
          final String name = settings.name ?? AppRouteNames.waterSources;
          pushedRoutes?.add(name);
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => Scaffold(body: Center(child: Text('route:$name'))),
          );
        },
      ),
    ),
  );
  if (isLoading) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  group('WaterSourcesListScreen', () {
    testWidgets(
      'displays seeded sources, farm, region, last test and status on phone',
      (WidgetTester tester) async {
        final AppStore store = AppStore();
        await _pumpWaterSourcesScreen(
          tester,
          store: store,
          size: const Size(360, 800),
        );

        expect(find.text('مصادر المياه'), findsWidgets);
        expect(find.byType(WaterSourceCard), findsWidgets);
        expect(find.byType(WaterSourceTable), findsNothing);
        expect(find.byType(WaterSourceStatusBadge), findsWidgets);
        expect(find.text('بئر السحول'), findsOneWidget);
        expect(find.textContaining('مزرعة السحول الأولى'), findsWidgets);
        expect(find.textContaining('المنطقة: إب'), findsWidgets);
        expect(find.text('نشط'), findsWidgets);
        expect(find.text('تحت الصيانة'), findsWidgets);
        expect(find.text('غير نشط'), findsWidgets);

        final BuildContext context = tester.element(
          find.byType(WaterSourcesListScreen),
        );
        final String expectedDate = formatWaterSourceTestDate(
          context,
          MockSeed.waterSources.first.lastTestAt!,
        );
        expect(find.textContaining(expectedDate), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows explicit "not tested yet" and unlinked-farm labels when absent',
      (WidgetTester tester) async {
        final AppStore store = AppStore(
          waterSourceRepository: InMemoryWaterSourceRepository(<WaterSource>[
            ...MockSeed.waterSources,
            const WaterSource(
              id: 'ws-untested',
              name: 'بئر بلا فحص',
              type: 'بئر',
              region: 'ذمار',
              status: WaterSourceStatus.active,
            ),
          ]),
        );

        await _pumpWaterSourcesScreen(
          tester,
          store: store,
          size: const Size(360, 800),
        );

        expect(find.text('بئر بلا فحص'), findsOneWidget);
        expect(find.textContaining(waterSourceNoTestLabel), findsOneWidget);
        expect(find.textContaining(waterSourceNoFarmLabel), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'search, status chips, type/region filters, no-results and reset work',
      (WidgetTester tester) async {
        final AppStore store = AppStore();
        await _pumpWaterSourcesScreen(
          tester,
          store: store,
          size: const Size(1280, 800),
        );

        expect(find.byType(WaterSourceTable), findsOneWidget);

        // Filter by status chip.
        await tester.tap(find.widgetWithText(ChoiceChip, 'تحت الصيانة'));
        await tester.pumpAndSettle();
        expect(find.text('قناة ري السحول'), findsOneWidget);
        expect(find.text('بئر السحول'), findsNothing);
        expect(find.textContaining('الفلاتر النشطة'), findsOneWidget);

        // Combine with search that yields no results.
        await tester.enterText(find.byType(TextField), 'مادبا');
        await tester.pumpAndSettle();
        expect(
          find.text('لا توجد مصادر مياه مطابقة لخيارات البحث أو التصفية'),
          findsOneWidget,
        );

        // Reset restores all items.
        await tester.tap(find.text('إعادة تعيين الفلاتر').last);
        await tester.pumpAndSettle();
        expect(find.text('بئر السحول'), findsOneWidget);
        expect(find.text('مضخة وادي الأردن'), findsOneWidget);

        // Filter by type, then region.
        await tester.tap(find.byType(DropdownButtonFormField<String?>).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('بئر').last);
        await tester.pumpAndSettle();
        expect(find.text('بئر السحول'), findsOneWidget);
        expect(find.text('بئر مادبا'), findsOneWidget);
        expect(find.text('قناة ري السحول'), findsNothing);

        await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('مادبا').last);
        await tester.pumpAndSettle();
        expect(find.text('بئر مادبا'), findsOneWidget);
        expect(find.text('بئر السحول'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('empty store shows empty state with working add CTA', (
      WidgetTester tester,
    ) async {
      final List<String> pushed = <String>[];
      final AppStore store = AppStore(
        waterSourceRepository: InMemoryWaterSourceRepository(<WaterSource>[]),
      );

      await _pumpWaterSourcesScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        pushedRoutes: pushed,
      );

      expect(find.text('لا توجد مصادر مياه مسجّلة حاليًا'), findsOneWidget);
      await tester.ensureVisible(find.text('إضافة أول مصدر مياه'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة أول مصدر مياه'));
      await tester.pumpAndSettle();

      expect(pushed, <String>['/water-sources/new']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading and error states render with retry callback', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      await _pumpWaterSourcesScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        isLoading: true,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('جارٍ تحميل مصادر المياه…'), findsOneWidget);

      int retries = 0;
      await _pumpWaterSourcesScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        errorMessage: 'فشل مؤقت في قراءة البيانات',
        onRetry: () => retries++,
      );
      expect(find.text('تعذّر تحميل مصادر المياه'), findsOneWidget);
      expect(find.text('فشل مؤقت في قراءة البيانات'), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping a source opens details route on phone and desktop', (
      WidgetTester tester,
    ) async {
      final List<String> pushedPhone = <String>[];
      final AppStore store = AppStore();

      await _pumpWaterSourcesScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        pushedRoutes: pushedPhone,
      );

      await tester.ensureVisible(find.text('بئر مادبا'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('بئر مادبا'));
      await tester.pumpAndSettle();
      expect(pushedPhone, <String>['/water-sources/ws-005']);

      final List<String> pushedDesktop = <String>[];
      await _pumpWaterSourcesScreen(
        tester,
        store: store,
        size: const Size(1280, 800),
        pushedRoutes: pushedDesktop,
      );
      expect(find.byType(WaterSourceTable), findsOneWidget);
      expect(find.byType(WaterSourceCard), findsNothing);

      await tester.tap(find.text('بئر مادبا'));
      await tester.pumpAndSettle();
      expect(pushedDesktop, <String>['/water-sources/ws-005']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reacts immediately when AppStore adds a water source', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      await _pumpWaterSourcesScreen(
        tester,
        store: store,
        size: const Size(1280, 800),
      );

      expect(find.text('عين صعدة'), findsNothing);
      await store.addWaterSource(
        const WaterSource(
          id: 'ws-added',
          name: 'عين صعدة',
          type: 'عين ماء',
          region: 'صعدة',
          status: WaterSourceStatus.active,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('عين صعدة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'survives 360, 768, 1280 and 360 at 2.0 text scale in RTL without overflow',
      (WidgetTester tester) async {
        final AppStore store = AppStore();
        for (final (Size size, double scale) in <(Size, double)>[
          (const Size(360, 800), 1.0),
          (const Size(768, 1024), 1.0),
          (const Size(1280, 800), 1.0),
          (const Size(360, 800), 2.0),
        ]) {
          await _pumpWaterSourcesScreen(
            tester,
            store: store,
            size: size,
            textScale: scale,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'unexpected error at $size with scale $scale',
          );
          expect(
            Directionality.of(
              tester.element(find.byType(WaterSourcesListScreen)),
            ),
            TextDirection.rtl,
          );
        }
      },
    );
  });
}
