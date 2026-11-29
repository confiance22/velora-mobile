import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/validators.dart';
import 'package:velora_app/core/widgets/auth_layout.dart';
import 'package:velora_app/core/widgets/toast.dart';
import 'package:velora_app/core/widgets/v_button.dart';
import 'package:velora_app/core/widgets/v_text_field.dart';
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

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    if (user != null) {
      showVeloraToast(context, 'Account created. Welcome to VELORA!');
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

    return VeloraAuthLayout(
      header: VeloraAuthHeader(
        eyebrow: 'New rider',
        title: 'Make it\nofficial.',
        subtitle: 'Create your account and unlock the whole fleet.',
        step: '02 / 02',
        onBack: () => context.go('/login'),
      ),
      sheet:
          Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const VeloraAuthSectionLabel(
                      label: 'Rider details',
                      trailing: 'ALL FIELDS REQUIRED',
                    ),
                    const SizedBox(height: 20),
                    VTextField(
                      label: 'Full name',
                      controller: _name,
                      hint: 'Ada Rider',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      autofillHints: const <String>[AutofillHints.name],
                      validator: Validators.name,
                    ),
                    const SizedBox(height: 14),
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
                    const SizedBox(height: 14),
                    VTextField(
                      label: 'Phone number',
                      controller: _phone,
                      hint: '+1 555 010 2030',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const <String>[
                        AutofillHints.telephoneNumber,
                      ],
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: 14),
                    VTextField(
                      label: 'Password',
                      controller: _password,
                      hint: 'At least 8 characters',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.newPassword],
                      validator: Validators.password,
                    ),
                    VeloraAuthErrorBanner(message: state.error),
                    const SizedBox(height: 16),
                    VButton(
                      label: 'Create account',
                      icon: Icons.arrow_forward_rounded,
                      loading: state.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'By creating an account, you agree to VELORA’s Terms of Service and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontSize: 11.5, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    VeloraAuthAccountLink(
                      prompt: 'Already a rider?',
                      action: 'Sign in',
                      onTap: () => context.go('/login'),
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
