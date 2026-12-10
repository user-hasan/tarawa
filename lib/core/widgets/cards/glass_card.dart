import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';
import '../../theme/components/cards_theme.dart';
import 'card_chrome.dart';

/// Frosted-glass surface.
///
/// Uses `AppCardStyles.glass` (tint, border, shadow and blur radius) so the
/// glass look stays consistent. Maximum two glass cards per screen and never
/// inside long scrolling lists: a backdrop blur is expensive.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.semanticsLabel,
    this.blurSigma,
  }) : assert(
         blurSigma == null ||
             (blurSigma >= 0 && blurSigma <= AppSizes.blurStrong),
         'blurSigma must stay within the approved blur range',
       );

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  /// Optional override; defaults to `AppCardStyles.glass.blurSigma` (12).
  final double? blurSigma;

  @override
  Widget build(BuildContext context) {
    final AppCardStyle style = AppCardStyles.glass;

    return CardChrome(
      decoration: style.decoration,
      padding: padding ?? style.padding,
      borderRadius: style.borderRadius,
      onTap: onTap,
      animatePress: onTap != null,
      blurSigma: blurSigma ?? style.blurSigma,
      showSheen: true,
      semanticsLabel: semanticsLabel,
      child: child,
    );
  }
}
