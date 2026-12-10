import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_sizes.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/core/widgets/data_display/chart_values.dart';

import 'harness.dart';

void main() {
  group('Data display components', () {
    testWidgets('stat card renders a locale-aware value, unit and trend', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const StatCard(
            label: 'العكارة',
            metric: AppMetric(
              value: 42.5,
              unit: 'NTU',
              trend: AppTrendTone.positive,
              deltaLabel: 'تحسّن',
            ),
            icon: Icons.water_drop_outlined,
            caption: 'آخر قراءة',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(StatCard));
      expect(find.text(formatAppMetric(context, 42.5)), findsOneWidget);
      expect(find.text('NTU'), findsOneWidget);
      expect(find.text('تحسّن'), findsOneWidget);
      expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);

      final Icon trend = tester.widget<Icon>(
        find.byIcon(Icons.trending_up_rounded),
      );
      expect(trend.color, AppColors.success);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stat card shows an empty state instead of a fake number', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(const StatCard(label: 'الأس الهيدروجيني')),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(find.byType(ProgressRing), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('metric card colours negative trends with the danger token', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const MetricCard(
            label: 'الأكسجين المذاب',
            metric: AppMetric(
              value: 7.2,
              unit: 'mg/L',
              trend: AppTrendTone.negative,
              deltaLabel: '-1.2',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Icon trend = tester.widget<Icon>(
        find.byIcon(Icons.trending_down_rounded),
      );
      expect(trend.color, AppColors.danger);
      expect(tester.takeException(), isNull);
    });

    testWidgets('neutral trends use the muted token and flat icon', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const MetricCard(
            label: 'العكارة',
            metric: AppMetric(
              value: 4.8,
              unit: 'NTU',
              trend: AppTrendTone.neutral,
              deltaLabel: 'بدون تغيير',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Icon icon = tester.widget<Icon>(
        find.byIcon(Icons.trending_flat_rounded),
      );
      expect(icon.color, AppColors.textSecondary);
      expect(find.text('بدون تغيير'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('numbers render with Arabic and Latin digits', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const StatCard(label: 'القيمة', metric: AppMetric(value: 1234.5)),
        ),
      );
      await tester.pumpAndSettle();

      BuildContext context = tester.element(find.byType(StatCard));
      expect(find.text(formatAppMetric(context, 1234.5)), findsOneWidget);

      await tester.pumpWidget(
        harness(
          const StatCard(label: 'Value', metric: AppMetric(value: 1234.5)),
          locale: const Locale('en'),
          direction: TextDirection.ltr,
        ),
      );
      await tester.pumpAndSettle();

      context = tester.element(find.byType(StatCard));
      final String english = formatAppMetric(context, 1234.5);
      expect(english, contains('1'));
      expect(find.text(english), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('progress ring clamps its value and reports semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          const ProgressRing(
            value: 0.65,
            semanticsLabel: 'نسبة الإنجاز',
            label: 'مكتمل',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(ProgressRing));
      final String percent = formatAppMetric(
        context,
        65,
        format: AppMetricFormat.percent,
      );

      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('نسبة الإنجاز'),
      );
      expect(node.getSemanticsData().value, percent);

      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(ProgressRing),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(
        (paint.painter! as ProgressRingPainter).progress,
        closeTo(0.65, 0.001),
      );

      await tester.pumpWidget(
        harness(const ProgressRing(value: 1.7, semanticsLabel: 'ممتلئ')),
      );
      await tester.pumpAndSettle();

      final CustomPaint clamped = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(ProgressRing),
          matching: find.byType(CustomPaint),
        ),
      );
      expect((clamped.painter! as ProgressRingPainter).progress, 1.0);
      expect(tester.takeException(), isNull);

      handle.dispose();
    });

    testWidgets('sparkline renders its data and handles the empty case', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          const Sparkline(
            values: <num>[1, 3, 2, 5],
            semanticsLabel: 'اتجاه العكارة',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(Sparkline),
          matching: find.byType(CustomPaint),
        ),
      );
      final SparklinePainter painter = paint.painter! as SparklinePainter;
      expect(painter.values, <num>[1, 3, 2, 5]);

      final BuildContext context = tester.element(find.byType(Sparkline));
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('اتجاه العكارة'),
      );
      expect(
        node.getSemanticsData().value,
        '${formatAppMetric(context, 1)} – ${formatAppMetric(context, 5)}',
      );

      await tester.pumpWidget(harness(const Sparkline(values: <num>[])));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(tester.takeException(), isNull);

      handle.dispose();
    });

    testWidgets('mini bar chart renders every bar and handles the empty case', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          const MiniBarChart(
            values: <num>[10, 20, 30],
            maxValue: 60,
            semanticsLabel: 'توزيع القياسات',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(MiniBarChart),
          matching: find.byType(CustomPaint),
        ),
      );
      final MiniBarChartPainter painter = paint.painter! as MiniBarChartPainter;
      expect(painter.values, <num>[10, 20, 30]);
      // An explicit axis maximum is honoured instead of being recomputed.
      expect(painter.maxValue, 60);

      final BuildContext context = tester.element(find.byType(MiniBarChart));
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('توزيع القياسات'),
      );
      expect(
        node.getSemanticsData().value,
        '${formatAppMetric(context, 10)} – ${formatAppMetric(context, 30)}',
      );

      await tester.pumpWidget(harness(const MiniBarChart(values: <num>[])));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(tester.takeException(), isNull);

      handle.dispose();
    });

    test('finiteChartValues drops non-finite samples', () {
      expect(
        finiteChartValues(<num>[
          1,
          double.nan,
          2,
          double.infinity,
          double.negativeInfinity,
          3,
        ]),
        <num>[1, 2, 3],
      );
      expect(finiteChartValues(<num>[double.nan]), isEmpty);
    });

    testWidgets('progress ring treats non-finite values as unavailable', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      for (final double value in <double>[
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        await tester.pumpWidget(
          harness(ProgressRing(value: value, semanticsLabel: 'نسبة الإنجاز')),
        );
        await tester.pumpAndSettle();

        expect(find.text('—'), findsOneWidget);
        expect(find.textContaining('NaN'), findsNothing);
        expect(find.textContaining('Infinity'), findsNothing);

        final SemanticsNode node = tester.getSemantics(
          find.bySemanticsLabel('نسبة الإنجاز'),
        );
        expect(node.value, 'غير متاح');

        final CustomPaint paint = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(ProgressRing),
            matching: find.byType(CustomPaint),
          ),
        );
        expect((paint.painter! as ProgressRingPainter).progress, 0.0);
        expect(tester.takeException(), isNull);
      }

      handle.dispose();
    });

    test(
      'progress ring painter ignores tiny geometry and non-finite input',
      () {
        final ui.PictureRecorder recorder = ui.PictureRecorder();
        final ui.Canvas canvas = ui.Canvas(recorder);

        const ProgressRingPainter(
          progress: 0.5,
          color: AppColors.primary,
          trackColor: AppColors.primaryLight,
          strokeWidth: AppSizes.progressStroke,
        ).paint(canvas, const Size(4, 4));

        ProgressRingPainter(
          progress: double.nan,
          color: AppColors.primary,
          trackColor: AppColors.primaryLight,
          strokeWidth: AppSizes.progressStroke,
        ).paint(canvas, const Size(96, 96));

        ProgressRingPainter(
          progress: 0.5,
          color: AppColors.primary,
          trackColor: AppColors.primaryLight,
          strokeWidth: double.infinity,
        ).paint(canvas, const Size(96, 96));

        expect(recorder.endRecording(), isA<ui.Picture>());
      },
    );

    testWidgets('sparkline ignores non-finite samples and keeps its range', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          const Sparkline(
            values: <num>[1, double.nan, 3, double.infinity, 2],
            semanticsLabel: 'اتجاه العكارة',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(Sparkline));
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('اتجاه العكارة'),
      );
      expect(
        node.value,
        '${formatAppMetric(context, 1)} – ${formatAppMetric(context, 3)}',
      );
      expect(find.textContaining('NaN'), findsNothing);
      expect(find.textContaining('Infinity'), findsNothing);

      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(Sparkline),
          matching: find.byType(CustomPaint),
        ),
      );
      final SparklinePainter painter = paint.painter! as SparklinePainter;
      painter.paint(ui.Canvas(ui.PictureRecorder()), const Size(200, 56));

      await tester.pumpWidget(
        harness(
          const Sparkline(
            values: <num>[double.nan, double.infinity, double.negativeInfinity],
            semanticsLabel: 'اتجاه غير صالح',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(find.bySemanticsLabel('اتجاه غير صالح'), findsNothing);

      handle.dispose();
    });

    testWidgets('sparkline with one finite sample shows the empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(const Sparkline(values: <num>[double.nan, 5, double.nan])),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Sparkline),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sparkline draws isolated finite samples as separate dots', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(const Sparkline(values: <num>[1, double.nan, 2])),
      );
      await tester.pumpAndSettle();

      // Two finite samples separated by a gap: two isolated dots, and crucially
      // no connecting path that would fake a trend across the gap.
      expect(
        find.descendant(
          of: find.byType(Sparkline),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..circle()
          ..circle(),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mini bar chart skips non-finite samples with a visible gap', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        harness(
          const MiniBarChart(
            values: <num>[10, double.nan, 30, double.infinity, 20],
            semanticsLabel: 'توزيع القياسات',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(MiniBarChart));
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('توزيع القياسات'),
      );
      expect(
        node.value,
        '${formatAppMetric(context, 10)} – ${formatAppMetric(context, 30)}',
      );

      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(MiniBarChart),
          matching: find.byType(CustomPaint),
        ),
      );
      final MiniBarChartPainter painter = paint.painter! as MiniBarChartPainter;
      expect(painter.values.length, 5);
      expect(painter.values[1].isNaN, isTrue);
      painter.paint(ui.Canvas(ui.PictureRecorder()), const Size(120, 96));
      expect(find.textContaining('NaN'), findsNothing);

      await tester.pumpWidget(
        harness(
          const MiniBarChart(
            values: <num>[double.nan, double.negativeInfinity],
            semanticsLabel: 'توزيع غير صالح',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(find.bySemanticsLabel('توزيع غير صالح'), findsNothing);

      handle.dispose();
    });

    testWidgets('charts keep supporting finite negative samples', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(const Sparkline(values: <num>[-3, -1, -2])),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        harness(const MiniBarChart(values: <num>[-2, 4, 1])),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    test('chart painters reject tiny and non-finite geometry', () {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final ui.Canvas canvas = ui.Canvas(recorder);

      // Height smaller than the stroke: the sparkline has no usable drawing
      // area and must not build a negative-height path.
      const SparklinePainter(
        values: <num>[1, 2, 3],
        color: AppColors.primary,
        fillColor: AppColors.primaryLight,
      ).paint(canvas, const Size(200, 1));

      // Non-finite samples never reach page coordinates.
      const SparklinePainter(
        values: <num>[double.nan, 2, double.infinity],
        color: AppColors.primary,
        fillColor: AppColors.primaryLight,
      ).paint(canvas, const Size(200, 56));

      // Zero width and non-finite bars leave no invalid Rect behind.
      const MiniBarChartPainter(
        values: <num>[1, 2, 3],
        color: AppColors.primary,
      ).paint(canvas, const Size(0, 80));

      const MiniBarChartPainter(
        values: <num>[double.nan, double.infinity],
        color: AppColors.primary,
      ).paint(canvas, const Size(120, 96));

      expect(recorder.endRecording(), isA<ui.Picture>());
    });

    testWidgets('data cards survive 360px at 1.0, 1.3 and 2.0 text scale', (
      WidgetTester tester,
    ) async {
      setPhoneSize(tester);

      const AppMetric metric = AppMetric(
        value: 7.2,
        unit: 'pH',
        trend: AppTrendTone.positive,
        deltaLabel: 'مستقر',
      );

      for (final double scale in <double>[1.0, 1.3, 2.0]) {
        await tester.pumpWidget(
          harness(
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const <Widget>[
                StatCard(
                  label: 'الحموضة في مياه الري للقطاع الشمالي',
                  metric: metric,
                  caption: 'قياس تجريبي',
                ),
                SizedBox(height: 12),
                MetricCard(
                  label: 'الأكسجين المذاب في الخزان الرئيسي',
                  metric: metric,
                ),
              ],
            ),
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      expect(
        Directionality.of(tester.element(find.byType(StatCard))),
        TextDirection.rtl,
      );
    });
  });
}
