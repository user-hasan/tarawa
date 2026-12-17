import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';

/// Shared frosted-nature agricultural backdrop for Splash and Login screens.
///
/// Uses the approved background assets (`bg_login.jpg` and
/// `bg_login_leaf_decor.png`) layered beneath a directional canvas wash so
/// foreground glass cards and green typography retain clear contrast across
/// phone, tablet, and desktop surfaces.
class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    required this.child,
    this.showBottomLeafDecor = true,
  });

  static const String backgroundAsset =
      'assets/images/backgrounds/bg_login.jpg';
  static const String leafDecorAsset =
      'assets/images/backgrounds/bg_login_leaf_decor.png';

  final Widget child;
  final bool showBottomLeafDecor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.canvas),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            backgroundAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            excludeFromSemantics: true,
          ),
          // Gentle top glow + serene mint/canvas fade toward the lower half so
          // both white-frosted cards and dark green text stay legible.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  AppColors.transparentWhite,
                  AppColors.transparentWhite,
                  AppColors.canvas.withValues(
                    alpha: AppOpacity.glassFillStrong,
                  ),
                  AppColors.mint,
                ],
                stops: const <double>[0.0, 0.36, 0.68, 1.0],
              ),
            ),
          ),
          if (showBottomLeafDecor)
            Positioned(
              left: -24,
              bottom: -16,
              child: IgnorePointer(
                child: Opacity(
                  opacity: AppOpacity.soft,
                  child: Image.asset(
                    leafDecorAsset,
                    width: 196,
                    height: 196,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
