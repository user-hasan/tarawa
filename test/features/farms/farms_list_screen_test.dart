import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/constants/app_constants.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/features/farms/data/farm_repository.dart';
import 'package:tarawa/features/farms/models/farm.dart';
import 'package:tarawa/features/farms/screens/farms_list_screen.dart';
import 'package:tarawa/features/farms/widgets/farm_table.dart';
import 'package:tarawa/shared/state/app_scope.dart';
import 'package:tarawa/shared/state/app_store.dart';

Future<void> _pumpFarms(
  WidgetTester tester, {
  required AppStore store,
  Size size = const Size(360, 800),
  double textScale = 1.0,
  List<String>? pushedRoutes,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    AppScope(
      store: store,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: AppConstants.defaultLocale,
        supportedLocales: AppConstants.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        onGenerateRoute: (RouteSettings settings) {
          if (settings.name != null && settings.name != '/') {
            pushedRoutes?.add(settings.name!);
            return MaterialPageRoute<void>(
              builder: (_) => Scaffold(body: Text('route:${settings.name}')),
            );
          }
          return null;
        },
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: const Scaffold(body: FarmsListScreen()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FarmsListScreen renders hero, KPI strip, and seeded farms', (
    WidgetTester tester,
  ) async {
    final AppStore store = AppStore();
    await _pumpFarms(tester, store: store);

    expect(find.text('المزارع'), findsOneWidget);
    expect(find.text('إضافة مزرعة'), findsOneWidget);
    expect(find.text('${store.farmList.length} مزرعة'), findsOneWidget);
    expect(find.text(store.farmList.first.name), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FarmsListScreen KPI filter, search, and clear filters work', (
    WidgetTester tester,
  ) async {
    final AppStore store = AppStore();
    await _pumpFarms(tester, store: store);

    await tester.enterText(find.byType(TextField), 'لا_يوجد_نتائج_xyz');
    await tester.pumpAndSettle();
    expect(find.text('مسح الفلاتر'), findsWidgets);

    await tester.tap(find.text('مسح الفلاتر').first);
    await tester.pumpAndSettle();
    expect(find.text(store.farmList.first.name), findsOneWidget);
  });

  testWidgets('FarmsListScreen empty store shows empty state CTA', (
    WidgetTester tester,
  ) async {
    final AppStore store = AppStore(
      farmRepository: InMemoryFarmRepository(const <Farm>[]),
    );
    final List<String> routes = <String>[];
    await _pumpFarms(tester, store: store, pushedRoutes: routes);

    expect(
      find.text('لا توجد مزارع مسجلة بعد. أضف أول مزرعة للبدء.'),
      findsOneWidget,
    );
    await tester.tap(find.text('إضافة مزرعة').last);
    await tester.pumpAndSettle();
    expect(routes, contains('/farms/new'));
  });

  testWidgets(
    'FarmsListScreen survives 360, 768, 1280 and 2.0 text scale RTL',
    (WidgetTester tester) async {
      final AppStore store = AppStore();
      for (final (Size size, double scale, bool expectTable)
          in <(Size, double, bool)>[
            (const Size(360, 800), 1.0, false),
            (const Size(360, 800), 2.0, false),
            (const Size(768, 900), 1.0, false),
            (const Size(1280, 900), 1.0, true),
          ]) {
        await _pumpFarms(tester, store: store, size: size, textScale: scale);
        expect(
          find.byType(FarmTable),
          expectTable ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
