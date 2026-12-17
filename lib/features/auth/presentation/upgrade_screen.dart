import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/domain/auth_validators.dart';
import 'package:openlas/features/auth/presentation/auth_controller.dart';
import 'package:openlas/features/auth/presentation/auth_ui_helpers.dart';
import 'package:openlas/features/auth/presentation/widgets/auth_scaffold.dart';

/// Lets a guest create a real account and keep all their data.
class UpgradeScreen extends ConsumerStatefulWidget {
  const UpgradeScreen({super.key});

  @override
  ConsumerState<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends ConsumerState<UpgradeScreen> {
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
    final ok = await ref
        .read(authControllerProvider.notifier)
        .upgradeGuest(_emailController.text, _passwordController.text);
    if (!mounted) return;
    if (ok) {
      final message = AppLocalizations.of(context).accountCreated;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);

    return AuthScaffold(
      key: const Key('upgrade_screen'),
      title: l10n.upgradeTitle,
      children: [
        Text(l10n.upgradeBody),
        const SizedBox(height: 16),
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        AuthErrorText(failure: auth.failure),
        AuthSubmitButton(
          label: l10n.upgradeAccount,
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.home),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
