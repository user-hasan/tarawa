import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/dialogs_theme.dart';

/// Accessible TARAWA dialog with scrollable content.
///
/// [AlertDialog] is created with `scrollable: true`, so long content scrolls
/// instead of overflowing, actions wrap through its built-in `OverflowBar`, and
/// the keyboard inset is handled by the dialog route. The width is capped by
/// `AppDialogs.dialog.constraints` (480 px) and the 360 px layout is fully
/// supported.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.icon,
    this.scrollable = true,
    this.semanticsLabel,
  });

  final String? title;
  final Widget? content;
  final List<Widget>? actions;
  final IconData? icon;
  final bool scrollable;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: AlertDialog(
        scrollable: scrollable,
        icon: icon == null
            ? null
            : Icon(icon, size: AppSizes.iconXl, color: AppColors.primary),
        title: title == null
            ? null
            : Text(title!, style: AppTextStyles.titleLarge),
        content: content,
        actions: actions,
      ),
    );
  }
}

/// Shows an [AppDialog] and skips the route animation under reduced motion.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? barrierLabel,
  RouteSettings? routeSettings,
}) {
  final bool reduceMotion =
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  return showDialog<T>(
    context: context,
    builder: builder,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    animationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
  );
}

/// Destructive or confirmable decision dialog.
///
/// Returns `true` only when the confirm action is tapped; dismissing the dialog
/// returns `false`, so callers never have to handle a nullable result.
Future<bool> showAppConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'تأكيد',
  String cancelLabel = 'إلغاء',
  bool destructive = false,
}) async {
  final bool? result = await showAppDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AppDialog(
        title: title,
        content: Text(message, style: AppTextStyles.bodyMedium),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          TextButton(
            style: destructive ? AppDialogs.dangerTextAction : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );

  return result ?? false;
}

/// Bottom sheet body that always scrolls its content and follows the keyboard.
///
/// Wrap arbitrary content in this widget and pass it to [showAppBottomSheet].
/// The title and actions stay pinned while the middle section scrolls, so long
/// Arabic content at text scale 2.0 never produces a vertical overflow.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.scrollable = true,
    this.padding,
    this.semanticsLabel,
  });

  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final EdgeInsetsGeometry resolvedPadding =
        padding ?? const EdgeInsets.all(AppSpacing.xl);

    final Widget body = scrollable
        ? SingleChildScrollView(
            primary: true,
            padding: resolvedPadding,
            child: child,
          )
        : Padding(padding: resolvedPadding, child: child);

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: SafeArea(
        top: false,
        child: AnimatedPadding(
          padding: EdgeInsets.only(bottom: keyboardInset),
          duration: reduceMotion ? Duration.zero : AppMotion.fast,
          curve: AppMotion.standard,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (title != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.xl,
                    end: AppSpacing.xl,
                    top: AppSpacing.sm,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(title!, style: AppTextStyles.titleLarge),
                  ),
                ),
              Flexible(child: body),
              if (actions != null && actions!.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.xl,
                    end: AppSpacing.xl,
                    bottom: AppSpacing.md,
                  ),
                  child: OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: AppSpacing.xs,
                    overflowSpacing: AppSpacing.xs,
                    children: actions!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows an [AppBottomSheet] with keyboard, safe-area and reduced-motion support.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = false,
  bool isScrollControlled = true,
  RouteSettings? routeSettings,
}) {
  final bool reduceMotion =
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  return showModalBottomSheet<T>(
    context: context,
    builder: builder,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    routeSettings: routeSettings,
    sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
  );
}
