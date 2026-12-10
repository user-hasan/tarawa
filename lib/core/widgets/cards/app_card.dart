import 'package:flutter/material.dart';

import '../../theme/components/cards_theme.dart';
import 'card_chrome.dart';

/// The standard TARAWA card.
///
/// The flat variant keeps the exact TAR-01 identity: white surface, 16px
/// radius, one hairline border and no shadow. [elevated] uses
/// `AppCardStyles.elevated`, which carries `AppShadows.md` as a `BoxShadow`.
///
/// Material elevation is deliberately `0` here: all card shadows come from
/// `AppShadows` through `AppCardStyles`, so the widget and the raw
/// `CardThemeData` can never disagree about how a card is raised.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.elevated = false,
    this.semanticsLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool elevated;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final AppCardStyle style = elevated
        ? AppCardStyles.elevated
        : AppCardStyles.standard;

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
