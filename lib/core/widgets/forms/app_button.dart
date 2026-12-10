import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/components/buttons_theme.dart';

/// Visual role of an [AppButton].
enum AppButtonVariant {
  /// Primary high-emphasis action.
  filled,

  /// Medium-emphasis action.
  outlined,

  /// Low-emphasis action.
  text,

  /// Destructive action reserved for irreversible operations.
  danger,
}

/// Shared TARAWA button with loading and disabled states.
///
/// The widget does not restate any colours: it uses the `FilledButton`,
/// `OutlinedButton` and `TextButton` themes assembled in `AppTheme.light`.
/// Only the danger variant overrides the style, using `AppButtons.danger`.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.tooltip,
    this.semanticsLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// While loading, taps are ignored but the button keeps its enabled styling.
  final bool isLoading;

  /// Stretches the button to the available width.
  final bool expand;

  final String? tooltip;
  final String? semanticsLabel;

  Color _spinnerColor() {
    final bool enabled = onPressed != null;
    switch (variant) {
      case AppButtonVariant.filled:
      case AppButtonVariant.danger:
        return enabled ? AppColors.onPrimary : AppColors.textPrimary;
      case AppButtonVariant.outlined:
      case AppButtonVariant.text:
        return enabled ? AppColors.primary : AppColors.disabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    // No explicit text style: the button theme supplies `labelLarge` plus the
    // correct foreground colour for each variant, so the label can never
    // disagree with the button background (or become unreadable on filled).
    final Widget labelWidget = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    );

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: AppSizes.iconMd),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(child: labelWidget),
      ],
    );

    final Widget sizedContent = isLoading
        ? Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // Keeps the button width stable while the label is hidden.
              ExcludeSemantics(child: Opacity(opacity: 0, child: content)),
              SizedBox.square(
                dimension: AppSizes.loadingIndicatorSize,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.spinnerStroke,
                  color: _spinnerColor(),
                ),
              ),
            ],
          )
        : content;

    Widget button;
    switch (variant) {
      case AppButtonVariant.filled:
        button = FilledButton(onPressed: onPressed, child: sizedContent);
      case AppButtonVariant.outlined:
        button = OutlinedButton(onPressed: onPressed, child: sizedContent);
      case AppButtonVariant.text:
        button = TextButton(onPressed: onPressed, child: sizedContent);
      case AppButtonVariant.danger:
        button = FilledButton(
          style: AppButtons.danger,
          onPressed: onPressed,
          child: sizedContent,
        );
    }

    if (isLoading) {
      button = IgnorePointer(ignoring: true, child: button);
    }

    if (expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    // A custom label or the loading state needs one explicit semantics node.
    // The visual button is excluded so its own `ButtonStyleButton` node cannot
    // contribute a second, possibly contradictory, label or an enabled tap
    // action while loading. The visual style and the loading spinner are
    // untouched.
    if (semanticsLabel != null || isLoading) {
      button = Semantics(
        container: true,
        label: semanticsLabel ?? label,
        tooltip: tooltip,
        button: true,
        enabled: onPressed != null && !isLoading,
        onTap: isLoading ? null : onPressed,
        child: ExcludeSemantics(child: button),
      );
    }

    return button;
  }
}
