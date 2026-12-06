import 'dart:ui' show Locale;

/// Global application constants for TARAWA.
///
/// Owned by the Project Lead. Routing names live in `lib/routes/` (TAR-02) and
/// are intentionally not defined here.
class AppConstants {
  const AppConstants._();

  /// Arabic application name.
  static const String appNameAr = 'طراوة';

  /// English application name.
  static const String appNameEn = 'TARAWA';

  /// Combined title used by [MaterialApp] and the window title.
  static const String appTitle = '$appNameAr | $appNameEn';

  /// Default locale for the prototype (Arabic-first).
  static const Locale defaultLocale = Locale('ar');

  /// Locales supported by the current prototype.
  static const List<Locale> supportedLocales = <Locale>[defaultLocale];

  /// Responsive breakpoints (see UI plan §7.1).
  ///
  /// `< compact` → compact, `compact ..< medium` → medium, `>= medium` →
  /// expanded.
  static const double compactBreakpoint = 600;
  static const double mediumBreakpoint = 1024;
}
