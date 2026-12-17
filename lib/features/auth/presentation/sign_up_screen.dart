import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/domain/auth_repository.dart';
import 'package:openlas/features/auth/domain/auth_validators.dart';
import 'package:openlas/features/auth/presentation/auth_controller.dart';
import 'package:openlas/features/auth/presentation/auth_ui_helpers.dart';
import 'package:openlas/features/auth/presentation/widgets/auth_scaffold.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(authControllerProvider.notifier).clearError();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final outcome = await ref
        .read(authControllerProvider.notifier)
        .signUp(_emailController.text, _passwordController.text);
    if (!mounted) return;
    if (outcome == SignUpOutcome.confirmationRequired) {
      final message = AppLocalizations.of(context).checkEmailToConfirm;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);

    return AuthScaffold(
      key: const Key('sign_up_screen'),
      title: l10n.signUpTitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: l10n.email),
                validator: (value) =>
                    fieldErrorText(l10n, AuthValidators.email(value)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: l10n.password),
                validator: (value) =>
                    fieldErrorText(l10n, AuthValidators.newPassword(value)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                decoration: InputDecoration(labelText: l10n.confirmPassword),
                validator: (value) => fieldErrorText(
                  l10n,
                  AuthValidators.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AuthErrorText(failure: auth.failure),
        AuthSubmitButton(
          label: l10n.signUp,
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: Text(l10n.haveAccount),
        ),
      ],
    );
  }
}
