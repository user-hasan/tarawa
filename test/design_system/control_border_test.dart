import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_gradients.dart';
import 'package:tarawa/core/theme/app_shadows.dart';
import 'package:tarawa/core/theme/app_spacing.dart';
import 'package:tarawa/core/theme/app_theme.dart';
import 'package:tarawa/core/theme/components/cards_theme.dart';
import 'package:tarawa/core/theme/components/feedback_theme.dart';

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

  group('TAR-01.3 control borders', () {
    test('controlBorder aliases an existing colour and meets 3:1', () {
      // No new colour is introduced: the semantic token aliases textSecondary.
      expect(AppColors.controlBorder, AppColors.textSecondary);

      for (final Color background in <Color>[
        AppColors.surface,
        AppColors.background,
        AppColors.surfaceAlt,
      ]) {
        expect(
          _contrastRatio(AppColors.controlBorder, background),
          greaterThanOrEqualTo(3.0),
          reason: 'controlBorder must stay visible on $background',
        );
      }

      // The decorative border token remains below the non-text floor; that is
      // why controls do not use it.
      expect(
        _contrastRatio(AppColors.border, AppColors.surface),
        lessThan(3.0),
      );
    });

    test('text field borders use controlBorder in the normal states', () {
      final InputDecorationThemeData input = theme.inputDecorationTheme;

      expect(
        (input.border! as OutlineInputBorder).borderSide.color,
        AppColors.controlBorder,
      );
      expect(
        (input.enabledBorder! as OutlineInputBorder).borderSide.color,
        AppColors.controlBorder,
      );
      expect(
        (input.focusedBorder! as OutlineInputBorder).borderSide.color,
        AppColors.primary,
      );
      expect(
        (input.errorBorder! as OutlineInputBorder).borderSide.color,
        AppColors.danger,
      );
      expect(
        (input.disabledBorder! as OutlineInputBorder).borderSide.color,
        AppColors.disabled,
      );
    });

    test('chip and segmented controls use controlBorder', () {
      expect(
        theme.chipTheme.side,
        const BorderSide(color: AppColors.controlBorder),
      );

      final ButtonStyle style = theme.segmentedButtonTheme.style!;
      expect(
        style.side!.resolve(<WidgetState>{}),
        const BorderSide(color: AppColors.controlBorder),
      );
      expect(
        style.side!.resolve(<WidgetState>{WidgetState.selected}),
        const BorderSide(color: AppColors.primary),
      );
      expect(
        style.side!.resolve(<WidgetState>{WidgetState.disabled}),
        const BorderSide(color: AppColors.disabled),
      );
    });

    test('tab indicator no longer overshoots', () {
      expect(
        theme.tabBarTheme.indicatorAnimation,
        TabIndicatorAnimation.linear,
      );
    });

    test('unknown status maps to neutral tokens', () {
      expect(AppFeedback.statusBackground(null), AppColors.surfaceAlt);
      expect(AppFeedback.statusForeground(null), AppColors.textSecondary);
    });

    test('hero card preset is built from shared tokens', () {
      final AppCardStyle hero = AppCardStyles.hero;
      expect(hero.decoration.gradient, AppGradients.hero);
      expect(hero.decoration.boxShadow, AppShadows.glow);
      expect(hero.borderRadius, BorderRadius.circular(AppRadius.hero));
    });
  });
}
