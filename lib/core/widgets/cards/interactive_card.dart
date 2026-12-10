import 'package:flutter/material.dart';

import '../../theme/components/cards_theme.dart';
import 'card_chrome.dart';

/// Card that accepts pointer input and gives press feedback.
///
/// Uses `AppCardStyles.interactive` (primary-tinted outline and `AppShadows.md`).
/// The ink response, the subtle press scale and the reduced-motion handling all
/// live in [CardChrome] so every interactive surface behaves the same way.
class InteractiveCard extends StatelessWidget {
  const InteractiveCard({
    super.key,
    required this.child,
    required this.onTap,
    this.padding,
    this.semanticsLabel,
  });

  final Widget child;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final AppCardStyle style = AppCardStyles.interactive;

    return CardChrome(
      decoration: style.decoration,
      padding: padding ?? style.padding,
      borderRadius: style.borderRadius,
      onTap: onTap,
      animatePress: true,
      semanticsLabel: semanticsLabel,
      child: child,
    );
  }
}
