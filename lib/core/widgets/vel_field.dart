import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/vel_text_field.dart' show VelInputLock;

/// The VELORA form field.
///
/// A 64px ice tile carries a 40px ink badge, a floating label, a Light-Line
/// focus tracer and inline validation. All validation still comes from the
/// caller's [validator]; this widget only renders its result.
class VelField extends StatefulWidget {
  const VelField({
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
  State<VelField> createState() => _VelFieldState();
}

class _VelFieldState extends State<VelField>
    with SingleTickerProviderStateMixin {
  static const List<String> _emailDomains = <String>[
    '@gmail.com',
    '@outlook.com',
    '@velora.com',
  ];

  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  bool _ownsFocus = false;
  bool _hidden = true;
  bool _focused = false;
  bool _wasValid = false;
  String? _lastError;
  FormFieldState<String>? _field;

  @override
  void initState() {
    super.initState();
    _ownsFocus = widget.focusNode == null;
    _hidden = widget.obscureText;
    _focusNode.addListener(_onFocus);
    widget.controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(covariant VelField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _hidden = widget.obscureText;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    widget.controller.removeListener(_onText);
    _shake.dispose();
    if (_ownsFocus) _focusNode.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (!mounted) return;
    final focused = _focusNode.hasFocus;
    if (focused == _focused) return;
    setState(() => _focused = focused);
    if (focused) unawaited(HapticFeedback.selectionClick());
  }

  void _onText() {
    if (!mounted) return;
    _field?.didChange(widget.controller.text);
    setState(() {});
  }

  void _observeError(String? error) {
    if (error == _lastError) return;
    _lastError = error;
    if (error == null || VelMotion.reduced(context)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _shake.forward(from: 0);
    });
  }

  bool _isValid(String? error) {
    final value = widget.controller.text.trim();
    if (value.isEmpty || error != null) return false;
    return widget.validator?.call(value) == null;
  }

  void _changeValue(FormFieldState<String> field, String value) {
    field.didChange(value);
    final valid = _isValid(field.errorText);
    if (valid && !_wasValid) unawaited(HapticFeedback.lightImpact());
    _wasValid = valid;
    widget.onChanged?.call(value);
  }

  void _clear(FormFieldState<String> field) {
    unawaited(HapticFeedback.selectionClick());
    widget.controller
      ..clear()
      ..selection = const TextSelection.collapsed(offset: 0);
    _wasValid = false;
    _changeValue(field, '');
  }

  void _appendDomain(FormFieldState<String> field, String domain) {
    final local = widget.controller.text.trim().split('@').first;
    if (local.isEmpty) return;
    final value = '$local$domain';
    widget.controller
      ..text = value
      ..selection = TextSelection.fromPosition(
        TextPosition(offset: value.length),
      );
    _wasValid = _isValid(field.errorText);
    _changeValue(field, value);
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = velora.isDark;
    final locked = !widget.enabled || VelInputLock.of(context);
    final accent = dark ? AppColors.sky400 : AppColors.sky500;
    final filled = widget.controller.text.isNotEmpty;
    final showDomains =
        widget.keyboardType == TextInputType.emailAddress &&
        _focused &&
        !widget.controller.text.contains('@');

    return FormField<String>(
      initialValue: widget.controller.text,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        _field = field;
        final error = field.errorText;
        _observeError(error);
        final valid = _isValid(error);
        final floated = _focused || filled;
        final labelColor = error != null
            ? AppColors.danger
            : _focused
            ? accent
            : velora.textSecondary;

        final tile = AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final decay = 1 - _shake.value;
            final offset = math.sin(_shake.value * math.pi * 8) * 9 * decay;
            return Transform.translate(offset: Offset(offset, 0), child: child);
          },
          child: AnimatedContainer(
            duration: VelMotion.duration(context, VelMotion.fast),
            curve: VelMotion.curve,
            height: 64,
            decoration: BoxDecoration(
              color: dark ? AppColors.darkSurface : const Color(0xFFEEF7FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: error != null
                    ? AppColors.danger.withValues(alpha: 0.55)
                    : dark
                    ? AppColors.hairlineDark
                    : AppColors.hairlineLight,
                width: error != null || _focused ? 1.4 : 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: dark
                      ? AppColors.ink.withValues(alpha: 0.45)
                      : AppColors.sky600.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: <Widget>[
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[Color(0x1405080B), Color(0x0005080B)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 12,
                    child: Semantics(
                      label: 'Field icon',
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.sky600.withValues(alpha: 0.28),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: <Color>[AppColors.sky400, AppColors.sky600],
                          ).createShader(bounds),
                          blendMode: BlendMode.srcIn,
                          child: Icon(
                            widget.prefixIcon ?? PhosphorIconsRegular.receipt,
                            size: 20,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(60, 12, 8, 10),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: widget.controller,
                            focusNode: _focusNode,
                            enabled: !locked,
                            obscureText: widget.obscureText && _hidden,
                            keyboardType: widget.keyboardType,
                            textInputAction: widget.textInputAction,
                            autofillHints: widget.autofillHints,
                            textCapitalization: widget.textCapitalization,
                            maxLength: widget.maxLength,
                            cursorColor: accent,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w500),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              hintText: floated ? widget.hint : null,
                              hintStyle: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: velora.textSecondary.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 6,
                              ),
                              counterText: '',
                            ),
                            onChanged: (value) => _changeValue(field, value),
                            onSubmitted: widget.onSubmitted,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (valid && !locked)
                              Semantics(
                                label: 'Valid field',
                                child: const Padding(
                                  padding: EdgeInsets.only(right: 2),
                                  child: Icon(
                                    PhosphorIconsFill.checkCircle,
                                    size: 18,
                                    color: AppColors.sky500,
                                  ),
                                ),
                              ),
                            if (filled && !locked)
                              Semantics(
                                label: 'Clear field',
                                child: SizedBox(
                                  width: 30,
                                  height: 30,
                                  child: IconButton(
                                    onPressed: () => _clear(field),
                                    tooltip: 'Clear',
                                    splashRadius: 18,
                                    padding: EdgeInsets.zero,
                                    iconSize: 17,
                                    icon: Icon(
                                      PhosphorIconsRegular.x,
                                      color: velora.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            if (widget.obscureText)
                              Semantics(
                                label: _hidden
                                    ? 'Show password'
                                    : 'Hide password',
                                child: SizedBox(
                                  width: 30,
                                  height: 30,
                                  child: IconButton(
                                    onPressed: locked
                                        ? null
                                        : () => setState(
                                            () => _hidden = !_hidden,
                                          ),
                                    tooltip: _hidden
                                        ? 'Show password'
                                        : 'Hide password',
                                    splashRadius: 18,
                                    padding: EdgeInsets.zero,
                                    iconSize: 17,
                                    icon: Icon(
                                      _hidden
                                          ? PhosphorIconsRegular.eye
                                          : PhosphorIconsRegular.eyeSlash,
                                      color: velora.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 60,
                    top: floated ? 8 : 20,
                    child: IgnorePointer(
                      child: AnimatedDefaultTextStyle(
                        duration: VelMotion.duration(
                          context,
                          const Duration(milliseconds: 180),
                        ),
                        curve: VelMotion.curve,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: floated ? 10.5 : 15,
                          height: 1.1,
                          letterSpacing: floated ? 0.6 : 0,
                          fontWeight: floated
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: labelColor,
                        ),
                        child: Text(
                          floated ? widget.label.toUpperCase() : widget.label,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 60,
                    right: 12,
                    bottom: 0,
                    height: 2,
                    child: AnimatedScale(
                      scale: _focused ? 1 : 0,
                      alignment: Alignment.centerLeft,
                      duration: VelMotion.duration(context, VelMotion.fast),
                      curve: VelMotion.curve,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(
                            colors: <Color>[AppColors.sky400, AppColors.sky600],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            tile,
            AnimatedSize(
              duration: VelMotion.duration(context, VelMotion.fast),
              curve: VelMotion.curve,
              alignment: Alignment.topLeft,
              child: showDomains && !locked
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8, left: 4),
                      child: Wrap(
                        spacing: 6,
                        children: <Widget>[
                          for (final domain in _emailDomains)
                            Semantics(
                              button: true,
                              label: 'Use $domain',
                              child: InkWell(
                                onTap: () => _appendDomain(field, domain),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: velora.accentSoft,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.sky400.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    domain,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: velora.accentStrong,
                                          fontSize: 10,
                                          letterSpacing: 0,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            AnimatedSize(
              duration: VelMotion.duration(context, VelMotion.fast),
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
