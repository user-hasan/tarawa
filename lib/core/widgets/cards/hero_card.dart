import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_opacity.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/cards_theme.dart';
import 'card_chrome.dart';

/// Deep-green gradient card for the single most important item on a screen.
///
/// The gradient and glow come from `AppCardStyles.hero`; all foreground text is
/// [AppColors.onPrimary] so it stays above 4.5:1 on every stop of the gradient.
/// Use at most one hero card per screen.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.child,
    this.onTap,
    this.semanticsLabel,
  });

  /// Primary headline. Rendered with [AppTextStyles.headlineSmall].
  final String? title;

  /// Supporting line. Rendered with [AppTextStyles.bodyMedium].
  final String? subtitle;

  final Widget? leading;
  final Widget? trailing;

  /// Optional body content rendered under the header.
  final Widget? child;

  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final AppCardStyle style = AppCardStyles.hero;

    final List<Widget> column = <Widget>[];

    if (title != null ||
        subtitle != null ||
        leading != null ||
        trailing != null) {
      column.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (leading != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: IconTheme(
                  data: const IconThemeData(color: AppColors.onPrimary),
                  child: leading!,
                ),
              ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (title != null)
                    Text(
                      title!,
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  if (title != null && subtitle != null)
                    const SizedBox(height: AppSpacing.xxs),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              IconTheme(
                data: const IconThemeData(color: AppColors.onPrimary),
                child: trailing!,
              ),
          ],
        ),
      );
    }

    if (child != null) {
      if (column.isNotEmpty) {
        column.add(const SizedBox(height: AppSpacing.md));
      }
      column.add(child!);
    }

    return CardChrome(
      decoration: style.decoration,
      padding: style.padding,
      borderRadius: style.borderRadius,
      onTap: onTap,
      animatePress: onTap != null,
      overlayColor: AppColors.onPrimary.withValues(alpha: AppOpacity.overlay),
      semanticsLabel: semanticsLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: column,
      ),
    );
  }
}
