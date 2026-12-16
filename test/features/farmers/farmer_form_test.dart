import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/constants/app_constants.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/features/farmers/models/farmer_form_data.dart';
import 'package:tarawa/features/farmers/screens/farmer_form_screen.dart';
import 'package:tarawa/shared/shared.dart';

/// Host page used so the form has a route underneath it; popping the form
/// returns to this page instead of leaving the navigator empty.
class _FormHost extends StatelessWidget {
  const _FormHost({this.farmerId});

  final String? farmerId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AppButton(
          label: 'فتح النموذج',
          onPressed: () => Navigator.of(context).push<FarmerFormResult>(
            MaterialPageRoute<FarmerFormResult>(
              builder: (BuildContext context) =>
                  FarmerFormScreen(farmerId: farmerId),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _pumpForm(
  WidgetTester tester, {
  required AppStore store,
  String? farmerId,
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
        home: _FormHost(farmerId: farmerId),
      ),
    ),
  );

  await tester.tap(find.text('فتح النموذج'));
  await tester.pumpAndSettle();
}

/// Finds the editable TextField that belongs to the [AppTextField] with
/// [label].
Finder _field(String label) {
  return find.descendant(
    of: find.widgetWithText(AppTextField, label),
    matching: find.byType(TextField),
  );
}

Finder get _saveButton => find.widgetWithText(AppButton, 'حفظ');
Finder get _deleteButton => find.widgetWithText(AppButton, 'حذف');

Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(_saveButton);
  await tester.pumpAndSettle();
  await tester.tap(_saveButton);
  await tester.pumpAndSettle();
}

Future<void> _fillRequiredFields(WidgetTester tester) async {
  await tester.enterText(_field('الاسم الكامل'), 'مزارع جديد');
  await tester.enterText(_field('رقم الهاتف'), '+967771234567');
  await tester.enterText(_field('البريد الإلكتروني'), 'new@tarawa.example');
  await tester.enterText(_field('المنطقة'), 'إب');
}

Farmer _farmerWithoutFarms() {
  return Farmer(
    id: 'farmer-900',
    name: 'مزارع بلا مزارع',
    phone: '+967771000900',
    email: 'free@tarawa.example',
    region: 'عدن',
    joinedAt: DateTime(2024, 5, 1),
  );
}

void main() {
  group('FarmerFormData validators', () {
    test('accepts a complete valid record', () {
      const FarmerFormData data = FarmerFormData(
        name: 'أحمد الحداد',
        phone: '+967771000001',
        email: 'ahmed@tarawa.example',
        region: 'إب',
      );

      expect(data.isValid, isTrue);
      expect(data.validate(), isNull);
    });

    test('rejects short names and malformed phone/email', () {
      expect(FarmerFormData.validateName(''), isNotNull);
      expect(FarmerFormData.validateName('أب'), isNotNull);
      expect(FarmerFormData.validatePhone('123'), isNotNull);
      expect(FarmerFormData.validatePhone('abc12345'), isNotNull);
      expect(FarmerFormData.validateEmail('not-an-email'), isNotNull);
      expect(FarmerFormData.validateRegion('  '), isNotNull);
    });

    test('limits notes length and normalizes empty notes to null', () {
      expect(FarmerFormData.validateNotes('x' * 301), isNotNull);
      expect(FarmerFormData.validateNotes('x' * 300), isNull);

      const FarmerFormData data = FarmerFormData(
        name: '  أحمد  ',
        phone: ' +967771000001 ',
        email: ' ahmed@tarawa.example ',
        region: ' إب ',
        notes: '   ',
      );

      final FarmerFormData clean = data.normalized();
      expect(clean.name, 'أحمد');
      expect(clean.phone, '+967771000001');
      expect(clean.email, 'ahmed@tarawa.example');
      expect(clean.region, 'إب');
      expect(clean.notes, isNull);
    });
  });

  group('FarmerFormScreen', () {
    testWidgets('shows a validation message under every required field', (
      WidgetTester tester,
    ) async {
      await _pumpForm(tester, store: AppStore());

      await _tapSave(tester);

      expect(find.text('الاسم مطلوب'), findsOneWidget);
      expect(find.text('رقم الهاتف مطلوب'), findsOneWidget);
      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
      expect(find.text('المنطقة مطلوبة'), findsOneWidget);
    });

    testWidgets('saving a new farmer adds it to AppStore and pops', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final int before = store.farmerList.length;

      await _pumpForm(tester, store: store);
      await _fillRequiredFields(tester);
      await _tapSave(tester);

      expect(store.farmerList.length, before + 1);
      final Farmer created = store.farmerList.firstWhere(
        (Farmer farmer) => farmer.name == 'مزارع جديد',
      );
      expect(created.phone, '+967771234567');
      expect(created.email, 'new@tarawa.example');
      expect(created.region, 'إب');
      expect(created.id, matches(RegExp(r'^farmer-\d{3}$')));
      expect(
        store.farmerList.where((Farmer farmer) => farmer.id == created.id),
        hasLength(1),
      );
      // Back on the host page.
      expect(find.text('فتح النموذج'), findsOneWidget);
    });

    testWidgets('editing keeps the id and join date', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final Farmer original = store.farmerList.first;

      await _pumpForm(tester, store: store, farmerId: original.id);
      await tester.enterText(_field('الاسم الكامل'), 'اسم بعد التعديل');
      await _tapSave(tester);

      final Farmer updated = store.farmerList.firstWhere(
        (Farmer farmer) => farmer.id == original.id,
      );
      expect(updated.name, 'اسم بعد التعديل');
      expect(updated.joinedAt, original.joinedAt);
      expect(store.farmerList.length, MockSeed.farmers.length);
    });

    testWidgets('cancel leaves AppStore untouched', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final int before = store.farmerList.length;

      await _pumpForm(tester, store: store);
      await tester.enterText(_field('الاسم الكامل'), 'لن يُحفظ');
      await tester.tap(find.widgetWithText(AppButton, 'إلغاء'));
      await tester.pumpAndSettle();

      expect(store.farmerList.length, before);
      expect(find.text('فتح النموذج'), findsOneWidget);
    });

    testWidgets('refuses to delete a farmer that still owns farms', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);
      final String ownerId = store.farmList.first.ownerId;
      final int before = store.farmerList.length;

      await _pumpForm(tester, store: store, farmerId: ownerId);
      await tester.ensureVisible(_deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(_deleteButton);
      await tester.pumpAndSettle();

      expect(find.text('لا يمكن حذف المزارع'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'حسنًا'));
      await tester.pumpAndSettle();

      expect(store.farmerList.length, before);
      expect(
        store.farmerList.any((Farmer farmer) => farmer.id == ownerId),
        isTrue,
      );
    });

    testWidgets('deletes a farmer without farms after confirmation', (
      WidgetTester tester,
    ) async {
      final Farmer free = _farmerWithoutFarms();
      final AppStore store = AppStore(
        farmerRepository: InMemoryFarmerRepository(<Farmer>[free]),
        farmRepository: InMemoryFarmRepository(const <Farm>[]),
      );
      addTearDown(store.dispose);

      await _pumpForm(tester, store: store, farmerId: free.id);
      await tester.ensureVisible(_deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(_deleteButton);
      await tester.pumpAndSettle();

      expect(find.text('حذف المزارع'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'حذف').last);
      await tester.pumpAndSettle();

      expect(store.farmerList, isEmpty);
      expect(find.text('فتح النموذج'), findsOneWidget);
    });

    testWidgets('fits the 360 px layout without overflow', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);

      await _pumpForm(
        tester,
        store: store,
        farmerId: store.farmerList.first.id,
        size: const Size(360, 740),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('تعديل بيانات المزارع'), findsOneWidget);
    });

    testWidgets('shows a not-found state for an unknown farmer', (
      WidgetTester tester,
    ) async {
      final AppStore store = AppStore();
      addTearDown(store.dispose);

      await _pumpForm(tester, store: store, farmerId: 'farmer-999');

      expect(find.text('المزارع غير موجود'), findsOneWidget);
      expect(_saveButton, findsNothing);
    });
  });
}
