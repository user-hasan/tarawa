import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/features/login/login_page.dart';
import 'package:tarawa/main.dart';

void main() {
  setUpAll(() async {
    // Arabic (and English) symbols for locale-aware formatting.
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  testWidgets('TARAWA boots to the demo login in Arabic RTL', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TarawaApp());
    await tester.pumpAndSettle();

    // Signed out by default: the guard sends the initial dashboard route to
    // the TAR-02 demo login page.
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('طراوة'), findsWidgets);
    expect(find.text('تسجيل دخول تجريبي'), findsOneWidget);

    final BuildContext context = tester.element(find.byType(LoginPage));

    // The app resolves to Arabic.
    expect(Localizations.localeOf(context).languageCode, 'ar');

    // Arabic renders right-to-left.
    expect(Directionality.of(context), TextDirection.rtl);

    // The first frame completed without framework errors.
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo login enters the shell on the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TarawaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول كمستخدم تجريبي'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsNothing);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
