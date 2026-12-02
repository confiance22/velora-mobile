import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

/// A glass input with a floating label, focus ring, inline error and password
/// reveal. Wraps [FormField] so `Form.validate()` drives the error state.
class VelTextField extends StatefulWidget {
  const VelTextField({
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
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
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
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final int? maxLength;

  @override
  State<VelTextField> createState() => _VelTextFieldState();
}

class _VelTextFieldState extends State<VelTextField> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  bool _ownsFocus = false;
  bool _hidden = true;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _ownsFocus = widget.focusNode == null;
    _hidden = widget.obscureText;
    _focusNode.addListener(_onFocus);
    widget.controller.addListener(_onText);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    widget.controller.removeListener(_onText);
    if (_ownsFocus) _focusNode.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (!mounted) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  void _onText() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = velora.isDark;
    final locked = VelInputLock.of(context);
    final filled = widget.controller.text.isNotEmpty;
    final floated = _focused || filled;

    return FormField<String>(
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final error = field.errorText;
        final accent = dark ? AppColors.sky400 : AppColors.sky500;
        final ring = error != null
            ? AppColors.danger
            : _focused
            ? accent
            : velora.borderColor;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: VelMotion.duration(
                context,
                const Duration(milliseconds: 220),
              ),
              curve: VelMotion.curve,
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.darkRaised
                    : AppColors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: ring,
                  width: _focused || error != null ? 1.6 : 1,
                ),
                boxShadow: _focused && error == null
                    ? <BoxShadow>[
                        BoxShadow(
                          color: accent.withValues(alpha: 0.28),
                          blurRadius: 22,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 8, 6),
                    child: Row(
                      children: <Widget>[
                        if (widget.prefixIcon != null) ...<Widget>[
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Icon(
                              widget.prefixIcon,
                              size: 18,
                              color: _focused ? accent : velora.textSecondary,
                            ),
                          ),
                        ],
                        Expanded(
                          child: TextField(
                            controller: widget.controller,
                            focusNode: _focusNode,
                            enabled: widget.enabled && !locked,
                            obscureText: widget.obscureText && _hidden,
                            keyboardType: widget.keyboardType,
                            textInputAction: widget.textInputAction,
                            autofillHints: widget.autofillHints,
                            textCapitalization: widget.textCapitalization,
                            maxLength: widget.maxLength,
                            cursorColor: accent,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0,
                                ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 6),
                              counterText: '',
                            ),
                            onChanged: (value) {
                              field.didChange(value);
                              widget.onChanged?.call(value);
                              setState(() {});
                            },
                            onSubmitted: widget.onSubmitted,
                          ),
                        ),
                        if (widget.obscureText)
                          IconButton(
                            onPressed: locked
                                ? null
                                : () {
                                    setState(() => _hidden = !_hidden);
                                  },
                            splashRadius: 20,
                            tooltip: _hidden
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              _hidden
                                  ? PhosphorIconsRegular.eye
                                  : PhosphorIconsRegular.eyeSlash,
                              size: 19,
                              color: velora.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: widget.prefixIcon != null ? 44 : 17,
                    top: floated ? 8 : 19,
                    child: IgnorePointer(
                      child: AnimatedDefaultTextStyle(
                        duration: VelMotion.duration(
                          context,
                          const Duration(milliseconds: 180),
                        ),
                        curve: VelMotion.curve,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: floated ? 11 : 15,
                          height: 1.1,
                          letterSpacing: floated ? 0.6 : 0,
                          fontWeight: floated
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: error != null
                              ? AppColors.danger
                              : _focused
                              ? accent
                              : velora.textSecondary,
                        ),
                        child: Text(
                          floated ? widget.label.toUpperCase() : widget.label,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: VelMotion.duration(
                context,
                const Duration(milliseconds: 200),
              ),
              curve: VelMotion.curve,
              alignment: Alignment.topLeft,
              child: error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(left: 6, top: 7),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            PhosphorIconsRegular.warningCircle,
                            size: 14,
                            color: AppColors.danger,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              error,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.danger,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Locks text fields during an async submit while keeping values.
class VelInputLock extends InheritedWidget {
  const VelInputLock({super.key, required this.locked, required super.child});

  final bool locked;

  static bool of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<VelInputLock>()?.locked ??
        false;
  }

  @override
  bool updateShouldNotify(VelInputLock oldWidget) => oldWidget.locked != locked;
}
