import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/components/inputs_theme.dart';

/// Pill-shaped search field with an inline clear action.
///
/// The decoration comes from [AppInputs.searchDecoration], so the field keeps
/// the approved search look without re-declaring colours or radii. The clear
/// button appears only when there is text and calls [onClear] after emptying
/// the controller.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    this.controller,
    this.hintText = 'ابحث',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.enabled = true,
    this.autofocus = false,
    this.clearTooltip = 'مسح',
    this.semanticsLabel,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool enabled;
  final bool autofocus;
  final String clearTooltip;
  final String? semanticsLabel;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late TextEditingController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _attach(widget.controller);
  }

  void _attach(TextEditingController? controller) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController();
    _controller.addListener(_handleTextChanged);
  }

  void _detach() {
    _controller.removeListener(_handleTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
  }

  void _handleTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detach();
      _attach(widget.controller);
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasText = _controller.text.isNotEmpty;

    final InputDecoration decoration =
        AppInputs.searchDecoration(hintText: widget.hintText).copyWith(
          suffixIcon: hasText
              ? IconButton(
                  // The clear action follows the field: a disabled field cannot
                  // be cleared through its suffix button either.
                  onPressed: widget.enabled ? _clear : null,
                  tooltip: widget.clearTooltip,
                  icon: const Icon(Icons.close_rounded),
                  iconSize: AppSizes.iconMd,
                )
              : null,
        );

    final Widget field = TextField(
      controller: _controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: AppTextStyles.bodyMedium,
      decoration: decoration,
    );

    if (widget.semanticsLabel == null) {
      return field;
    }

    return Semantics(label: widget.semanticsLabel, child: field);
  }
}
