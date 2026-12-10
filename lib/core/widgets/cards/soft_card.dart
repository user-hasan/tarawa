import 'package:flutter/material.dart';

import '../../theme/components/cards_theme.dart';
import 'card_chrome.dart';

/// Opt-in neumorphic surface.
///
/// Uses `AppCardStyles.soft` (a light highlight and a green-tinted ambient
/// shadow). It is intentionally not the default card: the TAR-01 flat surface
/// remains the standard, and a soft card is only used for one or two focal
/// elements per screen.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.semanticsLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final AppCardStyle style = AppCardStyles.soft;

    return CardChrome(
      decoration: style.decoration,
      padding: padding ?? style.padding,
      borderRadius: style.borderRadius,
      onTap: onTap,
      animatePress: onTap != null,
      semanticsLabel: semanticsLabel,
      child: child,
    );
  }
}
