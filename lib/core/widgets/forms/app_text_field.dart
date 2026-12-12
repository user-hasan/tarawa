import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

/// Standard TARAWA text field.
///
/// Borders, radii, colours and error styles come from
/// `theme.inputDecorationTheme`; this widget only adds the field API and keeps
/// the decoration minimal so it never overrides the theme. Long Arabic text
/// wraps naturally when [maxLines] is greater than one.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.minLines,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.autofillHints,
    this.autovalidateMode,
  }) : assert(
         suffix == null || suffixIcon == null,
         'pass either suffix or suffixIcon, not both',
       ),
       assert(maxLines == -1 || maxLines >= 1, 'maxLines must be >= 1 or -1');

  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;
  final bool obscureText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;

  /// Interactive suffix widget (e.g. a password visibility toggle).
  ///
  /// Takes precedence over [suffixIcon]; the two must not be combined.
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final int? minLines;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      minLines: minLines,
      focusNode: focusNode,
      readOnly: readOnly,
      onTap: onTap,
      autofillHints: autofillHints,
      autovalidateMode: autovalidateMode,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: AppSizes.iconMd),
        suffixIcon:
            suffix ??
            (suffixIcon == null
                ? null
                : Icon(suffixIcon, size: AppSizes.iconMd)),
      ),
    );
  }
}
