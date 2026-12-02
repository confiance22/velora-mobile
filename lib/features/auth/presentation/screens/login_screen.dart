import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/validators.dart';
import 'package:velora_app/core/widgets/auth_layout.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_field.dart';
import 'package:velora_app/core/widgets/vel_text_field.dart' show VelInputLock;
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

// Debug-only convenience values. No credentials are shipped in source; a
// local run can supply these through --dart-define when a seed account exists.
const _riderDemoEmail = String.fromEnvironment('VELORA_DEMO_RIDER_EMAIL');
const _riderDemoPassword = String.fromEnvironment('VELORA_DEMO_RIDER_PASSWORD');
const _adminDemoEmail = String.fromEnvironment('VELORA_DEMO_ADMIN_EMAIL');
const _adminDemoPassword = String.fromEnvironment('VELORA_DEMO_ADMIN_PASSWORD');

bool get _demoCredentialsConfigured =>
    (_riderDemoEmail.isNotEmpty && _riderDemoPassword.isNotEmpty) ||
    (_adminDemoEmail.isNotEmpty && _adminDemoPassword.isNotEmpty);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _remember = true;
  bool _emailValid = false;
  bool _passwordValid = false;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onFocusChanged);
    _passwordFocus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _emailFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _passwordFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    final focus = _emailFocus.hasFocus ? _emailFocus : _passwordFocus;
    if (!focus.hasFocus) return;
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

  void _changeEmail(String value) {
    setState(() => _emailValid = Validators.email(value) == null);
  }

  void _changePassword(String value) {
    setState(() => _passwordValid = Validators.password(value) == null);
  }

  void _fillDemo({required bool admin}) {
    final email = admin ? _adminDemoEmail : _riderDemoEmail;
    final password = admin ? _adminDemoPassword : _riderDemoPassword;
    if (email.isEmpty || password.isEmpty) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _email.text = email;
      _password.text = password;
      _emailValid = Validators.email(email) == null;
      _passwordValid = Validators.password(password) == null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await ref
        .read(authControllerProvider.notifier)
        .login(
          Validators.normalizeEmail(_email.text),
          _password.text,
          remember: _remember,
        );
    if (!mounted || user == null) return;
    context.go('/home');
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

  bool _isCredentialError(String? error) {
    if (error == null) return false;
    final text = error.toLowerCase();
    if (_bannerText(error) != error) return false;
    return text.contains('password') ||
        text.contains('credential') ||
        text.contains('incorrect') ||
        text.contains('invalid') ||
        text.contains('unauthorized') ||
        text.contains('401');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final reduced = VelMotion.reduced(context);
    final canSubmit = _emailValid && _passwordValid && !state.isLoading;

    return VeloraAuthLayout(
      header: const VeloraAuthHeader(
        eyebrow: 'Welcome back',
        title: 'Your next ride\nstarts here.',
        subtitle: 'Sign in to book, track and ride VELORA bikes.',
        step: 'SIGN IN',
        showStep: false,
      ),
      sheet: Form(
        key: _formKey,
        child: AutofillGroup(
          child: VelInputLock(
            locked: state.isLoading,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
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
                  onChanged: _changeEmail,
                  onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                ),
                const SizedBox(height: 14),
                VelField(
                  label: 'Password',
                  controller: _password,
                  focusNode: _passwordFocus,
                  hint: 'At least 8 characters',
                  prefixIcon: PhosphorIconsRegular.lockKey,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.password],
                  validator: Validators.password,
                  onChanged: _changePassword,
                  onSubmitted: (_) {
                    if (canSubmit) unawaited(_submit());
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    _RememberCheck(
                      value: _remember,
                      onChanged: (value) => setState(() => _remember = value),
                    ),
                    const Spacer(),
                    if (kDebugMode && _demoCredentialsConfigured)
                      _DemoAccess(
                        onRider: () => _fillDemo(admin: false),
                        onAdmin: () => _fillDemo(admin: true),
                      ),
                  ],
                ),
                VeloraAuthErrorBanner(
                  message: _bannerText(state.error),
                  onRetry: state.error == null ? null : _retry,
                ),
                const SizedBox(height: 20),
                VelButton(
                  label: 'Sign in',
                  icon: PhosphorIconsRegular.arrowRight,
                  loading: state.isLoading,
                  onPressed: canSubmit ? _submit : null,
                  shakeToken: _isCredentialError(state.error)
                      ? state.error
                      : null,
                  semanticLabel: canSubmit
                      ? 'Sign in'
                      : 'Enter a valid email and password to sign in',
                ),
                const SizedBox(height: 18),
                VeloraAuthAccountLink(
                  prompt: 'New to VELORA?',
                  action: 'Create an account',
                  onTap: () => context.go('/register'),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: reduced ? Duration.zero : VelMotion.standard);
  }
}

class _RememberCheck extends StatelessWidget {
  const _RememberCheck({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Semantics(
      checked: value,
      enabled: true,
      label: 'Keep me signed in',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onChanged(!value);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(width: 9),
            Text(
              'Keep me signed in',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoAccess extends StatelessWidget {
  const _DemoAccess({required this.onRider, required this.onAdmin});

  final VoidCallback onRider;
  final VoidCallback onAdmin;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          PhosphorIconsRegular.lightning,
          size: 14,
          color: velora.accentStrong,
        ),
        const SizedBox(width: 5),
        TextButton(
          onPressed: onRider,
          style: TextButton.styleFrom(
            foregroundColor: velora.accentStrong,
            minimumSize: const Size(42, 36),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          child: const Text('Rider demo', style: TextStyle(fontSize: 12)),
        ),
        TextButton(
          onPressed: onAdmin,
          style: TextButton.styleFrom(
            foregroundColor: velora.accentStrong,
            minimumSize: const Size(42, 36),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          child: const Text('Admin demo', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}
