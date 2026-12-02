import 'package:flutter/material.dart';

import 'package:velora_app/core/widgets/vel_text_field.dart';

export 'package:velora_app/core/widgets/vel_text_field.dart'
    show VelTextField, VelInputLock;

/// Source-compatible wrapper around [VelTextField] for older call sites.
class VTextField extends StatelessWidget {
  const VTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.autofillHints,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final List<String>? autofillHints;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return VelTextField(
      label: label,
      controller: controller,
      hint: hint,
      prefixIcon: prefixIcon,
      obscureText: obscureText,
      keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      autofillHints: autofillHints,
      enabled: enabled,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      textCapitalization: textCapitalization,
    );
  }
}
