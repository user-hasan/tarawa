import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_colors.dart';
import 'package:tarawa/core/theme/app_gradients.dart';
import 'package:tarawa/core/theme/app_motion.dart';
import 'package:tarawa/core/theme/app_opacity.dart';
import 'package:tarawa/core/theme/app_shadows.dart';
import 'package:tarawa/core/theme/app_sizes.dart';
import 'package:tarawa/core/theme/app_spacing.dart';
import 'package:tarawa/core/theme/app_text_styles.dart';
import 'package:tarawa/core/theme/app_theme.dart';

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
  group('TAR-01 token freeze', () {
    test('original colours keep their exact values', () {
      expect(AppColors.primary, const Color(0xFF1B5E3A));
      expect(AppColors.primaryDark, const Color(0xFF124029));
      expect(AppColors.primaryLight, const Color(0xFFE6F0EA));
      expect(AppColors.secondary, const Color(0xFF4CAF50));
      expect(AppColors.secondaryLight, const Color(0xFFE8F5E9));
      expect(AppColors.background, const Color(0xFFFAF8F3));
      expect(AppColors.surface, const Color(0xFFFFFFFF));
      expect(AppColors.surfaceAlt, const Color(0xFFF3F0E8));
      expect(AppColors.textPrimary, const Color(0xFF263238));
      expect(AppColors.textSecondary, const Color(0xFF6B7280));
      expect(AppColors.border, const Color(0xFFE4E0D6));
      expect(AppColors.controlBorder, AppColors.textSecondary);
      expect(AppColors.disabled, const Color(0xFFBDBDBD));
      expect(AppColors.success, const Color(0xFF2E7D32));
      expect(AppColors.warning, const Color(0xFFEF6C00));
      expect(AppColors.danger, const Color(0xFFC62828));
      expect(AppColors.info, const Color(0xFF1565C0));
      expect(AppColors.successLight, const Color(0xFFE6F4EA));
      expect(AppColors.warningLight, const Color(0xFFFFF1E0));
      expect(AppColors.dangerLight, const Color(0xFFFDECEA));
      expect(AppColors.infoLight, const Color(0xFFE8F1FB));
      expect(AppColors.onPrimary, const Color(0xFFFFFFFF));
      expect(AppColors.onSecondary, const Color(0xFFFFFFFF));
      expect(AppColors.transparent, const Color(0x00000000));
    });

    test('original spacing keeps its exact values', () {
      expect(AppSpacing.xxs, 4);
      expect(AppSpacing.xs, 8);
      expect(AppSpacing.sm, 12);
      expect(AppSpacing.md, 16);
      expect(AppSpacing.lg, 20);
      expect(AppSpacing.xl, 24);
      expect(AppSpacing.xxl, 32);
      expect(AppSpacing.xxxl, 40);
      expect(AppSpacing.huge, 48);
    });

    test('original radii keep their exact values', () {
      expect(AppRadius.sm, 8);
      expect(AppRadius.md, 12);
      expect(AppRadius.lg, 16);
      expect(AppRadius.xl, 24);
      expect(AppRadius.pill, 999);
    });

    test('original text styles keep their exact sizes and weights', () {
      expect(AppTextStyles.displayLarge.fontSize, 32);
      expect(AppTextStyles.displayLarge.fontWeight, FontWeight.w700);
      expect(AppTextStyles.displayMedium.fontSize, 28);
      expect(AppTextStyles.displaySmall.fontSize, 24);
      expect(AppTextStyles.headlineLarge.fontSize, 26);
      expect(AppTextStyles.headlineMedium.fontSize, 24);
      expect(AppTextStyles.headlineSmall.fontSize, 22);
      expect(AppTextStyles.titleLarge.fontSize, 20);
      expect(AppTextStyles.titleMedium.fontSize, 16);
      expect(AppTextStyles.titleSmall.fontSize, 14);
      expect(AppTextStyles.bodyLarge.fontSize, 16);
      expect(AppTextStyles.bodyMedium.fontSize, 14);
      expect(AppTextStyles.bodySmall.fontSize, 12);
      expect(AppTextStyles.labelLarge.fontSize, 14);
      expect(AppTextStyles.labelMedium.fontSize, 12);
      expect(AppTextStyles.labelSmall.fontSize, 12);
      expect(AppTextStyles.caption.fontSize, 12);
    });

    test('original theme wiring is unchanged', () {
      final ThemeData theme = AppTheme.light;
      final CardThemeData card = theme.cardTheme;

      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.canvasColor, AppColors.background);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.textTheme.displayLarge?.fontSize, 32);
      expect(card.color, AppColors.surface);
      expect(card.elevation, 0);
      expect(card.shape, isA<RoundedRectangleBorder>());
      expect(
        (card.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppRadius.lg),
      );
      expect(theme.navigationBarTheme.height, 72);
      expect(theme.navigationBarTheme.indicatorColor, AppColors.primaryLight);
    });
  });

  group('Extended colour tokens', () {
    test('canvas and mint are opt-in and distinct from TAR-01 surfaces', () {
      expect(AppColors.canvas, const Color(0xFFF5F8F4));
      expect(AppColors.mint, const Color(0xFFDDF4E8));
      expect(AppColors.canvas, isNot(AppColors.background));
      expect(AppColors.mint, isNot(AppColors.primaryLight));
    });

    test('water palette keeps body text accessible', () {
      expect(AppColors.water, const Color(0xFF2F8F9D));
      expect(AppColors.waterDark, const Color(0xFF1F6F7A));
      expect(AppColors.waterLight, const Color(0xFFE4F5F4));
    });

    test('contrast ratios meet the documented targets', () {
      expect(
        _contrastRatio(AppColors.waterDark, AppColors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.waterDark, AppColors.waterLight),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.textPrimary, AppColors.canvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.textPrimary, AppColors.mint),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.onPrimary, AppColors.primaryDark),
        greaterThanOrEqualTo(4.5),
      );
      // The water accent is for graphics and large text only.
      expect(
        _contrastRatio(AppColors.water, AppColors.surface),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('glass tokens are translucent', () {
      expect(AppColors.glassTint.a, lessThan(1.0));
      expect(AppColors.glassTintStrong.a, greaterThan(AppColors.glassTint.a));
      expect(AppColors.glassBorder.a, lessThan(1.0));
      expect(AppColors.glassHighlight.a, lessThan(1.0));
      expect(AppColors.transparentWhite.a, 0.0);
    });
  });

  group('Opacity tokens', () {
    test('values are ordered from disabled to glass fill', () {
      expect(AppOpacity.disabled, 0.38);
      expect(AppOpacity.muted, 0.60);
      expect(AppOpacity.soft, 0.72);
      expect(AppOpacity.overlay, 0.12);
      expect(AppOpacity.press, 0.08);
      expect(AppOpacity.shadow, 0.08);
      expect(AppOpacity.glassFill, 0.55);
      expect(AppOpacity.glassFillStrong, 0.72);
      expect(AppOpacity.glassBorder, 0.60);
      expect(AppOpacity.glassHighlight, 0.40);
      expect(AppOpacity.scrim, 0.32);
      // The glass drawer samples its backdrop blur through a lighter
      // barrier than the standard scrim so the panel stays bright.
      expect(AppOpacity.drawerScrim, 0.18);
      expect(AppOpacity.drawerScrim, lessThan(AppOpacity.scrim));
      expect(AppOpacity.chartFill, 0.16);
      expect(AppOpacity.chartFillFade, 0.0);
      expect(AppOpacity.glassFillStrong, greaterThan(AppOpacity.glassFill));
      expect(AppOpacity.glassBorder, greaterThan(AppOpacity.glassHighlight));
      expect(AppOpacity.chartFill, greaterThan(AppOpacity.chartFillFade));
    });
  });

  group('Gradient tokens', () {
    test('hero gradient is directional with three stops', () {
      expect(AppGradients.hero.colors.length, 3);
      expect(AppGradients.hero.stops?.length, 3);
      expect(AppGradients.hero.begin, AlignmentDirectional.topStart);
      expect(AppGradients.hero.end, AlignmentDirectional.bottomEnd);
      expect(AppGradients.hero.colors.first, AppColors.primaryDark);
    });

    test('supporting gradients are directional and use palette colours', () {
      for (final LinearGradient gradient in <LinearGradient>[
        AppGradients.mintWash,
        AppGradients.waterWash,
        AppGradients.cardSheen,
        AppGradients.glassSheen,
        AppGradients.dangerWash,
      ]) {
        expect(gradient.colors, isNotEmpty);
        expect(gradient.begin, isA<AlignmentDirectional>());
        expect(gradient.end, isA<AlignmentDirectional>());
      }
      expect(AppGradients.glassSheen.colors.last, AppColors.transparentWhite);
      expect(AppGradients.dangerWash.colors.first, AppColors.dangerLight);
    });
  });

  group('Shadow tokens', () {
    test('shadow sets have the expected shape', () {
      expect(AppShadows.none, isEmpty);
      expect(AppShadows.sm.length, 1);
      expect(AppShadows.md.length, 1);
      expect(AppShadows.lg.length, 2);
      expect(AppShadows.glass.length, 1);
      expect(AppShadows.glow.length, 1);
    });

    test('soft neumorphism uses exactly one light and one dark shadow', () {
      expect(AppShadows.soft.length, 2);
      expect(AppShadows.soft.first.color, AppColors.shadowHighlight);
      expect(AppShadows.soft.first.offset, const Offset(-4, -4));
      expect(AppShadows.soft.last.color, AppColors.shadowAmbient);
      expect(AppShadows.soft.last.offset, const Offset(6, 6));
    });

    test('all shadows stay subtle', () {
      for (final List<BoxShadow> set in <List<BoxShadow>>[
        AppShadows.sm,
        AppShadows.md,
        AppShadows.lg,
        AppShadows.glass,
        AppShadows.soft,
        AppShadows.glow,
      ]) {
        for (final BoxShadow shadow in set) {
          if (shadow.color == AppColors.shadowHighlight) {
            // The neumorphic highlight is light, not a dark shadow.
            expect(shadow.color.a, lessThanOrEqualTo(0.75));
          } else {
            expect(shadow.color.a, lessThanOrEqualTo(0.40));
          }
        }
      }
    });
  });

  group('Size tokens', () {
    test('icon sizes increase monotonically', () {
      final List<double> icons = <double>[
        AppSizes.iconXs,
        AppSizes.iconSm,
        AppSizes.iconMd,
        AppSizes.iconLg,
        AppSizes.iconXl,
        AppSizes.iconXxl,
        AppSizes.iconHuge,
        AppSizes.iconDisplay,
      ];
      for (int i = 1; i < icons.length; i++) {
        expect(icons[i], greaterThan(icons[i - 1]));
      }
      expect(AppSizes.iconXl, 24);
    });

    test('control heights are accessible', () {
      expect(AppSizes.controlXs, 32);
      expect(AppSizes.controlLg, 48);
      expect(AppSizes.touchTarget, 48);
      expect(AppSizes.controlSm, greaterThanOrEqualTo(36));
      expect(AppSizes.controlMd, greaterThanOrEqualTo(44));
    });

    test('blur radii follow the approved limits', () {
      expect(AppSizes.blurSoft, 12);
      expect(AppSizes.blurStrong, 18);
    });

    test('reusable widget geometry is centralised', () {
      // TAR-01.3 components read these instead of hardcoding numbers.
      expect(AppSizes.progressStroke, 8);
      expect(AppSizes.progressRingSize, 96);
      expect(AppSizes.gaugeStroke, 12);
      expect(AppSizes.gaugeSize, 160);
      expect(AppSizes.gaugeAspect, inInclusiveRange(0.5, 0.7));
      expect(AppSizes.sparklineHeight, 56);
      expect(AppSizes.barChartHeight, 96);
      expect(AppSizes.barMinHeight, lessThan(AppSizes.barChartHeight));
      expect(AppSizes.barGap, 4);
      expect(AppSizes.spinnerStroke, 2);
      expect(AppSizes.chartStroke, 2);
      expect(AppSizes.statusDot, 8);
    });

    test('content and shell widths are defined', () {
      expect(AppSizes.contentMax, 1280);
      expect(AppSizes.contentMaxNarrow, 960);
      expect(AppSizes.sidebarWidth, 264);
      expect(AppSizes.railWidth, 88);
      expect(AppSizes.sidebarWidth, greaterThan(AppSizes.railWidth));
    });
  });

  group('Semantic radii', () {
    test('aliases point at the intended TAR-01 steps', () {
      expect(AppRadius.field, AppRadius.md);
      expect(AppRadius.button, AppRadius.md);
      expect(AppRadius.card, AppRadius.lg);
      expect(AppRadius.panel, AppRadius.lg);
      expect(AppRadius.glass, AppRadius.xl);
      expect(AppRadius.sheet, AppRadius.xl);
      expect(AppRadius.hero, AppRadius.xxl);
    });

    test('new radius steps extend the scale', () {
      expect(AppRadius.xxl, 28);
      expect(AppRadius.xxxl, 32);
      expect(AppRadius.xl, lessThan(AppRadius.xxl));
      expect(AppRadius.xxl, lessThan(AppRadius.xxxl));
    });
  });

  group('Numeric typography', () {
    test('metric styles use tabular figures', () {
      for (final TextStyle style in <TextStyle>[
        AppTextStyles.metricXl,
        AppTextStyles.metricLg,
        AppTextStyles.metricMd,
        AppTextStyles.metricSm,
        AppTextStyles.delta,
      ]) {
        expect(style.fontFeatures, isNotNull);
        expect(
          style.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
      }
    });

    test('metric sizes decrease from xl to sm', () {
      expect(AppTextStyles.metricXl.fontSize, 40);
      expect(AppTextStyles.metricLg.fontSize, 32);
      expect(AppTextStyles.metricMd.fontSize, 24);
      expect(AppTextStyles.metricSm.fontSize, 18);
      expect(
        AppTextStyles.metricXl.fontSize,
        greaterThan(AppTextStyles.metricLg.fontSize!),
      );
    });

    test('unit and delta styles are defined without tabular requirement', () {
      expect(AppTextStyles.unit.fontSize, 13);
      expect(AppTextStyles.delta.fontSize, 12);
      expect(AppTextStyles.unit.color, AppColors.textSecondary);
      expect(AppTextStyles.delta.color, AppColors.textSecondary);
    });

    test('composed text theme still contains exactly the TAR-01 entries', () {
      final TextTheme theme = AppTextStyles.textTheme;
      expect(theme.displayLarge, AppTextStyles.displayLarge);
      expect(theme.displayMedium, AppTextStyles.displayMedium);
      expect(theme.displaySmall, AppTextStyles.displaySmall);
      expect(theme.headlineLarge, AppTextStyles.headlineLarge);
      expect(theme.headlineMedium, AppTextStyles.headlineMedium);
      expect(theme.headlineSmall, AppTextStyles.headlineSmall);
      expect(theme.titleLarge, AppTextStyles.titleLarge);
      expect(theme.titleMedium, AppTextStyles.titleMedium);
      expect(theme.titleSmall, AppTextStyles.titleSmall);
      expect(theme.bodyLarge, AppTextStyles.bodyLarge);
      expect(theme.bodyMedium, AppTextStyles.bodyMedium);
      expect(theme.bodySmall, AppTextStyles.bodySmall);
      expect(theme.labelLarge, AppTextStyles.labelLarge);
      expect(theme.labelMedium, AppTextStyles.labelMedium);
      expect(theme.labelSmall, AppTextStyles.labelSmall);
      // Metric styles are intentionally not part of the global text theme.
      expect(theme.titleLarge, isNot(AppTextStyles.metricLg));
    });
  });

  group('Motion tokens', () {
    test('durations are ordered and bounded', () {
      expect(AppMotion.instant, const Duration(milliseconds: 90));
      expect(AppMotion.fast, const Duration(milliseconds: 150));
      expect(AppMotion.normal, const Duration(milliseconds: 220));
      expect(AppMotion.slow, const Duration(milliseconds: 320));
      expect(AppMotion.page, const Duration(milliseconds: 260));
      expect(
        AppMotion.instant.inMilliseconds,
        lessThan(AppMotion.fast.inMilliseconds),
      );
      expect(
        AppMotion.fast.inMilliseconds,
        lessThan(AppMotion.normal.inMilliseconds),
      );
      expect(
        AppMotion.normal.inMilliseconds,
        lessThan(AppMotion.slow.inMilliseconds),
      );
      expect(AppMotion.slow.inMilliseconds, lessThanOrEqualTo(320));
    });

    test('curves and press constants are defined', () {
      expect(AppMotion.standard, isNotNull);
      expect(AppMotion.emphasized, isNotNull);
      expect(AppMotion.entrance, isNotNull);
      expect(AppMotion.exit, isNotNull);
      expect(AppMotion.pressScale, 0.98);
      expect(AppMotion.maxStaggerItems, 6);
      expect(
        AppMotion.stagger.inMilliseconds,
        lessThan(AppMotion.fast.inMilliseconds),
      );
    });

    test('page transitions builder is a const PageTransitionsBuilder', () {
      const AppPageTransitionsBuilder builder = AppPageTransitionsBuilder();
      expect(builder, isA<PageTransitionsBuilder>());
    });
  });
}
