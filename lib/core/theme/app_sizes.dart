/// Shared size tokens for TARAWA (TAR-01.1).
///
/// Icons, controls, blur radii and layout widths were previously written as
/// raw numbers. Keeping them here prevents drift between screens.
class AppSizes {
  const AppSizes._();

  // Icons.
  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 22;
  static const double iconXl = 24;
  static const double iconXxl = 28;
  static const double iconHuge = 32;
  static const double iconDisplay = 40;

  // Control heights.
  static const double controlXs = 32;
  static const double controlSm = 36;
  static const double controlMd = 44;
  static const double controlLg = 48;
  static const double controlXl = 56;

  /// Minimum accessible touch target (UI plan §7.2).
  static const double touchTarget = 48;

  // Frosted-glass blur radii. `blurStrong` is reserved for exceptional cases.
  static const double blurSoft = 12;
  static const double blurStrong = 18;

  // Component geometry owned by the theme layer (TAR-01.2).
  //
  // These values describe the TARAWA component language rather than a single
  // widget, so they are shared by the theme and by the component tests.
  static const double navBarHeight = 72;
  static const double dialogMaxWidth = 480;
  static const double dragHandleWidth = 36;
  static const double dragHandleHeight = 4;
  static const double progressHeight = 6;
  static const double sliderTrackHeight = 6;
  static const double sliderThumbRadius = 10;
  static const double sliderOverlayRadius = 20;

  // Reusable widget geometry (TAR-01.3).
  static const double progressStroke = 8;
  static const double progressRingSize = 96;
  static const double gaugeStroke = 12;
  static const double gaugeSize = 160;
  static const double gaugeAspect = 0.62;
  static const double sparklineHeight = 56;
  static const double barChartHeight = 96;
  static const double barMinHeight = 4;
  static const double barGap = 4;
  static const double loadingIndicatorSize = 20;
  static const double spinnerStroke = 2;
  static const double chartStroke = 2;
  static const double statusDot = 8;

  // Content and shell widths.
  static const double contentMax = 1280;
  static const double contentMaxNarrow = 960;
  static const double sidebarWidth = 264;
  static const double railWidth = 88;

  // Avatars and badges.
  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double avatarLg = 48;
  static const double avatarHero = 56;
}
