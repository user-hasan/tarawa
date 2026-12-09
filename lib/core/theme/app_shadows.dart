import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Soft elevation tokens for TARAWA (TAR-01.1).
///
/// TAR-01 kept Material elevation at `0–2`; these tokens preserve that calm
/// look by using low-alpha ambient shadows instead of heavy Material elevation.
/// They are opt-in and never applied globally.
///
/// `soft` is the only neumorphic token. It intentionally uses a physical
/// top-left/bottom-right light pair, so RTL mirrors the surrounding layout but
/// not the light source.
class AppShadows {
  const AppShadows._();

  /// No shadow. Used when a border alone should carry the surface.
  static const List<BoxShadow> none = <BoxShadow>[];

  /// Resting card shadow.
  static const List<BoxShadow> sm = <BoxShadow>[
    BoxShadow(color: AppColors.shadowSoft, blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// Hovered or emphasised card shadow.
  static const List<BoxShadow> md = <BoxShadow>[
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  /// Large floating surface shadow.
  static const List<BoxShadow> lg = <BoxShadow>[
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 36,
      offset: Offset(0, 18),
      spreadRadius: -8,
    ),
  ];

  /// Shadow used under frosted-glass cards. Kept shallow on purpose so the
  /// blur, not the shadow, defines the surface.
  static const List<BoxShadow> glass = <BoxShadow>[
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  /// Soft neumorphic pair: a light highlight top-left and a green-tinted
  /// ambient shadow bottom-right. Use sparingly, never on text or every field.
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(
      color: AppColors.shadowHighlight,
      blurRadius: 12,
      offset: Offset(-4, -4),
    ),
    BoxShadow(
      color: AppColors.shadowAmbient,
      blurRadius: 20,
      offset: Offset(6, 6),
    ),
  ];

  /// Green glow for hero surfaces. Maximum one per screen.
  static const List<BoxShadow> glow = <BoxShadow>[
    BoxShadow(color: AppColors.glow, blurRadius: 28, spreadRadius: 2),
  ];
}
