import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/core/constants/app_constants.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/features/crops/data/crop_media.dart';
import 'package:tarawa/features/crops/screens/crops_list_screen.dart';
import 'package:tarawa/features/crops/widgets/crop_card.dart';
import 'package:tarawa/features/crops/widgets/crop_status_badge.dart';
import 'package:tarawa/features/crops/widgets/crop_table.dart';
import 'package:tarawa/features/crops/widgets/crop_thumbnail.dart';
import 'package:tarawa/features/shell/app_shell.dart';
import 'package:tarawa/routes/app_routes.dart';
import 'package:tarawa/routes/demo_session.dart';
import 'package:tarawa/shared/shared.dart';

Future<void> _pumpCropsScreen(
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
          currentPath: AppRouteNames.crops,
          bottomSelectedIndex: 3,
          child: CropsListScreen(
            isLoading: isLoading,
            errorMessage: errorMessage,
            onRetry: onRetry,
          ),
        ),
        onGenerateRoute: (RouteSettings settings) {
          final String name = settings.name ?? AppRouteNames.crops;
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

  group('CropsListScreen', () {
    testWidgets(
      'displays seeded crops, farm, water source, date, and status badges on phone',
      (WidgetTester tester) async {
        final AppStore store = AppStore();
        await _pumpCropsScreen(
          tester,
          store: store,
          size: const Size(360, 800),
        );

        expect(find.text('المحاصيل الزراعية'), findsOneWidget);
        expect(find.byType(CropCard), findsWidgets);
        expect(find.byType(CropTable), findsNothing);
        expect(find.byType(CropStatusBadge), findsWidgets);
        expect(find.text('بن يمني'), findsOneWidget);
        expect(find.textContaining('مزرعة السحول الأولى'), findsWidgets);
        expect(find.textContaining('بئر السحول'), findsWidgets);
        expect(find.text('قيد النمو'), findsWidgets);
        expect(find.text('تم الحصاد'), findsWidgets);
        expect(find.text('معرّض للخطر'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('hides crops whose farm does not exist in AppStore', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore(
        cropRepository: InMemoryCropRepository(<Crop>[
          MockSeed.crops.first,
          Crop(
            id: 'crop-invalid',
            name: 'محصول مخفي',
            type: 'قمح',
            farmId: 'farm-999',
            plantedAt: DateTime(2026, 4, 10),
            status: CropStatus.growing,
          ),
        ]),
      );

      await _pumpCropsScreen(tester, store: store, size: const Size(1280, 800));

      expect(find.text('بن يمني'), findsOneWidget);
      expect(find.text('محصول مخفي'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'search, status chip, type/farm filters, no-results and reset all work',
      (WidgetTester tester) async {
        final AppStore store = AppStore();
        await _pumpCropsScreen(
          tester,
          store: store,
          size: const Size(1280, 800),
        );

        // Filter by status chip.
        await tester.tap(find.widgetWithText(ChoiceChip, 'معرّض للخطر'));
        await tester.pumpAndSettle();
        expect(find.text('زيتون مادبا'), findsOneWidget);
        expect(find.text('نخيل حضرموت'), findsOneWidget);
        expect(find.text('بن يمني'), findsNothing);

        // Combine with search that yields no results.
        await tester.enterText(find.byType(TextField), 'طماطم');
        await tester.pumpAndSettle();
        expect(
          find.text('لا توجد محاصيل مطابقة لخيارات البحث أو التصفية'),
          findsOneWidget,
        );

        // Reset restores all items.
        await tester.tap(find.text('إعادة تعيين الفلاتر').last);
        await tester.pumpAndSettle();
        expect(find.text('بن يمني'), findsOneWidget);
        expect(find.text('طماطم الأغوار'), findsOneWidget);

        // Filter by type and farm dropdowns.
        await tester.tap(find.byType(DropdownButtonFormField<String?>).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('بن').last);
        await tester.pumpAndSettle();
        expect(find.text('بن يمني'), findsOneWidget);
        expect(find.text('بن عربي مدرّج'), findsOneWidget);
        expect(find.text('طماطم الأغوار'), findsNothing);

        await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('مزرعة الحجر المدرّجة').last);
        await tester.pumpAndSettle();
        expect(find.text('بن عربي مدرّج'), findsOneWidget);
        expect(find.text('بن يمني'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('empty store shows empty state with working add CTA', (
      WidgetTester tester,
    ) async {
      final List<String> pushed = <String>[];
      final AppStore store = AppStore(
        cropRepository: InMemoryCropRepository(<Crop>[]),
      );

      await _pumpCropsScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        pushedRoutes: pushed,
      );

      expect(find.text('لا توجد محاصيل مسجّلة حاليًا'), findsOneWidget);
      await tester.ensureVisible(find.text('إضافة أول محصول'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة أول محصول'));
      await tester.pumpAndSettle();

      expect(pushed, <String>['/crops/new']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading and error states render with retry callback', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      await _pumpCropsScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        isLoading: true,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('جارٍ تحميل قائمة المحاصيل…'), findsOneWidget);

      int retries = 0;
      await _pumpCropsScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        errorMessage: 'فشل مؤقت في قراءة البيانات',
        onRetry: () => retries++,
      );
      expect(find.text('تعذّر تحميل المحاصيل'), findsOneWidget);
      expect(find.text('فشل مؤقت في قراءة البيانات'), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping crop opens details route on phone and desktop', (
      WidgetTester tester,
    ) async {
      final List<String> pushedPhone = <String>[];
      final AppStore store = AppStore();

      await _pumpCropsScreen(
        tester,
        store: store,
        size: const Size(360, 800),
        pushedRoutes: pushedPhone,
      );

      await tester.ensureVisible(find.text('بطاطس ذمار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('بطاطس ذمار'));
      await tester.pumpAndSettle();
      expect(pushedPhone, <String>['/crops/crop-009']);

      final List<String> pushedDesktop = <String>[];
      await _pumpCropsScreen(
        tester,
        store: store,
        size: const Size(1280, 800),
        pushedRoutes: pushedDesktop,
      );
      expect(find.byType(CropTable), findsOneWidget);
      expect(find.byType(CropCard), findsNothing);

      await tester.tap(find.text('بطاطس ذمار'));
      await tester.pumpAndSettle();
      expect(pushedDesktop, <String>['/crops/crop-009']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reacts immediately when AppStore adds a crop', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      await _pumpCropsScreen(tester, store: store, size: const Size(1280, 800));

      expect(find.text('عنب صعدة'), findsNothing);
      await store.addCrop(
        Crop(
          id: 'crop-added',
          name: 'عنب صعدة',
          type: 'عنب',
          farmId: 'farm-001',
          plantedAt: DateTime(2026, 11, 1),
          status: CropStatus.growing,
          waterSourceId: 'ws-001',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('عنب صعدة'), findsOneWidget);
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
          await _pumpCropsScreen(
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
            Directionality.of(tester.element(find.byType(CropsListScreen))),
            TextDirection.rtl,
          );
        }
      },
    );

    test('CropMedia resolves studio assets for all seeded crops and returns null for unknown types', () {
      for (final Crop seeded in MockSeed.crops) {
        expect(
          CropMedia.assetForCrop(seeded),
          isNotNull,
          reason: '${seeded.name} (${seeded.type}) should resolve an image',
        );
      }

      final Crop unknownCrop = Crop(
        id: 'crop-unknown',
        name: 'سمسم حضرمي',
        type: 'سمسم',
        farmId: 'farm-001',
        plantedAt: DateTime(2026, 6, 1),
        status: CropStatus.growing,
      );
      expect(CropMedia.assetForCrop(unknownCrop), isNull);
    });

    testWidgets(
      'displays crop studio images for matched crops and icon fallback for unmatched crops',
      (WidgetTester tester) async {
        final Crop unmatched = Crop(
          id: 'crop-custom',
          name: 'سمسم الوادي',
          type: 'سمسم',
          farmId: 'farm-001',
          plantedAt: DateTime(2026, 6, 1),
          status: CropStatus.growing,
          waterSourceId: 'ws-001',
        );
        final AppStore store = AppStore(
          cropRepository: InMemoryCropRepository(<Crop>[
            MockSeed.crops.first,
            unmatched,
          ]),
        );

        await _pumpCropsScreen(
          tester,
          store: store,
          size: const Size(360, 800),
        );

        expect(find.byType(GlassCard), findsOneWidget);
        expect(find.byType(SoftCard), findsOneWidget);
        expect(find.byType(CropThumbnail), findsNWidgets(2));
        expect(
          find.descendant(
            of: find.byType(CropThumbnail).first,
            matching: find.byType(Image),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(CropThumbnail).last,
            matching: find.byIcon(Icons.eco_outlined),
          ),
          findsOneWidget,
        );

        // Verify desktop CropTable renders studio thumbnail and fallback too.
        await _pumpCropsScreen(
          tester,
          store: store,
          size: const Size(1280, 800),
        );
        expect(find.byType(CropTable), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(CropTable),
            matching: find.byType(Image),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.descendant(
              of: find.byType(CropTable),
              matching: find.byType(CropThumbnail),
            ),
            matching: find.byIcon(Icons.eco_outlined),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'summary KPI cards have identical height on phone and filter on tap',
      (WidgetTester tester) async {
        final AppStore store = AppStore();
        await _pumpCropsScreen(
          tester,
          store: store,
          size: const Size(360, 800),
        );

        final List<String> labels = <String>[
          'إجمالي المحاصيل',
          'قيد النمو',
          'تم الحصاد',
          'معرّضة للخطر',
        ];
        final List<double> heights = labels.map((String label) {
          final Finder card = find
              .ancestor(
                of: find.text(label),
                matching: find.byType(ConstrainedBox),
              )
              .first;
          return tester.getSize(card).height;
        }).toList();

        expect(heights.toSet().length, 1, reason: 'KPI card heights: $heights');

        await tester.tap(find.text('معرّضة للخطر'));
        await tester.pumpAndSettle();
        expect(find.text('زيتون مادبا'), findsOneWidget);
        expect(find.text('نخيل حضرموت'), findsOneWidget);
        expect(find.text('بن يمني'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
