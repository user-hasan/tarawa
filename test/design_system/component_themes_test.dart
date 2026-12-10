import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/constants/app_status.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_motion.dart';
import 'package:tarawa/core/theme/app_opacity.dart';
import 'package:tarawa/core/theme/app_shadows.dart';
import 'package:tarawa/core/theme/app_sizes.dart';
import 'package:tarawa/core/theme/app_spacing.dart';
import 'package:tarawa/core/theme/app_text_styles.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/core/theme/components/buttons_theme.dart';
import 'package:tarawa/core/theme/components/cards_theme.dart';
import 'package:tarawa/core/theme/components/dialogs_theme.dart';
import 'package:tarawa/core/theme/components/feedback_theme.dart';
import 'package:tarawa/core/theme/components/inputs_theme.dart';

/// Relative luminance as defined by WCAG 2.x.
double _luminance(Color color) {
  double linear(double channel) {
    if (channel <= 0.03928) {
      return channel / 12.92;
    }
    return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linear(color.r) +
      0.7152 * linear(color.g) +
      0.0722 * linear(color.b);
}

double _contrastRatio(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final ThemeData theme = AppTheme.light;

  group('TAR-01 theme freeze after assembly', () {
    test('app shell colours and text theme are unchanged', () {
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.canvasColor, AppColors.background);
      expect(theme.cardColor, AppColors.surface);
      expect(theme.disabledColor, AppColors.disabled);
      expect(theme.textTheme.displayLarge?.fontSize, 32);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.error, AppColors.danger);
    });

    test('app bar, divider and FAB keep TAR-01 values', () {
      expect(theme.appBarTheme.backgroundColor, AppColors.surface);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.titleTextStyle, AppTextStyles.titleLarge);
      expect(theme.appBarTheme.iconTheme?.size, 22);
      expect(theme.appBarTheme.surfaceTintColor, AppColors.transparent);

      expect(theme.dividerTheme.color, AppColors.border);
      expect(theme.dividerTheme.thickness, 1);
      expect(theme.dividerTheme.space, 1);

      expect(
        theme.floatingActionButtonTheme.backgroundColor,
        AppColors.primary,
      );
      expect(theme.floatingActionButtonTheme.elevation, 2);
    });

    test('standard card is byte-for-byte the TAR-01 configuration', () {
      final CardThemeData card = theme.cardTheme;
      final RoundedRectangleBorder shape =
          card.shape! as RoundedRectangleBorder;

      expect(card.color, AppColors.surface);
      expect(card.surfaceTintColor, AppColors.transparent);
      expect(card.elevation, 0);
      expect(card.margin, EdgeInsets.zero);
      expect(card.clipBehavior, Clip.antiAlias);
      expect(shape.borderRadius, BorderRadius.circular(AppRadius.lg));
      expect(shape.side, const BorderSide(color: AppColors.border));
    });
  });

  group('Buttons', () {
    test('filled buttons resolve primary, focus and disabled states', () {
      final ButtonStyle? style = theme.filledButtonTheme.style;
      expect(style, isNotNull);

      expect(
        style!.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.primary,
      );
      expect(
        style.backgroundColor!.resolve(<WidgetState>{WidgetState.disabled}),
        AppColors.disabled,
      );
      expect(
        style.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.onPrimary,
      );
      expect(
        style.foregroundColor!.resolve(<WidgetState>{WidgetState.disabled}),
        AppColors.textPrimary,
      );
      expect(
        style.overlayColor!.resolve(<WidgetState>{WidgetState.pressed})?.a,
        AppOpacity.overlayStrong,
      );
      expect(
        style.side!.resolve(<WidgetState>{WidgetState.focused}),
        const BorderSide(color: AppColors.onPrimary, width: 2),
      );
      expect(style.side!.resolve(<WidgetState>{}), BorderSide.none);
    });

    test('all text buttons share the same geometry and 48px target', () {
      for (final ButtonStyle? style in <ButtonStyle?>[
        theme.filledButtonTheme.style,
        theme.elevatedButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.textButtonTheme.style,
      ]) {
        expect(
          style!.minimumSize!.resolve(<WidgetState>{}),
          const Size(AppSizes.touchTarget, AppSizes.touchTarget),
        );
        expect(
          style.shape!.resolve(<WidgetState>{}),
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.button)),
          ),
        );
        expect(style.animationDuration, AppMotion.fast);
      }
    });

    test('secondary and danger styles carry their semantic colours', () {
      expect(
        AppButtons.secondary.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.primaryLight,
      );
      expect(
        AppButtons.secondary.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.primaryDark,
      );
      expect(
        AppButtons.danger.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.danger,
      );
      expect(
        AppButtons.danger.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.onPrimary,
      );
      expect(
        AppButtons.dangerText.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.danger,
      );
    });

    test('outlined buttons keep a visible border in every state', () {
      final ButtonStyle style = theme.outlinedButtonTheme.style!;
      expect(
        style.side!.resolve(<WidgetState>{}),
        const BorderSide(color: AppColors.primary),
      );
      expect(
        style.side!.resolve(<WidgetState>{WidgetState.focused}),
        const BorderSide(color: AppColors.primary, width: 2),
      );
      expect(
        style.side!.resolve(<WidgetState>{WidgetState.disabled}),
        const BorderSide(color: AppColors.disabled),
      );
      expect(
        style.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.transparent,
      );
    });

    test('icon buttons keep a 48px target and icon token', () {
      final ButtonStyle style = theme.iconButtonTheme.style!;
      expect(
        style.minimumSize!.resolve(<WidgetState>{}),
        const Size(AppSizes.touchTarget, AppSizes.touchTarget),
      );
      expect(style.iconSize!.resolve(<WidgetState>{}), AppSizes.iconXl);
      expect(
        style.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.textPrimary,
      );
      expect(
        style.foregroundColor!.resolve(<WidgetState>{WidgetState.disabled}),
        AppColors.disabled,
      );
    });
  });

  group('Inputs', () {
    test('decoration keeps TAR-01 values and adds states', () {
      final InputDecorationThemeData input = theme.inputDecorationTheme;

      expect(input.filled, isTrue);
      expect(input.fillColor, AppColors.surface);
      expect(input.isDense, isTrue);
      expect(
        input.contentPadding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );
      expect(input.constraints?.minHeight, AppSizes.controlLg);
      expect(input.helperMaxLines, 2);
      expect(input.errorMaxLines, 2);
      expect(input.errorStyle?.color, AppColors.danger);
      expect(input.helperStyle?.color, AppColors.textSecondary);
      expect(input.hintStyle?.color, AppColors.textSecondary);
      expect(input.floatingLabelStyle?.color, AppColors.primary);
      expect(input.prefixIconColor, AppColors.textSecondary);
      expect(input.suffixIconColor, AppColors.textSecondary);
    });

    test('field borders expose focus, error and disabled states', () {
      final InputDecorationThemeData input = theme.inputDecorationTheme;

      final OutlineInputBorder enabled =
          input.enabledBorder! as OutlineInputBorder;
      expect(
        enabled.borderSide,
        const BorderSide(color: AppColors.controlBorder),
      );

      final OutlineInputBorder focused =
          input.focusedBorder! as OutlineInputBorder;
      expect(focused.borderSide.color, AppColors.primary);
      expect(focused.borderSide.width, 1.5);

      final OutlineInputBorder error = input.errorBorder! as OutlineInputBorder;
      expect(error.borderSide.color, AppColors.danger);

      final OutlineInputBorder focusedError =
          input.focusedErrorBorder! as OutlineInputBorder;
      expect(focusedError.borderSide.color, AppColors.danger);
      expect(focusedError.borderSide.width, 1.5);

      final OutlineInputBorder disabled =
          input.disabledBorder! as OutlineInputBorder;
      expect(disabled.borderSide.color, AppColors.disabled);
    });

    test('search preset is a pill with a search icon', () {
      final InputDecoration search = AppInputs.searchDecoration(
        hintText: 'بحث',
      );
      expect(search.hintText, 'بحث');
      expect(search.prefixIcon, isA<Icon>());
      final OutlineInputBorder border = search.border! as OutlineInputBorder;
      expect(
        border.borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.pill)),
      );
      expect(search.fillColor, AppColors.surfaceAlt);
    });

    test('dropdown theme reuses the field decoration and surface menu', () {
      final DropdownMenuThemeData dropdown = theme.dropdownMenuTheme;
      expect(dropdown.textStyle, AppTextStyles.bodyMedium);
      expect(
        dropdown.menuStyle?.backgroundColor?.resolve(<WidgetState>{}),
        AppColors.surface,
      );
      expect(
        dropdown.menuStyle?.shape?.resolve(<WidgetState>{}),
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
        ),
      );
    });
  });

  group('Cards', () {
    test('registered card theme stays flat and leaves shadows to AppShadows', () {
      // Decision: elevated surfaces are expressed by `AppCardStyles.elevated`
      // (a BoxShadow from AppShadows). Material's CardThemeData cannot render
      // that shadow, so no `AppCardTheme.elevated` path is exposed and the only
      // registered card theme stays at elevation 0.
      final CardThemeData card = theme.cardTheme;
      expect(card.elevation, 0);
      expect(card.shadowColor, isNull);
      expect(card.color, AppColors.surface);
      expect(
        (card.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppRadius.card),
      );
      expect(AppCardStyles.elevated.decoration.boxShadow, AppShadows.md);
    });

    test('standard style matches the flat TAR-01 card', () {
      final AppCardStyle style = AppCardStyles.standard;
      expect(style.decoration.color, AppColors.surface);
      expect(style.decoration.boxShadow, isNull);
      expect(style.decoration.border, Border.all(color: AppColors.border));
      expect(style.blurSigma, 0);
      expect(style.isInteractive, isFalse);
    });

    test('elevated and interactive styles use shared shadow tokens', () {
      expect(AppCardStyles.elevated.decoration.boxShadow, AppShadows.md);
      expect(AppCardStyles.interactive.isInteractive, isTrue);
      expect(AppCardStyles.interactive.decoration.boxShadow, AppShadows.md);
    });

    test('glass style uses the approved blur and translucent tokens', () {
      final AppCardStyle glass = AppCardStyles.glass;
      expect(glass.blurSigma, AppSizes.blurSoft);
      expect(glass.blurSigma, lessThanOrEqualTo(AppSizes.blurStrong));
      expect(glass.decoration.color, AppColors.glassTint);
      expect(glass.decoration.boxShadow, AppShadows.glass);
      expect(
        (glass.decoration.border! as Border).top.color,
        AppColors.glassBorder,
      );
      expect(glass.borderRadius, BorderRadius.circular(AppRadius.glass));
    });

    test('soft style is the only neumorphic preset', () {
      expect(AppCardStyles.soft.decoration.boxShadow, AppShadows.soft);
      expect(
        AppCardStyles.standard.decoration.boxShadow,
        isNot(AppShadows.soft),
      );
      expect(
        AppCardStyles.elevated.decoration.boxShadow,
        isNot(AppShadows.soft),
      );
      expect(AppCardStyles.glass.decoration.boxShadow, isNot(AppShadows.soft));
    });
  });

  group('Navigation', () {
    test('bottom bar keeps TAR-01 values and adds states', () {
      final NavigationBarThemeData bar = theme.navigationBarTheme;
      expect(bar.height, 72);
      expect(bar.backgroundColor, AppColors.surface);
      expect(bar.indicatorColor, AppColors.primaryLight);
      expect(bar.surfaceTintColor, AppColors.transparent);
      expect(bar.labelBehavior, NavigationDestinationLabelBehavior.alwaysShow);
      expect(
        bar.iconTheme!.resolve(<WidgetState>{WidgetState.selected})?.color,
        AppColors.primary,
      );
      expect(
        bar.iconTheme!.resolve(<WidgetState>{})?.color,
        AppColors.textSecondary,
      );
      expect(
        bar.labelTextStyle!.resolve(<WidgetState>{WidgetState.selected})?.color,
        AppColors.primary,
      );
    });

    test('rail and drawer use the shared shell sizes', () {
      final NavigationRailThemeData rail = theme.navigationRailTheme;
      expect(rail.minWidth, AppSizes.railWidth);
      expect(rail.useIndicator, isTrue);
      expect(rail.indicatorColor, AppColors.primaryLight);
      expect(rail.selectedIconTheme?.color, AppColors.primary);

      final DrawerThemeData drawer = theme.drawerTheme;
      expect(drawer.width, AppSizes.sidebarWidth);
      expect(drawer.backgroundColor, AppColors.surface);
      expect(drawer.surfaceTintColor, AppColors.transparent);
    });

    test('tabs use the primary indicator and border divider', () {
      final TabBarThemeData tabs = theme.tabBarTheme;
      expect(tabs.labelColor, AppColors.primary);
      expect(tabs.unselectedLabelColor, AppColors.textSecondary);
      expect(tabs.indicatorColor, AppColors.primary);
      expect(tabs.dividerColor, AppColors.border);
      expect(tabs.indicatorSize, TabBarIndicatorSize.label);
    });
  });

  group('Dialogs and sheets', () {
    test('dialog keeps the TAR-01 surface and adds a scrim', () {
      final DialogThemeData dialog = theme.dialogTheme;
      expect(dialog.backgroundColor, AppColors.surface);
      expect(dialog.surfaceTintColor, AppColors.transparent);
      expect(dialog.elevation, 2);
      expect(
        (dialog.shape! as RoundedRectangleBorder).borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.sheet)),
      );
      expect(
        dialog.insetPadding,
        const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      );
      expect(dialog.barrierColor?.a, closeTo(AppOpacity.scrim, 0.001));
      expect(dialog.constraints?.maxWidth, AppSizes.dialogMaxWidth);
    });

    test(
      'confirmation action is destructive without changing other text buttons',
      () {
        final ButtonStyle style = AppDialogs.dangerTextAction;
        expect(
          style.foregroundColor!.resolve(<WidgetState>{}),
          AppColors.danger,
        );
        expect(style.minimumSize!.resolve(<WidgetState>{}), const Size(48, 48));
      },
    );

    test('bottom sheet is solid with a visible handle and rounded top', () {
      final BottomSheetThemeData sheet = theme.bottomSheetTheme;
      expect(sheet.backgroundColor, AppColors.surface);
      expect(sheet.modalBarrierColor?.a, closeTo(AppOpacity.scrim, 0.001));
      expect(sheet.showDragHandle, isTrue);
      expect(sheet.dragHandleColor, AppColors.border);
      expect(sheet.modalElevation, 2);
      expect(
        (sheet.shape! as RoundedRectangleBorder).borderRadius,
        const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      );
    });
  });

  group('Feedback', () {
    test('snackbar keeps TAR-01 values', () {
      final SnackBarThemeData snack = theme.snackBarTheme;
      expect(snack.backgroundColor, AppColors.textPrimary);
      expect(snack.actionTextColor, AppColors.secondary);
      expect(snack.behavior, SnackBarBehavior.floating);
      expect(snack.elevation, 2);
    });

    test('banner and progress use tokens', () {
      expect(theme.bannerTheme.backgroundColor, AppColors.surface);
      expect(theme.bannerTheme.dividerColor, AppColors.border);
      expect(theme.bannerTheme.elevation, 0);

      final ProgressIndicatorThemeData progress = theme.progressIndicatorTheme;
      expect(progress.color, AppColors.primary);
      expect(progress.linearTrackColor, AppColors.primaryLight);
      expect(progress.circularTrackColor, AppColors.primaryLight);
      expect(progress.linearMinHeight, AppSizes.progressHeight);
    });

    test('tooltip is readable and rounded', () {
      final Decoration decoration = theme.tooltipTheme.decoration!;
      expect(decoration, isA<BoxDecoration>());
      expect((decoration as BoxDecoration).color, AppColors.textPrimary);
      expect(theme.tooltipTheme.textStyle?.color, AppColors.surface);
      expect(theme.tooltipTheme.waitDuration, AppMotion.tooltipWait);
      expect(theme.tooltipTheme.showDuration, AppMotion.tooltipShow);
    });

    test('status colours stay accessible and never infer meaning', () {
      for (final AppStatus status in AppStatus.values) {
        expect(
          _contrastRatio(
            AppFeedback.statusForeground(status),
            AppFeedback.statusBackground(status),
          ),
          greaterThanOrEqualTo(4.5),
          reason: '$status must keep 4.5:1',
        );
      }
      // Warning intentionally uses textPrimary, not the orange token.
      expect(
        AppFeedback.statusForeground(AppStatus.warning),
        AppColors.textPrimary,
      );
    });
  });

  group('Forms', () {
    test('switch uses primary track and outlined off state', () {
      final SwitchThemeData toggle = theme.switchTheme;
      expect(
        toggle.trackColor!.resolve(<WidgetState>{WidgetState.selected}),
        AppColors.primary,
      );
      expect(
        toggle.thumbColor!.resolve(<WidgetState>{WidgetState.selected}),
        AppColors.onPrimary,
      );
      expect(
        toggle.trackOutlineColor!.resolve(<WidgetState>{}),
        AppColors.textSecondary,
      );
      expect(
        toggle.trackColor!.resolve(<WidgetState>{WidgetState.disabled}),
        AppColors.disabled,
      );
    });

    test('slider geometry and colours come from tokens', () {
      final SliderThemeData slider = theme.sliderTheme;
      expect(slider.trackHeight, AppSizes.sliderTrackHeight);
      expect(slider.activeTrackColor, AppColors.primary);
      expect(slider.inactiveTrackColor, AppColors.primaryLight);
      expect(slider.thumbColor, AppColors.primary);
      expect(slider.disabledActiveTrackColor, AppColors.disabled);
      expect(slider.valueIndicatorTextStyle?.color, AppColors.onPrimary);
    });

    test('checkbox and radio share selected and disabled states', () {
      final CheckboxThemeData checkbox = theme.checkboxTheme;
      expect(
        checkbox.fillColor!.resolve(<WidgetState>{WidgetState.selected}),
        AppColors.primary,
      );
      expect(
        checkbox.fillColor!.resolve(<WidgetState>{WidgetState.disabled}),
        AppColors.disabled,
      );
      expect(
        checkbox.checkColor!.resolve(<WidgetState>{}),
        AppColors.onPrimary,
      );
      expect(
        checkbox.side,
        const BorderSide(color: AppColors.textSecondary, width: 1.5),
      );

      final RadioThemeData radio = theme.radioTheme;
      expect(
        radio.fillColor!.resolve(<WidgetState>{WidgetState.selected}),
        AppColors.primary,
      );
      expect(
        radio.fillColor!.resolve(<WidgetState>{}),
        AppColors.textSecondary,
      );
    });

    test('segmented button and chips are themed', () {
      final ButtonStyle segmented = theme.segmentedButtonTheme.style!;
      expect(
        segmented.backgroundColor!.resolve(<WidgetState>{WidgetState.selected}),
        AppColors.primary,
      );
      expect(
        segmented.foregroundColor!.resolve(<WidgetState>{WidgetState.selected}),
        AppColors.onPrimary,
      );
      expect(
        segmented.minimumSize!.resolve(<WidgetState>{}),
        const Size(0, AppSizes.touchTarget),
      );

      final ChipThemeData chip = theme.chipTheme;
      expect(chip.backgroundColor, AppColors.surface);
      expect(chip.selectedColor, AppColors.primaryLight);
      expect(chip.side, const BorderSide(color: AppColors.controlBorder));
      expect(chip.elevation, 0);
    });
  });

  group('Motion and responsiveness', () {
    test('every platform uses the TARAWA page transition', () {
      final Map<TargetPlatform, PageTransitionsBuilder> builders =
          theme.pageTransitionsTheme.builders;
      expect(builders.length, TargetPlatform.values.length);
      for (final TargetPlatform platform in TargetPlatform.values) {
        expect(builders[platform], isA<AppPageTransitionsBuilder>());
      }
    });

    testWidgets('transition honours reduced motion and RTL direction', (
      WidgetTester tester,
    ) async {
      late BuildContext reducedMotionContext;
      late BuildContext ltrContext;
      late BuildContext rtlContext;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Builder(
                  builder: (BuildContext context) {
                    reducedMotionContext = context;
                    return const SizedBox.shrink();
                  },
                ),
              ),
              Builder(
                builder: (BuildContext context) {
                  ltrContext = context;
                  return const SizedBox.shrink();
                },
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Builder(
                  builder: (BuildContext context) {
                    rtlContext = context;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      );

      final MaterialPageRoute<void> route = MaterialPageRoute<void>(
        builder: (_) => const SizedBox.shrink(),
      );
      const Widget child = SizedBox(key: ValueKey<String>('page'));
      const Animation<double> animation = AlwaysStoppedAnimation<double>(0);
      const AppPageTransitionsBuilder builder = AppPageTransitionsBuilder();

      final Widget reduced = builder.buildTransitions<void>(
        route,
        reducedMotionContext,
        animation,
        animation,
        child,
      );
      expect(reduced, same(child));

      final FadeTransition ltr = builder.buildTransitions<void>(
        route,
        ltrContext,
        animation,
        animation,
        child,
      ) as FadeTransition;
      final SlideTransition ltrSlide = ltr.child! as SlideTransition;
      expect(ltrSlide.position.value, const Offset(0.02, 0));

      final FadeTransition rtl = builder.buildTransitions<void>(
        route,
        rtlContext,
        animation,
        animation,
        child,
      ) as FadeTransition;
      final SlideTransition rtlSlide = rtl.child! as SlideTransition;
      expect(rtlSlide.position.value, const Offset(-0.02, 0));
    });

    for (final double scale in <double>[1.0, 1.3, 2.0]) {
      testWidgets(
        'representative components render in RTL at ${scale}x scale',
        (WidgetTester tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('ar'),
              supportedLocales: const <Locale>[Locale('ar')],
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              builder: (BuildContext context, Widget? child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Text('بطاقة تجريبية'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        FilledButton(
                          onPressed: () {},
                          child: const Text('إجراء'),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        OutlinedButton(
                          onPressed: () {},
                          child: const Text('إلغاء'),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const TextField(
                          decoration: InputDecoration(
                            labelText: 'الاسم',
                            helperText: 'نص مساعد',
                          ),
                        ),
                        Switch(value: true, onChanged: (_) {}),
                        Slider(value: 0.5, onChanged: (_) {}),
                        const Chip(label: Text('حالة')),
                        const LinearProgressIndicator(value: 0.6),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          final BuildContext context = tester.element(find.byType(Scaffold));
          expect(Directionality.of(context), TextDirection.rtl);
          expect(MediaQuery.of(context).textScaler, TextScaler.linear(scale));
        },
      );
    }
  });

  group('TAR-01.2 fix round', () {
    test('switch off state meets 3:1 non-text contrast', () {
      final SwitchThemeData toggle = theme.switchTheme;
      final Color offThumb = toggle.thumbColor!.resolve(<WidgetState>{})!;
      final Color offTrack = toggle.trackColor!.resolve(<WidgetState>{})!;
      final Color offOutline = toggle.trackOutlineColor!.resolve(
        <WidgetState>{},
      )!;

      expect(_contrastRatio(offThumb, offTrack), greaterThanOrEqualTo(3.0));
      expect(
        _contrastRatio(offOutline, AppColors.surface),
        greaterThanOrEqualTo(3.0),
      );
      expect(
        _contrastRatio(
          toggle.thumbColor!.resolve(<WidgetState>{WidgetState.selected})!,
          toggle.trackColor!.resolve(<WidgetState>{WidgetState.selected})!,
        ),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('slider value indicator text is legible on its bubble', () {
      final SliderThemeData slider = theme.sliderTheme;
      expect(slider.valueIndicatorTextStyle?.color, AppColors.onPrimary);
      expect(
        _contrastRatio(
          slider.valueIndicatorTextStyle!.color!,
          slider.valueIndicatorColor!,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('checkbox outline meets 3:1 and stays token driven', () {
      final CheckboxThemeData checkbox = theme.checkboxTheme;
      expect(
        checkbox.side,
        const BorderSide(color: AppColors.textSecondary, width: 1.5),
      );
      expect(
        _contrastRatio(checkbox.side!.color, AppColors.surface),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('input radius stays at the TAR-01 value (8)', () {
      final InputDecorationThemeData input = theme.inputDecorationTheme;
      const BorderRadius expected = BorderRadius.all(
        Radius.circular(AppRadius.sm),
      );
      expect(AppRadius.sm, 8);
      for (final InputBorder? border in <InputBorder?>[
        input.border,
        input.enabledBorder,
        input.focusedBorder,
        input.errorBorder,
        input.focusedErrorBorder,
        input.disabledBorder,
      ]) {
        expect((border! as OutlineInputBorder).borderRadius, expected);
      }
    });

    test('tooltip timing comes from AppMotion', () {
      expect(theme.tooltipTheme.waitDuration, AppMotion.tooltipWait);
      expect(theme.tooltipTheme.showDuration, AppMotion.tooltipShow);
    });

    test('elevated button is visually distinct from filled', () {
      final ButtonStyle filled = theme.filledButtonTheme.style!;
      final ButtonStyle elevated = theme.elevatedButtonTheme.style!;

      expect(
        filled.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.primary,
      );
      expect(
        elevated.backgroundColor!.resolve(<WidgetState>{}),
        AppColors.surface,
      );
      expect(
        elevated.foregroundColor!.resolve(<WidgetState>{}),
        AppColors.primary,
      );
      expect(filled.elevation!.resolve(<WidgetState>{}), 0);
      expect(elevated.elevation!.resolve(<WidgetState>{}), 1);
      expect(
        elevated.elevation!.resolve(<WidgetState>{WidgetState.disabled}),
        0,
      );
      expect(
        _contrastRatio(
          elevated.foregroundColor!.resolve(<WidgetState>{})!,
          elevated.backgroundColor!.resolve(<WidgetState>{})!,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('danger text action is defined once', () {
      final ButtonStyle dialogAction = AppDialogs.dangerTextAction;
      final ButtonStyle shared = AppButtons.dangerText;
      expect(
        dialogAction.foregroundColor!.resolve(<WidgetState>{}),
        shared.foregroundColor!.resolve(<WidgetState>{}),
      );
      expect(
        dialogAction.minimumSize!.resolve(<WidgetState>{}),
        shared.minimumSize!.resolve(<WidgetState>{}),
      );
    });

    test('component geometry is tokenised', () {
      expect(theme.navigationBarTheme.height, AppSizes.navBarHeight);
      expect(
        theme.navigationBarTheme.iconTheme!.resolve(<WidgetState>{
          WidgetState.selected,
        })!.size,
        AppSizes.iconXl,
      );
      expect(theme.dialogTheme.constraints!.maxWidth, AppSizes.dialogMaxWidth);
      expect(
        theme.bottomSheetTheme.dragHandleSize,
        const Size(AppSizes.dragHandleWidth, AppSizes.dragHandleHeight),
      );
      expect(
        theme.progressIndicatorTheme.linearMinHeight,
        AppSizes.progressHeight,
      );
      expect(theme.sliderTheme.trackHeight, AppSizes.sliderTrackHeight);
      expect(
        (theme.sliderTheme.thumbShape! as RoundSliderThumbShape)
            .enabledThumbRadius,
        AppSizes.sliderThumbRadius,
      );
      expect(
        (theme.sliderTheme.overlayShape! as RoundSliderOverlayShape)
            .overlayRadius,
        AppSizes.sliderOverlayRadius,
      );
    });

    testWidgets('switch reports and toggles ON/OFF states', (
      WidgetTester tester,
    ) async {
      bool value = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: Center(
                  child: Switch(
                    value: value,
                    onChanged: (bool next) => setState(() => value = next),
                  ),
                ),
              );
            },
          ),
        ),
      );

      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('checkbox renders and toggles unchecked/checked', (
      WidgetTester tester,
    ) async {
      bool? value = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: Center(
                  child: Checkbox(
                    value: value,
                    onChanged: (bool? next) => setState(() => value = next),
                  ),
                ),
              );
            },
          ),
        ),
      );

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('slider drags with a visible value label', (
      WidgetTester tester,
    ) async {
      double value = 0.5;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: Center(
                  child: Slider(
                    value: value,
                    divisions: 10,
                    label: '${(value * 100).round()}%',
                    onChanged: (double next) => setState(() => value = next),
                  ),
                ),
              );
            },
          ),
        ),
      );

      final Offset center = tester.getCenter(find.byType(Slider));
      final TestGesture gesture = await tester.startGesture(center);
      await tester.pump();
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(value, isNot(0.5));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('dialog renders at 2.0 text scale without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (BuildContext _) => AlertDialog(
                        title: const Text('تأكيد'),
                        content: const Text('هل تريد المتابعة؟'),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () {},
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('موافق'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('فتح'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('فتح'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom sheet renders at 2.0 text scale without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (BuildContext _) => const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text('ورقة سفلية'),
                            SizedBox(height: AppSpacing.sm),
                            Text('محتوى تجريبي قصير'),
                          ],
                        ),
                      ),
                    );
                  },
                  child: const Text('فتح'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('فتح'));
      await tester.pumpAndSettle();
      expect(find.text('ورقة سفلية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('buttons expose enabled/disabled semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: <Widget>[
                FilledButton(onPressed: () {}, child: const Text('مفعل')),
                const FilledButton(onPressed: null, child: Text('معطل')),
              ],
            ),
          ),
        ),
      );

      final SemanticsNode enabledNode = tester.getSemantics(
        find.widgetWithText(FilledButton, 'مفعل'),
      );
      expect(enabledNode.flagsCollection.isButton, isTrue);
      expect(enabledNode.flagsCollection.isEnabled, Tristate.isTrue);

      final SemanticsNode disabledNode = tester.getSemantics(
        find.widgetWithText(FilledButton, 'معطل'),
      );
      expect(disabledNode.flagsCollection.isButton, isTrue);
      expect(disabledNode.flagsCollection.isEnabled, Tristate.isFalse);

      handle.dispose();
    });

    testWidgets('fields and buttons are focusable with visible focus styles', (
      WidgetTester tester,
    ) async {
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: <Widget>[
                FilledButton(
                  focusNode: node,
                  onPressed: () {},
                  child: const Text('إجراء'),
                ),
                const TextField(
                  decoration: InputDecoration(labelText: 'الاسم'),
                ),
              ],
            ),
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      final ButtonStyle style = theme.filledButtonTheme.style!;
      expect(
        style.side!.resolve(<WidgetState>{WidgetState.focused}),
        const BorderSide(color: AppColors.onPrimary, width: 2),
      );

      final OutlineInputBorder focused =
          theme.inputDecorationTheme.focusedBorder! as OutlineInputBorder;
      expect(focused.borderSide.width, 1.5);
      expect(focused.borderSide.color, AppColors.primary);
      expect(tester.takeException(), isNull);
    });

    testWidgets('key components do not overflow at 360 with long text', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const String longText =
          'نص عربي طويل جدًا لاختبار عدم تجاوز الحدود في البطاقات والأزرار والحقول';

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Text(longText),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FilledButton(onPressed: () {}, child: const Text(longText)),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text(longText),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const TextField(
                      decoration: InputDecoration(
                        labelText: 'الاسم',
                        hintText: longText,
                        helperText: longText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
