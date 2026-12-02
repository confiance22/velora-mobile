import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/validators.dart';
import 'package:velora_app/core/widgets/auth_layout.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_field.dart';
import 'package:velora_app/core/widgets/vel_logo.dart';
import 'package:velora_app/core/widgets/vel_text_field.dart' show VelInputLock;
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final ConfettiController _confetti = ConfettiController(
    duration: const Duration(seconds: 2),
  );

  int _step = 0;
  bool _terms = false;
  bool _nameValid = false;
  bool _emailValid = false;
  bool _phoneValid = false;
  bool _passwordValid = false;
  String? _welcomeName;

  @override
  void initState() {
    super.initState();
    for (final node in <FocusNode>[
      _nameFocus,
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
    ]) {
      node.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    for (final node in <FocusNode>[
      _nameFocus,
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
    ]) {
      node
        ..removeListener(_onFocusChanged)
        ..dispose();
    }
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    final focus = <FocusNode>[
      _nameFocus,
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
    ].where((node) => node.hasFocus).firstOrNull;
    if (focus == null) return;
    final fieldContext = focus.context;
    if (fieldContext == null) return;
    unawaited(
      Scrollable.ensureVisible(
        fieldContext,
        duration: VelMotion.duration(context, VelMotion.standard),
        curve: VelMotion.curve,
        alignment: 0.45,
      ),
    );
  }

  void _back() {
    unawaited(HapticFeedback.selectionClick());
    FocusScope.of(context).unfocus();
    if (_step == 0) {
      context.go('/login');
      return;
    }
    setState(() => _step = 0);
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    unawaited(HapticFeedback.selectionClick());
    if (_step == 0) {
      FocusScope.of(context).unfocus();
      setState(() => _step = 1);
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    if (!_terms || _welcomeName != null) return;
    FocusScope.of(context).unfocus();
    final user = await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _name.text.trim(),
          email: Validators.normalizeEmail(_email.text),
          phone: _phone.text.trim(),
          password: _password.text,
        );
    if (!mounted || user == null) return;

    final firstName = user.fullName.trim().split(RegExp(r'\s+')).first;
    setState(() => _welcomeName = firstName.isEmpty ? 'Rider' : firstName);
    unawaited(HapticFeedback.mediumImpact());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _confetti.play();
    });
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 1700), () {
        if (mounted) context.go('/home');
      }),
    );
  }

  void _retry() {
    ref.read(authControllerProvider.notifier).clearError();
    unawaited(_submit());
  }

  String? _bannerText(String? error) {
    if (error == null) return null;
    final text = error.toLowerCase();
    if (text.contains('connection') ||
        text.contains('internet') ||
        text.contains('timeout')) {
      return 'You’re offline. Check your connection, then try again.';
    }
    return error;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final reduced = VelMotion.reduced(context);
    final identityValid = _nameValid && _emailValid && _phoneValid;
    final canContinue = _step == 0
        ? identityValid && !state.isLoading
        : _passwordValid && _terms && !state.isLoading && _welcomeName == null;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fill(
          child: VeloraAuthLayout(
            header: AnimatedSwitcher(
              duration: VelMotion.duration(context, VelMotion.standard),
              switchInCurve: VelMotion.curve,
              switchOutCurve: VelMotion.curve,
              child: VeloraAuthHeader(
                key: ValueKey<int>(_step),
                eyebrow: _step == 0 ? 'New rider' : 'One last step',
                title: _step == 0 ? 'Make it\nofficial.' : 'Secure your\nride.',
                subtitle: _step == 0
                    ? 'Create your account and unlock the whole fleet.'
                    : 'Choose a password and you’re ready to roll.',
                step: _step == 0 ? '01 / 02' : '02 / 02',
                onBack: _back,
                animatedHero: false,
              ),
            ),
            sheet: Form(
              key: _formKey,
              child: AutofillGroup(
                child: VelInputLock(
                  locked: state.isLoading || _welcomeName != null,
                  child: AnimatedSize(
                    duration: VelMotion.duration(context, VelMotion.standard),
                    curve: VelMotion.curve,
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        VeloraAuthSectionLabel(
                          label: _step == 0
                              ? 'Your details'
                              : 'Create password',
                          trailing: 'STEP ${_step + 1} / 2',
                        ),
                        const SizedBox(height: 10),
                        _Progress(step: _step),
                        const SizedBox(height: 20),
                        if (_step == 0) ...<Widget>[
                          VelField(
                            label: 'Full name',
                            controller: _name,
                            focusNode: _nameFocus,
                            hint: 'Ada Rider',
                            prefixIcon: PhosphorIconsRegular.user,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[AutofillHints.name],
                            validator: Validators.name,
                            onChanged: (value) => setState(
                              () => _nameValid = Validators.name(value) == null,
                            ),
                            onSubmitted: (_) =>
                                FocusScope.of(context).nextFocus(),
                          ),
                          const SizedBox(height: 14),
                          VelField(
                            label: 'Email address',
                            controller: _email,
                            focusNode: _emailFocus,
                            hint: 'rider@velora.com',
                            prefixIcon: PhosphorIconsRegular.envelope,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[AutofillHints.email],
                            validator: Validators.email,
                            onChanged: (value) => setState(
                              () =>
                                  _emailValid = Validators.email(value) == null,
                            ),
                            onSubmitted: (_) =>
                                FocusScope.of(context).nextFocus(),
                          ),
                          const SizedBox(height: 14),
                          VelField(
                            label: 'Phone number',
                            controller: _phone,
                            focusNode: _phoneFocus,
                            hint: '+1 555 010 2030',
                            prefixIcon: PhosphorIconsRegular.phone,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[
                              AutofillHints.telephoneNumber,
                            ],
                            validator: Validators.phone,
                            onChanged: (value) => setState(
                              () =>
                                  _phoneValid = Validators.phone(value) == null,
                            ),
                            onSubmitted: (_) => unawaited(_continue()),
                          ),
                        ] else ...<Widget>[
                          VelField(
                            label: 'Password',
                            controller: _password,
                            focusNode: _passwordFocus,
                            hint: 'At least 8 characters',
                            prefixIcon: PhosphorIconsRegular.lockKey,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const <String>[
                              AutofillHints.newPassword,
                            ],
                            validator: Validators.password,
                            onChanged: (value) => setState(
                              () => _passwordValid =
                                  Validators.password(value) == null,
                            ),
                            onSubmitted: (_) {
                              if (canContinue) unawaited(_continue());
                            },
                          ),
                          const SizedBox(height: 12),
                          _StrengthMeter(value: _password.text),
                          const SizedBox(height: 14),
                          _TermsCheck(
                            value: _terms,
                            onChanged: (value) =>
                                setState(() => _terms = value),
                          ),
                        ],
                        VeloraAuthErrorBanner(
                          message: _bannerText(state.error),
                          onRetry: state.error == null ? null : _retry,
                        ),
                        const SizedBox(height: 20),
                        VelButton(
                          label: _step == 0 ? 'Continue' : 'Create account',
                          icon: _step == 0
                              ? PhosphorIconsRegular.arrowRight
                              : PhosphorIconsRegular.check,
                          loading: state.isLoading,
                          onPressed: canContinue ? _continue : null,
                          semanticLabel: canContinue
                              ? (_step == 0 ? 'Continue' : 'Create account')
                              : _step == 0
                              ? 'Enter your name, email and phone to continue'
                              : 'Enter a valid password and accept the terms',
                        ),
                        const SizedBox(height: 16),
                        VeloraAuthAccountLink(
                          prompt: 'Already a rider?',
                          action: 'Sign in',
                          onTap: () => context.go('/login'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ).animate().fadeIn(
          duration: reduced ? Duration.zero : VelMotion.standard,
        ),
        if (_welcomeName != null)
          _WelcomeOverlay(name: _welcomeName!, controller: _confetti),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Row(
      children: <Widget>[
        for (var i = 0; i < 2; i++) ...<Widget>[
          Expanded(
            child: AnimatedContainer(
              duration: VelMotion.duration(context, VelMotion.standard),
              curve: VelMotion.curve,
              height: 4,
              decoration: BoxDecoration(
                color: i <= step ? velora.accentStrong : velora.borderColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (i == 0) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final score = Validators.passwordStrength(value);
    final colour = switch (score) {
      1 => AppColors.danger,
      2 => AppColors.warning,
      3 => AppColors.sky400,
      4 => AppColors.success,
      _ => velora.borderColor,
    };
    const labels = <String>['', 'Too short', 'Fair', 'Good', 'Strong'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (var i = 0; i < 4; i++) ...<Widget>[
              Expanded(
                child: AnimatedContainer(
                  duration: VelMotion.duration(context, VelMotion.fast),
                  curve: VelMotion.curve,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < score ? colour : velora.borderColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              if (i < 3) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 7),
        Text(
          score == 0 ? 'Use at least 8 characters' : labels[score],
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: score == 0 ? velora.textSecondary : colour),
        ),
      ],
    );
  }
}

class _TermsCheck extends StatelessWidget {
  const _TermsCheck({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Semantics(
      checked: value,
      enabled: true,
      label: 'I agree to the Terms of Service and Privacy Policy',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onChanged(!value);
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AnimatedContainer(
              duration: VelMotion.duration(context, VelMotion.fast),
              curve: VelMotion.curve,
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: value ? velora.accentStrong : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: value ? velora.accentStrong : velora.borderColor,
                  width: 1.5,
                ),
              ),
              child: value
                  ? const Icon(
                      PhosphorIconsRegular.check,
                      size: 13,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'I agree to the Terms of Service and Privacy Policy.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: velora.textSecondary,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeOverlay extends StatelessWidget {
  const _WelcomeOverlay({required this.name, required this.controller});

  final String name;
  final ConfettiController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: AppColors.ink.withValues(alpha: 0.94),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              ConfettiWidget(
                confettiController: controller,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 16,
                emissionFrequency: 0.02,
                gravity: 0.14,
                colors: const <Color>[
                  AppColors.sky300,
                  AppColors.sky400,
                  AppColors.white,
                ],
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const VelMark(size: 84),
                      const SizedBox(height: 28),
                      Text(
                        'Welcome, $name',
                        textAlign: TextAlign.center,
                        style: textTheme.displaySmall?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your VELORA account is ready. Let’s ride.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.sky200,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _FirstOrNull on Iterable<FocusNode> {
  FocusNode? get firstOrNull => isEmpty ? null : first;
}
