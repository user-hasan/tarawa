import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_sizes.dart';
import 'package:tarawa/core/theme/components/feedback_theme.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';

import 'harness.dart';

void main() {
  group('Water quality components', () {
    testWidgets('water status card shows label, value, unit and demo badge', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const WaterStatusCard(
            quality: WaterQuality.excellent,
            value: 7.2,
            decimals: 1,
            unit: 'pH',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(WaterStatusCard));
      expect(find.text('ممتازة'), findsOneWidget);
      expect(
        find.text(formatAppMetric(context, 7.2, decimals: 1)),
        findsOneWidget,
      );
      expect(find.text('pH'), findsOneWidget);
      expect(find.text('بيانات تجريبية'), findsNothing);

      await tester.pumpWidget(
        harness(
          const WaterStatusCard(
            quality: WaterQuality.critical,
            value: 9.8,
            unit: 'NTU',
            reason: 'تجاوزت العكارة الحد المسموح به في آخر قياس.',
            isDemo: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('حرجة'), findsOneWidget);
      expect(
        find.text('تجاوزت العكارة الحد المسموح به في آخر قياس.'),
        findsOneWidget,
      );
      expect(find.text('بيانات تجريبية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('unknown quality uses neutral tokens and no severity', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(const WaterStatusCard(quality: WaterQuality.unknown)),
      );
      await tester.pumpAndSettle();

      expect(find.text('غير معروفة'), findsOneWidget);
      expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);

      final Iterable<Container> containers = tester.widgetList<Container>(
        find.byType(Container),
      );
      expect(
        containers.any(
          (Container c) =>
              (c.decoration as BoxDecoration?)?.color == AppColors.surfaceAlt,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('quality gauge paints the status colour and reports value', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          const QualityGauge(
            value: 7.2,
            max: 14,
            decimals: 1,
            unit: 'pH',
            label: 'الحموضة',
            status: AppStatus.success,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(QualityGauge));
      expect(
        find.text(formatAppMetric(context, 7.2, decimals: 1)),
        findsOneWidget,
      );
      expect(find.text('pH'), findsOneWidget);
      expect(find.text('الحموضة'), findsOneWidget);

      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(QualityGauge),
          matching: find.byType(CustomPaint),
        ),
      );
      final QualityGaugePainter painter = paint.painter! as QualityGaugePainter;
      expect(painter.color, AppColors.success);
      expect(painter.progress, closeTo(7.2 / 14, 0.001));

      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('الحموضة')),
      );
      expect(node.getSemanticsData().value, contains('pH'));

      // `max` is a programmer contract: finite and > 0. Every invalid form
      // must fail fast in debug rather than render a misleading gauge.
      for (final num invalidMax in <num>[
        0,
        -1,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          () => QualityGauge(value: 1, max: invalidMax),
          throwsAssertionError,
          reason: 'max = $invalidMax',
        );
      }
      expect(() => QualityGauge(value: 1, max: 14), returnsNormally);

      handle.dispose();
    });

    testWidgets('alert banner maps status colours and supports actions', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      int retries = 0;
      int dismissals = 0;

      await tester.pumpWidget(
        harness(
          AlertBanner(
            status: AppStatus.warning,
            title: 'تحذير',
            message: 'ارتفاع مؤقت في العكارة.',
            semanticsLabel: 'تنبيه جودة المياه',
            action: TextButton(
              onPressed: () => retries++,
              child: const Text('إعادة المحاولة'),
            ),
            onDismiss: () => dismissals++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تحذير'), findsOneWidget);
      expect(find.text('ارتفاع مؤقت في العكارة.'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('تنبيه جودة المياه')),
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);

      final Iterable<Container> containers = tester.widgetList<Container>(
        find.byType(Container),
      );
      expect(
        containers.any(
          (Container c) =>
              (c.decoration as BoxDecoration?)?.color ==
              AppFeedback.statusBackground(AppStatus.warning),
        ),
        isTrue,
      );

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(retries, 1);

      await tester.tap(find.byTooltip('إغلاق'));
      await tester.pumpAndSettle();
      expect(dismissals, 1);
      expect(tester.takeException(), isNull);

      handle.dispose();
    });

    testWidgets('quality gauge treats non-finite readings as unavailable', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      for (final num value in <num>[
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        await tester.pumpWidget(
          harness(
            QualityGauge(value: value, max: 14, unit: 'pH', label: 'الحموضة'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('—'), findsOneWidget);
        expect(find.textContaining('NaN'), findsNothing);
        expect(find.textContaining('Infinity'), findsNothing);

        final SemanticsNode node = tester.getSemantics(
          find.bySemanticsLabel(RegExp('الحموضة')),
        );
        expect(node.value, 'غير متاح');

        final CustomPaint paint = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(QualityGauge),
            matching: find.byType(CustomPaint),
          ),
        );
        expect((paint.painter! as QualityGaugePainter).progress, 0.0);
      }

      // An invalid `max` is a programming error, not runtime data: it fails
      // fast in debug (assert). It must never reach the renderer. In release
      // builds the assert is stripped, but `build` re-checks
      // `max.isFinite && max > 0` and renders the unavailable placeholder with
      // progress 0, so no misleading arc can be painted either way.
      for (final num invalidMax in <num>[
        0,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          () => QualityGauge(value: 7.2, max: invalidMax),
          throwsAssertionError,
          reason: 'max = $invalidMax',
        );
      }

      handle.dispose();
    });

    testWidgets(
      'quality gauge has a default Arabic label and accepts overrides',
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();

        await tester.pumpWidget(
          harness(const QualityGauge(value: 7.2, max: 14)),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('مؤشر الجودة'), findsOneWidget);

        await tester.pumpWidget(
          harness(
            const QualityGauge(
              value: 7.2,
              max: 14,
              semanticsLabel: 'مؤشر حموضة مياه الري',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('مؤشر حموضة مياه الري'), findsOneWidget);
        expect(find.bySemanticsLabel('مؤشر الجودة'), findsNothing);

        // An explicit visible label still acts as the accessible name.
        await tester.pumpWidget(
          harness(const QualityGauge(value: 7.2, max: 14, label: 'الحموضة')),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(RegExp('الحموضة')), findsOneWidget);

        handle.dispose();
      },
    );

    test(
      'quality gauge painter ignores invalid progress and tiny geometry',
      () {
        final ui.PictureRecorder recorder = ui.PictureRecorder();
        final ui.Canvas canvas = ui.Canvas(recorder);

        QualityGaugePainter(
          progress: double.nan,
          color: AppColors.success,
          trackColor: AppColors.primaryLight,
          strokeWidth: AppSizes.gaugeStroke,
        ).paint(canvas, const Size(120, 72));

        QualityGaugePainter(
          progress: 0.5,
          color: AppColors.success,
          trackColor: AppColors.primaryLight,
          strokeWidth: double.infinity,
        ).paint(canvas, const Size(120, 72));

        // Smaller than its own stroke: the radius would be negative.
        const QualityGaugePainter(
          progress: 0.5,
          color: AppColors.success,
          trackColor: AppColors.primaryLight,
          strokeWidth: AppSizes.gaugeStroke,
        ).paint(canvas, const Size(4, 4));

        expect(recorder.endRecording(), isA<ui.Picture>());
      },
    );

    testWidgets('water components survive 360px at 2.0 text scale', (
      WidgetTester tester,
    ) async {
      setPhoneSize(tester);

      const String longReason =
          'تم رصد تغير في لون المياه ورائحتها خلال الفحص الدوري، ويوصى '
          'بإعادة القياس بعد اثنتي عشرة ساعة قبل اتخاذ أي قرار تشغيلي.';

      final List<Widget> widgets = <Widget>[
        const WaterStatusCard(
          quality: WaterQuality.warning,
          value: 12.4,
          decimals: 1,
          unit: 'NTU',
          reason: longReason,
          isDemo: true,
        ),
        AlertBanner(
          status: AppStatus.warning,
          title: 'ملاحظة ميدانية طويلة',
          message: longReason,
        ),
        const QualityGauge(
          value: 7.2,
          max: 14,
          unit: 'pH',
          label: 'الحموضة في مياه الري',
          status: AppStatus.warning,
        ),
      ];

      for (final Widget widget in widgets) {
        await tester.pumpWidget(
          harness(
            // The page scrolls; horizontal overflow inside the widget would
            // still be reported as a test failure.
            SingleChildScrollView(
              child: Align(alignment: Alignment.topCenter, child: widget),
            ),
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      expect(
        Directionality.of(tester.element(find.byType(QualityGauge))),
        TextDirection.rtl,
      );
    });
  });
}
