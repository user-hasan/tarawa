import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';

import 'harness.dart';

void main() {
  group('Overlay components', () {
    testWidgets('dialog scrolls long content at 360px and 2.0 text scale', (
      WidgetTester tester,
    ) async {
      setPhoneSize(tester);

      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => AppButton(
              label: 'فتح الحوار',
              onPressed: () => showAppDialog<void>(
                context: context,
                builder: (BuildContext dialogContext) => AppDialog(
                  title: 'تفاصيل القياس',
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (int i = 0; i < 30; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'سطر رقم $i من محتوى الحوار الطويل الذي يجب أن يمرر '
                            'دون تجاوز رأسي على الشاشات الصغيرة.',
                          ),
                        ),
                    ],
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          textScale: 2.0,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('فتح الحوار'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      // The content must really scroll, not just overflow-clip.
      final Finder dialogScroll = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollable),
      );
      expect(dialogScroll, findsWidgets);
      final ScrollableState dialogScrollable = tester.state<ScrollableState>(
        dialogScroll.first,
      );
      expect(dialogScrollable.position.maxScrollExtent, greaterThan(0));

      final double before = dialogScrollable.position.pixels;
      await tester.drag(dialogScroll.first, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(dialogScrollable.position.pixels, greaterThan(before));

      expect(
        Directionality.of(tester.element(find.byType(AlertDialog))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('confirmation dialog returns true and false correctly', (
      WidgetTester tester,
    ) async {
      late Future<bool> result;

      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => AppButton(
              label: 'حذف',
              variant: AppButtonVariant.danger,
              onPressed: () {
                result = showAppConfirmationDialog(
                  context,
                  title: 'تأكيد الحذف',
                  message: 'لا يمكن التراجع عن هذه العملية.',
                  confirmLabel: 'تأكيد',
                  cancelLabel: 'إلغاء',
                  destructive: true,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();

      expect(find.text('تأكيد الحذف'), findsOneWidget);
      final TextButton confirm = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'تأكيد'),
      );
      expect(
        confirm.style!.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.danger,
      );

      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);

      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom sheet scrolls long content and follows the keyboard', (
      WidgetTester tester,
    ) async {
      setPhoneSize(tester);

      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => AppButton(
              label: 'فتح اللوحة',
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                builder: (BuildContext sheetContext) => AppBottomSheet(
                  title: 'تفاصيل إضافية',
                  actions: <Widget>[
                    AppButton(
                      label: 'إغلاق',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (int i = 0; i < 40; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'بند رقم $i في لوحة سفلية طويلة تحتوي على نص عربي '
                            'متكرر للتحقق من التمرير عند تكبير الخط.',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          textScale: 2.0,
          viewInsets: const EdgeInsets.only(bottom: 120),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('فتح اللوحة'));
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomSheet), findsOneWidget);

      final Finder sheetScroll = find.descendant(
        of: find.byType(AppBottomSheet),
        matching: find.byType(Scrollable),
      );
      expect(sheetScroll, findsWidgets);
      final ScrollableState sheetScrollable = tester.state<ScrollableState>(
        sheetScroll.first,
      );
      expect(sheetScrollable.position.maxScrollExtent, greaterThan(0));

      final AnimatedPadding padding = tester.widget<AnimatedPadding>(
        find
            .descendant(
              of: find.byType(AppBottomSheet),
              matching: find.byType(AnimatedPadding),
            )
            .first,
      );
      expect(padding.padding, const EdgeInsets.only(bottom: 120));
      expect(tester.takeException(), isNull);
    });

    testWidgets('dialogs still open when motion is reduced', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => AppButton(
              label: 'فتح',
              onPressed: () => showAppDialog<void>(
                context: context,
                builder: (BuildContext dialogContext) => AppDialog(
                  title: 'بدون حركة',
                  content: const Text('محتوى قصير'),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('فتح'));
      await tester.pumpAndSettle();

      expect(find.text('بدون حركة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom sheet padding animation stops with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => AppButton(
              label: 'فتح اللوحة',
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                builder: (BuildContext sheetContext) => const AppBottomSheet(
                  title: 'بدون حركة',
                  child: Text('محتوى قصير'),
                ),
              ),
            ),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('فتح اللوحة'));
      await tester.pumpAndSettle();

      final AnimatedPadding padding = tester.widget<AnimatedPadding>(
        find
            .descendant(
              of: find.byType(AppBottomSheet),
              matching: find.byType(AnimatedPadding),
            )
            .first,
      );
      expect(padding.duration, Duration.zero);
      expect(find.text('بدون حركة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
