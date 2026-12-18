import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:openlas/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';
import 'package:openlas/features/profile/presentation/profile_controller.dart';
import 'package:openlas/features/profile/presentation/profile_ui_helpers.dart';
import 'package:openlas/features/profile/presentation/widgets/body_fields.dart';
import 'package:openlas/features/profile/presentation/widgets/language_tile.dart';
import 'package:openlas/features/profile/presentation/widgets/timezone_field.dart';
import 'package:openlas/features/profile/presentation/widgets/units_selector.dart';
import 'package:openlas/features/profile/profile_providers.dart';

/// One screen for goal, body data, units, language, time zone, delete
/// account and sign out. Opened from the account menu on Home.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      key: const Key('profile_screen'),
      appBar: AppBar(title: Text(l10n.profile)),
      body: SafeArea(
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _LoadError(
            onRetry: () => ref.invalidate(userProfileProvider),
          ),
          data: (result) => result.fold<Widget>(
            (failure) => _LoadError(
              onRetry: () => ref.invalidate(userProfileProvider),
            ),
            (loaded) => _ProfileForm(profile: loaded),
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.profileLoadFailed),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _body = BodyFormControllers();
  late GoalType? _goal = widget.profile.goal;
  late UnitSystem _units = widget.profile.units;
  late String _timezone = widget.profile.timezone;
  String? _detectedTimezone;

  @override
  void initState() {
    super.initState();
    _body.fillFrom(
      units: _units,
      heightCm: widget.profile.heightCm,
      weightKg: widget.profile.weightKg,
    );
    unawaited(_detectTimezone());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(profileControllerProvider.notifier).clearError();
    });
  }

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _detectTimezone() async {
    final detected = await ref.read(timezoneServiceProvider).detect();
    if (!mounted) return;
    setState(() => _detectedTimezone = detected);
  }

  void _changeUnits(UnitSystem next) {
    final height = _body.parseHeight(_units).value;
    final weight = _body.parseWeight(_units).value;
    setState(() {
      _units = next;
      _body.fillFrom(units: next, heightCm: height, weightKg: weight);
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final profile = UserProfile(
      goal: _goal,
      heightCm: _body.parseHeight(_units).value,
      weightKg: _body.parseWeight(_units).value,
      units: _units,
      languageCode: currentLanguageCode(context),
      timezone: _timezone,
    );
    final ok = await ref.read(profileControllerProvider.notifier).save(profile);
    if (!mounted || !ok) return;
    final message = AppLocalizations.of(context).profileSaved;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _showDeleteSoon() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.deleteAccountSoonTitle),
          content: Text(l10n.deleteAccountSoonBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(profileControllerProvider);
    final isGuest = ref.watch(currentUserProvider).value?.isGuest ?? false;
    final errorColor = Theme.of(context).colorScheme.error;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InputDecorator(
                decoration: InputDecoration(labelText: l10n.goalLabel),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<GoalType>(
                    key: const Key('goal_dropdown'),
                    value: _goal,
                    isExpanded: true,
                    items: [
                      for (final goal in GoalType.values)
                        DropdownMenuItem<GoalType>(
                          value: goal,
                          child: Text(goalLabel(l10n, goal)),
                        ),
                    ],
                    onChanged: (goal) => setState(() => _goal = goal),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              UnitsSelector(units: _units, onChanged: _changeUnits),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: BodyFields(units: _units, controllers: _body),
              ),
              const SizedBox(height: 8),
              const LanguageTile(),
              TimezoneField(
                value: _timezone,
                options: buildTimezoneOptions(
                  current: _timezone,
                  detected: _detectedTimezone,
                ),
                onChanged: (zone) => setState(() => _timezone = zone),
              ),
              const SizedBox(height: 16),
              AuthErrorText(failure: action.failure),
              FilledButton(
                key: const Key('profile_save'),
                onPressed: action.isLoading ? null : () => unawaited(_save()),
                child: action.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
              const SizedBox(height: 24),
              const Divider(),
              ListTile(
                key: const Key('sign_out_tile'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout),
                title: Text(l10n.signOut),
                onTap: () => unawaited(
                  signOutWithGuestWarning(context, ref, isGuest: isGuest),
                ),
              ),
              ListTile(
                key: const Key('delete_account_tile'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline, color: errorColor),
                title: Text(
                  l10n.deleteAccount,
                  style: TextStyle(color: errorColor),
                ),
                onTap: () => unawaited(_showDeleteSoon()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
