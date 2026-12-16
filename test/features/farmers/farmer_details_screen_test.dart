import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/constants/app_constants.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/features/farmers/screens/farmer_details_screen.dart';
import 'package:tarawa/shared/shared.dart';

Future<void> _pumpDetails(
  WidgetTester tester, {
  required AppStore store,
  required String farmerId,
  Size size = const Size(900, 1000),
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
        home: FarmerDetailsScreen(farmerId: farmerId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Farmer _farmerWithoutFarms() {
  return Farmer(
    id: 'farmer-900',
    name: 'مزارع بلا مزارع',
    phone: '+967771000900',
    email: 'free@tarawa.example',
    region: 'عدن',
    joinedAt: DateTime(2024, 5, 1),
    notes: 'ملاحظة اختبارية',
  );
}

void main() {
  group('FarmerDetailsScreen', () {
    testWidgets('shows farmer details and linked farms', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final Farmer farmer = store.farmerList.first; // farmer-001 owns farms

      await _pumpDetails(tester, store: store, farmerId: farmer.id);

      expect(find.text(farmer.name), findsWidgets);
      expect(find.text(farmer.phone), findsOneWidget);
      expect(find.text(farmer.email), findsOneWidget);
      expect(find.text(farmer.region), findsWidgets);
      expect(find.text('المزارع المرتبطة'), findsOneWidget);

      final Farm linked = store.farmList.firstWhere(
        (Farm farm) => farm.ownerId == farmer.id,
      );
      expect(find.text(linked.name), findsOneWidget);
    });

    testWidgets('shows empty farms state for a farmer with no farms', (
      WidgetTester tester,
    ) async {
      final Farmer free = _farmerWithoutFarms();
      final AppStore store = AppStore(
        farmerRepository: InMemoryFarmerRepository(<Farmer>[free]),
        farmRepository: InMemoryFarmRepository(const <Farm>[]),
      );
      addTearDown(store.dispose);

      await _pumpDetails(tester, store: store, farmerId: free.id);

      expect(find.text('مزارع بلا مزارع'), findsWidgets);
      expect(find.text('لا توجد مزارع مرتبطة بهذا المزارع.'), findsOneWidget);
      expect(find.text('ملاحظة اختبارية'), findsOneWidget);
    });

    testWidgets('shows not-found state for unknown id', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);

      await _pumpDetails(tester, store: store, farmerId: 'farmer-999');

      expect(find.text('المزارع غير موجود'), findsOneWidget);
      expect(find.text('العودة للقائمة'), findsOneWidget);
    });

    testWidgets('blocks deleting a farmer that owns farms', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final Farmer farmer = store.farmerList.first; // owns a farm
      final int before = store.farmerList.length;

      await _pumpDetails(tester, store: store, farmerId: farmer.id);

      await tester.tap(find.widgetWithText(AppButton, 'حذف'));
      await tester.pumpAndSettle();

      expect(find.text('لا يمكن حذف المزارع'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'حسنًا'));
      await tester.pumpAndSettle();

      expect(store.farmerList.length, before);
    });

    testWidgets('deletes a farmer without farms and pops', (
      WidgetTester tester,
    ) async {
      final Farmer free = _farmerWithoutFarms();
      final AppStore store = AppStore(
        farmerRepository: InMemoryFarmerRepository(<Farmer>[free]),
        farmRepository: InMemoryFarmRepository(const <Farm>[]),
      );
      addTearDown(store.dispose);

      // Push details so we can verify pop.
      tester.view.physicalSize = const Size(900, 1000);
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
            home: Builder(
              builder: (BuildContext context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => FarmerDetailsScreen(farmerId: free.id),
                      ),
                    ),
                    child: const Text('افتح'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('افتح'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(AppButton, 'حذف'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'حذف').last);
      await tester.pumpAndSettle();

      expect(store.farmerList, isEmpty);
      expect(find.text('افتح'), findsOneWidget); // popped back
    });

    testWidgets('fits 360px layout without overflow', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final Farmer farmer = store.farmerList.first;

      await _pumpDetails(
        tester,
        store: store,
        farmerId: farmer.id,
        size: const Size(360, 800),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(farmer.name), findsWidgets);
    });
  });
}
