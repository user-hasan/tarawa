import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/features/auth/screens/login_screen.dart';
import 'package:tarawa/main.dart';

void main() {
  setUpAll(() async {
    // Arabic (and English) symbols for locale-aware formatting.
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  testWidgets('TARAWA boots past the splash to the login in Arabic RTL', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TarawaApp());
    await tester.pumpAndSettle();

    // Signed out by default: after the one-time splash, the guard lands on
    // the TAR-04 login screen.
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('طراوة'), findsWidgets);
    expect(find.text('تسجيل الدخول'), findsWidgets);

    final BuildContext context = tester.element(find.byType(LoginScreen));

    // The app resolves to Arabic.
    expect(Localizations.localeOf(context).languageCode, 'ar');

    // Arabic renders right-to-left.
    expect(Directionality.of(context), TextDirection.rtl);

    // The first frame completed without framework errors.
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo credentials enter the shell on the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TarawaApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@tarawa.app',
    );
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.widgetWithText(AppButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
