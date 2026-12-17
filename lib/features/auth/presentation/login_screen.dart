import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/domain/auth_validators.dart';
import 'package:openlas/features/auth/presentation/auth_controller.dart';
import 'package:openlas/features/auth/presentation/auth_ui_helpers.dart';
import 'package:openlas/features/auth/presentation/widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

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
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(authControllerProvider.notifier)
        .signIn(_emailController.text, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);

    return AuthScaffold(
      key: const Key('login_screen'),
      title: l10n.loginTitle,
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
                    fieldErrorText(l10n, AuthValidators.notEmpty(value)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AuthErrorText(failure: auth.failure),
        AuthSubmitButton(
          label: l10n.logIn,
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.forgotPassword),
          child: Text(l10n.forgotPassword),
        ),
        TextButton(
          onPressed: () => context.go(AppRoutes.signUp),
          child: Text(l10n.noAccount),
        ),
        const Divider(height: 32),
        OutlinedButton(
          onPressed: auth.isLoading
              ? null
              : () => ref.read(authControllerProvider.notifier).signInAsGuest(),
          child: Text(l10n.continueAsGuest),
        ),
      ],
    );
  }
}
