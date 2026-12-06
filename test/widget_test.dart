import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/main.dart';

void main() {
  setUpAll(() async {
    // Arabic date symbols are required by the bootstrap screen's formatter.
    await initializeDateFormatting('ar');
  });

  testWidgets('TARAWA boots with the Arabic locale and RTL direction', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TarawaApp());
    await tester.pumpAndSettle();

    // The Arabic application name is rendered.
    expect(find.text('طراوة'), findsOneWidget);

    final BuildContext context = tester.element(find.byType(Scaffold));

    // The app resolves to Arabic.
    expect(Localizations.localeOf(context).languageCode, 'ar');

    // Arabic renders right-to-left.
    expect(Directionality.of(context), TextDirection.rtl);

    // The first frame completed without framework errors.
    expect(tester.takeException(), isNull);
  });

  testWidgets('TARAWA shows Arabic-formatted date and number samples', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TarawaApp());
    await tester.pumpAndSettle();

    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('العربية (RTL)'), findsOneWidget);
    expect(find.text('التاريخ'), findsOneWidget);
    expect(find.text('تنسيق الأرقام'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
