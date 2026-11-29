import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/validators.dart';
import 'package:velora_app/core/widgets/auth_layout.dart';
import 'package:velora_app/core/widgets/toast.dart';
import 'package:velora_app/core/widgets/v_button.dart';
import 'package:velora_app/core/widgets/v_text_field.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await ref
        .read(authControllerProvider.notifier)
        .login(_email.text.trim(), _password.text, remember: _remember);
    if (!mounted) return;
    if (user != null) {
      showVeloraToast(
        context,
        'Welcome back, ${user.fullName.split(' ').first}',
      );
      context.go('/home');
      return;
    }
    final error = ref.read(authControllerProvider).error;
    if (error != null) showVeloraToast(context, error, error: true);
  }

  void _fillDemo({required bool admin}) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _email.text = admin ? 'admin@velora.com' : 'demo@velora.com';
      _password.text = admin ? 'Admin@123' : 'Rider@123';
    });
    _formKey.currentState?.validate();
  }

  Future<void> _requestPasswordReset() async {
    final uri = Uri.parse(
      'mailto:support@velora.com?subject=VELORA%20password%20reset',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {
      // Fall through to the device-level message below.
    }
    if (!mounted) return;
    showVeloraToast(
      context,
      'No email app is available on this device.',
      error: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final reduced = MotionUtils.reduced(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final linkColor = isDark ? AppColors.lightBlue : AppColors.black;

    return VeloraAuthLayout(
      header: const VeloraAuthHeader(
        eyebrow: 'Welcome back',
        title: 'Your next ride\nstarts here.',
        subtitle: 'Sign in to book, track and ride VELORA bikes.',
        step: '01 / 02',
      ),
      sheet:
          Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const VeloraAuthSectionLabel(
                      label: 'Secure sign in',
                      trailing: 'MEMBERS ONLY',
                    ),
                    const SizedBox(height: 16),
                    _DemoAccess(
                      onRider: () => _fillDemo(admin: false),
                      onAdmin: () => _fillDemo(admin: true),
                    ),
                    const SizedBox(height: 20),
                    VTextField(
                      label: 'Email address',
                      controller: _email,
                      hint: 'rider@velora.com',
                      prefixIcon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const <String>[AutofillHints.email],
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    VTextField(
                      label: 'Password',
                      controller: _password,
                      hint: 'At least 8 characters',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.password],
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        _RememberToggle(
                          value: _remember,
                          onChanged: (value) =>
                              setState(() => _remember = value),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _requestPasswordReset,
                          style: TextButton.styleFrom(
                            foregroundColor: linkColor,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Forgot password?',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: linkColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                          ),
                        ),
                      ],
                    ),
                    VeloraAuthErrorBanner(message: state.error),
                    const SizedBox(height: 14),
                    VButton(
                      label: 'Sign in',
                      icon: Icons.arrow_forward_rounded,
                      loading: state.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'By continuing, you agree to VELORA’s Terms of Service and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontSize: 11.5, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    VeloraAuthAccountLink(
                      prompt: 'New to VELORA?',
                      action: 'Create an account',
                      onTap: () => context.go('/register'),
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: reduced ? Duration.zero : 300.ms)
              .slideY(
                begin: reduced ? 0 : 0.02,
                end: 0,
                duration: reduced ? Duration.zero : 300.ms,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF162128) : AppColors.lightBlue;
    final border = isDark
        ? AppColors.lightBlue.withValues(alpha: 0.18)
        : AppColors.black.withValues(alpha: 0.08);
    final ink = isDark ? AppColors.lightBlue : AppColors.black;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.bolt_rounded, size: 17, color: ink),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Try a demo account',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: ink, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: onRider,
            style: TextButton.styleFrom(
              foregroundColor: ink,
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text('Rider'),
          ),
          TextButton(
            onPressed: onAdmin,
            style: TextButton.styleFrom(
              foregroundColor: ink,
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text('Admin'),
          ),
        ],
      ),
    );
  }
}

class _RememberToggle extends StatelessWidget {
  const _RememberToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = isDark ? AppColors.lightBlue : AppColors.black;
    final velora = Theme.of(context).velora;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        unawaited(HapticFeedback.selectionClick());
        onChanged(!value);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 19,
            height: 19,
            decoration: BoxDecoration(
              color: value ? active : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: value ? active : velora.mutedColor,
                width: 1.5,
              ),
            ),
            child: value
                ? Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: isDark ? AppColors.black : AppColors.white,
                  )
                : null,
          ),
          const SizedBox(width: 9),
          Text(
            'Keep me signed in',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
