import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_sizes.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';

import 'harness.dart';

void main() {
  group('Form components', () {
    testWidgets('buttons render every variant and fire only when enabled', (
      WidgetTester tester,
    ) async {
      int filled = 0;
      int outlined = 0;
      int text = 0;

      await tester.pumpWidget(
        harness(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppButton(label: 'إجراء أساسي', onPressed: () => filled++),
              const SizedBox(height: 8),
              AppButton(
                label: 'إجراء ثانوي',
                variant: AppButtonVariant.outlined,
                onPressed: () => outlined++,
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'إجراء نصي',
                variant: AppButtonVariant.text,
                onPressed: () => text++,
              ),
              const SizedBox(height: 8),
              const AppButton(label: 'معطل', onPressed: null),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('إجراء أساسي'));
      await tester.tap(find.text('إجراء ثانوي'));
      await tester.tap(find.text('إجراء نصي'));
      await tester.pumpAndSettle();

      expect(filled, 1);
      expect(outlined, 1);
      expect(text, 1);

      // The theme guarantees a 48px touch target.
      expect(
        tester.getSize(find.byType(FilledButton).first).height,
        greaterThanOrEqualTo(AppSizes.touchTarget),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('button labels inherit the variant foreground colour', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppButton(label: 'أساسي', onPressed: () {}),
              AppButton(
                label: 'ثانوي',
                variant: AppButtonVariant.outlined,
                onPressed: () {},
              ),
              AppButton(
                label: 'خطر',
                variant: AppButtonVariant.danger,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      Color? labelColor(String text) {
        final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
          find.text(text),
        );
        return paragraph.text.style?.color;
      }

      // Filled and danger buttons put onPrimary text on their dark surface;
      // outlined puts primary on the page surface.
      expect(labelColor('أساسي'), AppColors.onPrimary);
      expect(labelColor('خطر'), AppColors.onPrimary);
      expect(labelColor('ثانوي'), AppColors.primary);
      expect(tester.takeException(), isNull);
    });

    testWidgets('danger button resolves the destructive style', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          AppButton(
            label: 'حذف نهائي',
            variant: AppButtonVariant.danger,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final FilledButton button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'حذف نهائي'),
      );
      expect(
        button.style!.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.danger,
      );
      expect(
        button.style!.backgroundColor!.resolve(<WidgetState>{
          WidgetState.disabled,
        }),
        AppColors.disabled,
      );
    });

    testWidgets('loading button shows a spinner and ignores taps', (
      WidgetTester tester,
    ) async {
      int calls = 0;
      await tester.pumpWidget(
        harness(
          AppButton(label: 'حفظ', isLoading: true, onPressed: () => calls++),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      await tester.pump();
      expect(calls, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading button keeps its label and disables semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(AppButton(label: 'حفظ', isLoading: true, onPressed: () {})),
      );
      await tester.pump();

      // The visible label is hidden while loading, so the widget must supply
      // the fallback name itself.
      final Finder name = find.bySemanticsLabel('حفظ');
      expect(name, findsOneWidget);

      final SemanticsNode node = tester.getSemantics(name);
      expect(node.label, 'حفظ');
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      // Exactly one node: the visual button is excluded while loading.
      expect(node.childrenCount, 0);

      handle.dispose();
    });

    testWidgets('explicit semantics label replaces the loading button name', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          AppButton(
            label: 'حفظ',
            semanticsLabel: 'حفظ القياس',
            isLoading: true,
            onPressed: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.bySemanticsLabel('حفظ القياس'), findsOneWidget);
      expect(find.bySemanticsLabel('حفظ'), findsNothing);

      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('حفظ القياس'),
      );
      expect(node.label, 'حفظ القياس');
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      expect(node.childrenCount, 0);

      handle.dispose();
    });

    testWidgets('custom semantics label does not duplicate the button name', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          AppButton(
            label: 'حفظ',
            semanticsLabel: 'حفظ القياس',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('حفظ القياس'), findsOneWidget);
      expect(find.bySemanticsLabel('حفظ'), findsNothing);

      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('حفظ القياس'),
      );
      expect(node.label, 'حفظ القياس');
      expect(node.flagsCollection.isEnabled, Tristate.isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(node.childrenCount, 0);

      handle.dispose();
    });

    testWidgets('expanded button fills the available width', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: AppButton(label: 'متابعة', expand: true, onPressed: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(AppButton)).width, 300);
    });

    testWidgets(
      'text field validates, focuses and respects the disabled state',
      (WidgetTester tester) async {
        final GlobalKey<FormState> key = GlobalKey<FormState>();
        final FocusNode focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          harness(
            Form(
              key: key,
              child: AppTextField(
                label: 'اسم المزرعة',
                helperText: 'نص مساعد',
                focusNode: focusNode,
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return 'هذا الحقل مطلوب';
                  }
                  return null;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(key.currentState!.validate(), isFalse);
        await tester.pumpAndSettle();
        expect(find.text('هذا الحقل مطلوب'), findsOneWidget);

        await tester.tap(find.byType(TextFormField));
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);

        await tester.pumpWidget(
          harness(const AppTextField(label: 'معطل', enabled: false)),
        );
        await tester.pumpAndSettle();
        final TextFormField disabled = tester.widget<TextFormField>(
          find.byType(TextFormField),
        );
        expect(disabled.enabled, isFalse);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('search field clears its text and reports onClear', (
      WidgetTester tester,
    ) async {
      final TextEditingController controller = TextEditingController(
        text: 'مياه',
      );
      addTearDown(controller.dispose);
      int cleared = 0;

      await tester.pumpWidget(
        harness(
          AppSearchField(controller: controller, onClear: () => cleared++),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(controller.text, isEmpty);
      expect(cleared, 1);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tab moves focus from the field to the next action', (
      WidgetTester tester,
    ) async {
      final FocusNode fieldNode = FocusNode();
      addTearDown(fieldNode.dispose);

      await tester.pumpWidget(
        harness(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(label: 'الاسم', focusNode: fieldNode),
              AppButton(label: 'متابعة', onPressed: () {}),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      fieldNode.requestFocus();
      await tester.pump();
      expect(fieldNode.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(fieldNode.hasFocus, isFalse);
      expect(FocusManager.instance.primaryFocus, isNotNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disabled buttons expose disabled semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(const AppButton(label: 'حفظ', onPressed: null)),
      );
      await tester.pumpAndSettle();

      final SemanticsNode node = tester.getSemantics(find.byType(FilledButton));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);

      handle.dispose();
    });

    testWidgets('forms survive 360px at 2.0 text scale', (
      WidgetTester tester,
    ) async {
      setPhoneSize(tester);

      const String longLabel =
          'اسم المزرعة أو موقع القطاع الزراعي التابع لمحطة المراقبة';

      await tester.pumpWidget(
        harness(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const AppTextField(
                label: longLabel,
                hint: 'اكتب الاسم الكامل',
                helperText: 'يظهر الاسم في تقرير القياس',
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: longLabel,
                expand: true,
                icon: Icons.save_outlined,
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              const AppSearchField(hintText: 'ابحث في القياسات'),
            ],
          ),
          textScale: 2.0,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        Directionality.of(tester.element(find.byType(AppSearchField))),
        TextDirection.rtl,
      );
    });
  });
}
