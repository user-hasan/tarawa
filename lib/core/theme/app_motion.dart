import 'package:flutter/material.dart';

/// Motion tokens for TARAWA (TAR-01.1).
///
/// All durations, curves and page-transition behaviour live here. The theme
/// only wires [AppPageTransitionsBuilder] into `ThemeData` (TAR-01.2); widgets
/// read durations and curves from this file instead of hardcoding them.
class AppMotion {
  const AppMotion._();

  // Durations.
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration page = Duration(milliseconds: 260);
  static const Duration counter = Duration(milliseconds: 600);

  // Tooltip timing.
  static const Duration tooltipWait = Duration(milliseconds: 500);
  static const Duration tooltipShow = Duration(seconds: 2);

  // Curves.
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve entrance = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Scale applied while a pressable surface is held.
  static const double pressScale = 0.98;

  /// Delay between staggered card entrances.
  static const Duration stagger = Duration(milliseconds: 40);

  /// Stagger is clamped so long lists never feel slow.
  static const int maxStaggerItems = 6;
}

/// Fade + short slide page transition used by the TARAWA theme.
///
/// The slide follows the writing direction and the whole transition is skipped
/// when the platform or the user disables animations.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return child;
    }

    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.entrance,
      reverseCurve: AppMotion.exit,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(isRtl ? -0.02 : 0.02, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
