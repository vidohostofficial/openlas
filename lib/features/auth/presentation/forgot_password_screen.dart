import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/domain/auth_validators.dart';
import 'package:openlas/features/auth/presentation/auth_controller.dart';
import 'package:openlas/features/auth/presentation/auth_ui_helpers.dart';
import 'package:openlas/features/auth/presentation/widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _codeSent = false;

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
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = ref.read(authControllerProvider.notifier);
    if (!_codeSent) {
      final ok = await controller.requestPasswordReset(_emailController.text);
      if (!mounted) return;
      if (ok) setState(() => _codeSent = true);
    } else {
      await controller.resetPasswordWithCode(
        email: _emailController.text,
        code: _codeController.text,
        newPassword: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);

    return AuthScaffold(
      key: const Key('forgot_password_screen'),
      title: l10n.resetPasswordTitle,
      children: [
        if (_codeSent) ...[
          Text(l10n.codeSentInfo),
          const SizedBox(height: 16),
        ],
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                enabled: !_codeSent,
                decoration: InputDecoration(labelText: l10n.email),
                validator: (value) =>
                    fieldErrorText(l10n, AuthValidators.email(value)),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.code),
                  validator: (value) =>
                      fieldErrorText(l10n, AuthValidators.code(value)),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.newPassword),
                  validator: (value) =>
                      fieldErrorText(l10n, AuthValidators.newPassword(value)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        AuthErrorText(failure: auth.failure),
        AuthSubmitButton(
          label: _codeSent ? l10n.setNewPassword : l10n.sendCode,
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: Text(l10n.backToLogin),
        ),
      ],
    );
  }
}
