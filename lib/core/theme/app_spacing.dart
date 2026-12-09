/// Central spacing and corner-radius scale for TARAWA.
///
/// Widgets must use these tokens instead of arbitrary numeric padding or
/// radius values so that spacing stays consistent across every feature.
///
/// Source of truth: `docs/frontend/UI_DEVELOPMENT_PLAN.md` §2.3.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
}

/// Central corner-radius scale.
///
/// The original TAR-01 values are unchanged. Semantic aliases and two extra
/// steps (`xxl`, `xxxl`) were added by TAR-01.1 so new surfaces can express
/// intent instead of repeating raw numbers.
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 28;
  static const double xxxl = 32;
  static const double pill = 999;

  // Semantic aliases (TAR-01.1).
  static const double field = md;
  static const double button = md;
  static const double card = lg;
  static const double panel = lg;
  static const double glass = xl;
  static const double sheet = xl;
  static const double hero = xxl;
}
