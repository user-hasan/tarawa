import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/constants/app_constants.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/features/farmers/models/farmer.dart';
import 'package:tarawa/features/farmers/widgets/farmer_card.dart';
import 'package:tarawa/features/farmers/widgets/farmer_table.dart';

final Farmer _farmer = Farmer(
  id: 'farmer-001',
  name: 'أحمد الحداد',
  phone: '+967771000001',
  email: 'ahmed@tarawa.example',
  region: 'إب',
  joinedAt: DateTime(2024, 1, 1),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: AppConstants.defaultLocale,
      supportedLocales: AppConstants.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('FarmerCard actions', () {
    testWidgets('hides the overflow menu when no actions are passed', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        FarmerCard(farmer: _farmer, farmsCount: 2, isActive: true),
      );

      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('fires edit and delete callbacks from the overflow menu', (
      WidgetTester tester,
    ) async {
      int edits = 0;
      int deletes = 0;

      await _pump(
        tester,
        FarmerCard(
          farmer: _farmer,
          farmsCount: 2,
          isActive: true,
          onEdit: () => edits++,
          onDelete: () => deletes++,
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text('تعديل'), findsOneWidget);
      expect(find.text('حذف'), findsOneWidget);

      await tester.tap(find.text('تعديل'));
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(deletes, 0);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      expect(deletes, 1);
    });

    testWidgets('does not overflow at 360 px with a long Arabic name', (
      WidgetTester tester,
    ) async {
      final Farmer longName = Farmer(
        id: 'farmer-777',
        name: 'مزارع باسم طويل جدًا لاختبار التجاوز على الشاشات الصغيرة',
        phone: '+967771000777',
        email: 'long@tarawa.example',
        region: 'الحديدة',
        joinedAt: DateTime(2024, 3, 1),
      );

      await _pump(
        tester,
        FarmerCard(
          farmer: longName,
          farmsCount: 0,
          isActive: false,
          onEdit: () {},
          onDelete: () {},
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('FarmerTable actions', () {
    testWidgets('renders the actions column and fires edit', (
      WidgetTester tester,
    ) async {
      Farmer? edited;

      await _pump(
        tester,
        FarmerTable(
          farmers: <Farmer>[_farmer],
          farmsCountByFarmerId: const <String, int>{'farmer-001': 2},
          onSelect: (Farmer farmer) {},
          onEdit: (Farmer farmer) => edited = farmer,
          onDelete: (Farmer farmer) {},
        ),
        size: const Size(1280, 900),
      );

      expect(find.text('إجراءات'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تعديل'));
      await tester.pumpAndSettle();

      expect(edited?.id, 'farmer-001');
    });

    testWidgets('keeps the TAR-06 columns when no actions are passed', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        FarmerTable(
          farmers: <Farmer>[_farmer],
          farmsCountByFarmerId: const <String, int>{'farmer-001': 2},
          onSelect: _noop,
        ),
        size: const Size(1280, 900),
      );

      expect(find.text('إجراءات'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });
  });
}

void _noop(Farmer farmer) {}
