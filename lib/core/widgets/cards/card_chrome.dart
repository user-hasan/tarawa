import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../theme/app_gradients.dart';
import '../../theme/app_motion.dart';

/// Visual shell shared by every card in the TARAWA library.
///
/// It paints exactly one [BoxDecoration] (colour, gradient, border and
/// shadows), clips it to [borderRadius], optionally applies a backdrop blur
/// and a glass sheen, and installs an [InkWell] when [onTap] is provided.
///
/// Keeping this logic in one place guarantees that `AppCardStyles` remains the
/// single source of truth for card decoration and that no card re-implements
/// shadows, clipping or blur.
class CardChrome extends StatefulWidget {
  const CardChrome({
    super.key,
    required this.child,
    required this.decoration,
    required this.padding,
    required this.borderRadius,
    this.onTap,
    this.blurSigma = 0,
    this.showSheen = false,
    this.animatePress = true,
    this.overlayColor,
    this.semanticsLabel,
  }) : assert(blurSigma >= 0, 'blurSigma must not be negative');

  final Widget child;
  final BoxDecoration decoration;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  /// Backdrop blur radius. Zero skips the [BackdropFilter] entirely.
  final double blurSigma;

  /// Draws [AppGradients.glassSheen] above the tint. Glass use only.
  final bool showSheen;

  /// Applies the subtle press scale used by interactive cards.
  final bool animatePress;

  /// Ink response colour. Hero surfaces override it with white so the splash
  /// stays visible on the deep green gradient.
  final Color? overlayColor;

  final String? semanticsLabel;

  @override
  State<CardChrome> createState() => _CardChromeState();
}

class _CardChromeState extends State<CardChrome> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    Widget surface = DecoratedBox(
      decoration: widget.decoration,
      child: Stack(
        children: <Widget>[
          if (widget.showSheen)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.glassSheen,
                    borderRadius: widget.borderRadius,
                  ),
                ),
              ),
            ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap,
              overlayColor: widget.overlayColor == null
                  ? null
                  : WidgetStatePropertyAll<Color?>(widget.overlayColor),
              customBorder: RoundedRectangleBorder(
                borderRadius: widget.borderRadius,
              ),
              onHighlightChanged: widget.animatePress && widget.onTap != null
                  ? (bool value) {
                      if (value != _pressed) {
                        setState(() => _pressed = value);
                      }
                    }
                  : null,
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ],
      ),
    );

    if (widget.blurSigma > 0) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: widget.blurSigma,
          sigmaY: widget.blurSigma,
        ),
        child: surface,
      );
    }

    surface = ClipRRect(borderRadius: widget.borderRadius, child: surface);

    surface = AnimatedScale(
      scale: _pressed && !reduceMotion ? AppMotion.pressScale : 1,
      duration: reduceMotion ? Duration.zero : AppMotion.fast,
      curve: AppMotion.standard,
      child: surface,
    );

    if (widget.onTap != null) {
      surface = MouseRegion(cursor: SystemMouseCursors.click, child: surface);
    }

    if (widget.onTap != null || widget.semanticsLabel != null) {
      surface = MergeSemantics(
        child: Semantics(
          button: widget.onTap != null,
          label: widget.semanticsLabel,
          child: surface,
        ),
      );
    }

    return surface;
  }
}
