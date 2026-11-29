import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/validators.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final reduced = MotionUtils.reduced(context);
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Icon(
                          Icons.pedal_bike_rounded,
                          size: 64,
                          color: AppColors.lime,
                        )
                        .animate()
                        .fadeIn(duration: reduced ? Duration.zero : 400.ms)
                        .scale(delay: reduced ? Duration.zero : 120.ms),
                    const SizedBox(height: 16),
                    Text(
                      'Welcome back',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sign in to continue your ride.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 26),
                    GlassCard(
                      child: Column(
                        children: <Widget>[
                          VTextField(
                            label: 'Email',
                            controller: _email,
                            hint: 'rider@velora.com',
                            prefixIcon: Icons.email_outlined,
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
                            prefixIcon: Icons.lock_outline,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const <String>[
                              AutofillHints.password,
                            ],
                            validator: Validators.password,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Checkbox(
                                value: _remember,
                                onChanged: (value) =>
                                    setState(() => _remember = value ?? false),
                                side: const BorderSide(
                                  color: AppColors.textMuted,
                                ),
                                checkColor: AppColors.midnight,
                                fillColor: WidgetStateProperty.resolveWith(
                                  (states) =>
                                      states.contains(WidgetState.selected)
                                      ? AppColors.lime
                                      : Colors.transparent,
                                ),
                              ),
                              Text(
                                'Remember me',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (state.error != null) ...<Widget>[
                      const SizedBox(height: 14),
                      _ErrorBanner(message: state.error!),
                    ],
                    const SizedBox(height: 24),
                    VButton(
                      label: 'Sign in',
                      icon: Icons.arrow_forward_rounded,
                      loading: state.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'New to VELORA?',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        TextButton(
                          onPressed: () => context.go('/register'),
                          child: const Text('Create account'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
