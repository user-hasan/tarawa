/// Semantic opacity scale for TARAWA (TAR-01.1).
///
/// Opacity values live here instead of being repeated as raw doubles such as
/// `0.55` inside widgets. Glass colours in `AppColors` embed the same values
/// for convenience; when a widget needs a custom alpha it must read it from
/// this file.
class AppOpacity {
  const AppOpacity._();

  /// Disabled content and inactive controls.
  static const double disabled = 0.38;

  /// De-emphasised metadata that must stay readable.
  static const double muted = 0.60;

  /// Softly faded content such as background decoration.
  static const double soft = 0.72;

  /// Standard state overlay for hover and focus.
  static const double overlay = 0.12;

  /// Stronger overlay for pressed controls.
  ///
  /// Kept as a named token so component themes never multiply [overlay] by a
  /// magic factor.
  static const double overlayStrong = 0.18;

  /// Very light state overlay used on coloured surfaces.
  static const double subtleOverlay = 0.06;

  /// Press overlay applied by the `Pressable` widget.
  static const double press = 0.08;

  /// Ambient shadow alpha.
  static const double shadow = 0.08;

  /// Modal barrier behind dialogs and sheets.
  static const double scrim = 0.32;

  /// Lighter barrier behind the phone glass drawer.
  ///
  /// The drawer is a frosted-glass panel: its backdrop blur samples the page
  /// *through* this barrier, so the standard [scrim] would turn the glass
  /// grey. A lighter barrier keeps the blur bright while still dimming the
  /// page enough to read as modal.
  static const double drawerScrim = 0.18;

  /// Default frosted-glass fill.
  static const double glassFill = 0.55;

  /// Stronger glass fill for surfaces that need more legibility.
  static const double glassFillStrong = 0.72;

  /// Glass border.
  static const double glassBorder = 0.60;

  /// Glass highlight and sheen.
  static const double glassHighlight = 0.40;

  /// Area fill under a sparkline or mini chart.
  static const double chartFill = 0.16;

  /// Fade-out stop for chart area gradients.
  static const double chartFillFade = 0.0;
}
