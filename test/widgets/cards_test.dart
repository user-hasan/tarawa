import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_gradients.dart';
import 'package:tarawa/core/theme/app_shadows.dart';
import 'package:tarawa/core/theme/app_sizes.dart';
import 'package:tarawa/core/theme/components/cards_theme.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';

import 'harness.dart';

void main() {
  group('Card components', () {
    testWidgets('render standard, elevated, glass, soft and hero cards', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const AppCard(child: Text('بطاقة قياسية')),
              const SizedBox(height: 8),
              const AppCard(elevated: true, child: Text('بطاقة مرتفعة')),
              const SizedBox(height: 8),
              const GlassCard(child: Text('بطاقة زجاجية')),
              const SizedBox(height: 8),
              const SoftCard(child: Text('بطاقة ناعمة')),
              const SizedBox(height: 8),
              const HeroCard(
                title: 'عنوان رئيسي',
                subtitle: 'وصف مختصر',
                child: Text('محتوى إضافي'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('بطاقة قياسية'), findsOneWidget);
      expect(find.text('بطاقة مرتفعة'), findsOneWidget);
      expect(find.text('بطاقة زجاجية'), findsOneWidget);
      expect(find.text('بطاقة ناعمة'), findsOneWidget);
      expect(find.text('عنوان رئيسي'), findsOneWidget);
      expect(find.text('وصف مختصر'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('elevated app card passes AppShadows.md to CardChrome', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(const AppCard(elevated: true, child: Text('بطاقة مرتفعة'))),
      );
      await tester.pumpAndSettle();

      final CardChrome chrome = tester.widget<CardChrome>(
        find.byType(CardChrome),
      );
      expect(chrome.decoration.boxShadow, AppShadows.md);
      expect(
        chrome.decoration.boxShadow,
        AppCardStyles.elevated.decoration.boxShadow,
      );
      expect(chrome.decoration.gradient, isNull);
      expect(chrome.decoration.color, AppColors.surface);
      expect(tester.takeException(), isNull);
    });

    testWidgets('interactive card taps and exposes button semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      int taps = 0;
      await tester.pumpWidget(
        harness(
          InteractiveCard(
            onTap: () => taps++,
            semanticsLabel: 'فتح تفاصيل القياس',
            child: const Text('اضغط هنا'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder card = find.bySemanticsLabel(RegExp('فتح تفاصيل القياس'));
      expect(card, findsOneWidget);
      final SemanticsNode node = tester.getSemantics(card);
      expect(node.flagsCollection.isButton, isTrue);

      await tester.tap(find.text('اضغط هنا'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(tester.takeException(), isNull);

      handle.dispose();
    });

    testWidgets('hero card uses the shared gradient and white foreground', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const HeroCard(title: 'طراوة', subtitle: 'مراقبة جودة مياه الري'),
        ),
      );
      await tester.pumpAndSettle();

      final CardChrome chrome = tester.widget<CardChrome>(
        find.byType(CardChrome),
      );
      expect(chrome.decoration.gradient, AppGradients.hero);
      expect(chrome.decoration.boxShadow, AppShadows.glow);

      final Text title = tester.widget<Text>(find.text('طراوة'));
      expect(title.style?.color, AppColors.onPrimary);
      expect(tester.takeException(), isNull);
    });

    testWidgets('glass card keeps the approved blur range', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(harness(const GlassCard(child: Text('زجاج'))));
      await tester.pumpAndSettle();

      final CardChrome chrome = tester.widget<CardChrome>(
        find.byType(CardChrome),
      );
      expect(chrome.blurSigma, AppCardStyles.glass.blurSigma);
      expect(chrome.blurSigma, AppSizes.blurSoft);

      expect(
        () => GlassCard(
          blurSigma: AppSizes.blurStrong + 1,
          child: const Text('خارج النطاق'),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('cards survive 360px, RTL and 2.0 text scale', (
      WidgetTester tester,
    ) async {
      setPhoneSize(tester);

      const String longTitle =
          'مراقبة جودة مياه الري في القطاع الشمالي خلال موسم الحصاد';
      const String longBody =
          'نص عربي طويل يلتف داخل البطاقة دون أي تجاوز على الشاشات الصغيرة.';

      final List<Widget> cards = <Widget>[
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(longTitle),
              SizedBox(height: 8),
              Text(longBody),
            ],
          ),
        ),
        const HeroCard(title: longTitle, subtitle: longBody),
        const SoftCard(child: Text(longBody)),
      ];

      for (final Widget card in cards) {
        await tester.pumpWidget(
          harness(
            // Page-level scrolling is the realistic container: the cards are
            // narrower than the 360 px viewport, so any horizontal overflow
            // would still fail here.
            SingleChildScrollView(
              child: Align(alignment: Alignment.topCenter, child: card),
            ),
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      expect(
        Directionality.of(tester.element(find.byType(SoftCard))),
        TextDirection.rtl,
      );
    });

    testWidgets('reduced motion removes the press animation duration', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        harness(
          InteractiveCard(onTap: () => taps++, child: const Text('تفاعل')),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();

      final AnimatedScale scale = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byType(InteractiveCard),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scale.duration, Duration.zero);

      await tester.tap(find.text('تفاعل'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
