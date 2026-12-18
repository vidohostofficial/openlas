import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';
import 'package:openlas/features/profile/presentation/profile_controller.dart';
import 'package:openlas/features/profile/presentation/profile_ui_helpers.dart';
import 'package:openlas/features/profile/presentation/widgets/body_fields.dart';
import 'package:openlas/features/profile/presentation/widgets/goal_picker.dart';
import 'package:openlas/features/profile/presentation/widgets/language_tile.dart';
import 'package:openlas/features/profile/presentation/widgets/timezone_field.dart';
import 'package:openlas/features/profile/presentation/widgets/units_selector.dart';
import 'package:openlas/features/profile/profile_providers.dart';
import 'package:openlas/shared/widgets/language_menu_button.dart';

/// Short onboarding: 1) goal (required) 2) body + units (skippable)
/// 3) language + time zone (prefilled, skippable).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _stepCount = 3;

  final _bodyFormKey = GlobalKey<FormState>();
  final _body = BodyFormControllers();
  int _step = 0;
  GoalType? _goal;
  UnitSystem _units = UnitSystem.metric;
  String? _detectedTimezone;
  String? _timezone;

  String get _effectiveTimezone => _timezone ?? _detectedTimezone ?? 'UTC';

  @override
  void initState() {
    super.initState();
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
    setState(() {
      _detectedTimezone = detected;
      _timezone ??= detected ?? 'UTC';
    });
  }

  void _changeUnits(UnitSystem next) {
    final height = _body.parseHeight(_units).value;
    final weight = _body.parseWeight(_units).value;
    setState(() {
      _units = next;
      _body.fillFrom(units: next, heightCm: height, weightKg: weight);
    });
  }

  void _next() {
    if (_step == 1 && !(_bodyFormKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _step += 1);
  }

  void _back() => setState(() => _step -= 1);

  Future<void> _skip() async {
    if (_step == 1) {
      setState(() {
        _units = UnitSystem.metric;
        _body.clear();
        _step = 2;
      });
      return;
    }
    setState(() => _timezone = _detectedTimezone ?? 'UTC');
    await _finish();
  }

  Future<void> _finish() async {
    final goal = _goal;
    if (goal == null) return;
    final profile = UserProfile(
      goal: goal,
      heightCm: _body.parseHeight(_units).value,
      weightKg: _body.parseWeight(_units).value,
      units: _units,
      languageCode: currentLanguageCode(context),
      timezone: _effectiveTimezone,
    );
    final ok = await ref
        .read(profileControllerProvider.notifier)
        .completeOnboarding(profile);
    if (!mounted) return;
    if (ok) context.go(AppRoutes.home);
  }

  Widget _stepContent(AppLocalizations l10n, TextTheme text) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.onboardingGoalTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.onboardingGoalSubtitle),
            const SizedBox(height: 16),
            GoalPicker(
              selected: _goal,
              onChanged: (goal) => setState(() => _goal = goal),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.onboardingBodyTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.onboardingBodySubtitle),
            const SizedBox(height: 16),
            UnitsSelector(units: _units, onChanged: _changeUnits),
            const SizedBox(height: 16),
            Form(
              key: _bodyFormKey,
              child: BodyFields(units: _units, controllers: _body),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.onboardingPrefsTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.onboardingPrefsSubtitle),
            const SizedBox(height: 16),
            const LanguageTile(),
            const SizedBox(height: 8),
            TimezoneField(
              value: _effectiveTimezone,
              options: buildTimezoneOptions(
                current: _effectiveTimezone,
                detected: _detectedTimezone,
              ),
              onChanged: (zone) => setState(() => _timezone = zone),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(profileControllerProvider);
    final isLast = _step == _stepCount - 1;
    final canProceed = !action.isLoading && (_step != 0 || _goal != null);

    return Scaffold(
      key: const Key('onboarding_screen'),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.stepOf(_step + 1, _stepCount)),
        actions: const [LanguageMenuButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _stepContent(l10n, Theme.of(context).textTheme),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthErrorText(failure: action.failure),
                      Row(
                        children: [
                          if (_step > 0)
                            TextButton(
                              key: const Key('onboarding_back'),
                              onPressed: action.isLoading ? null : _back,
                              child: Text(l10n.back),
                            ),
                          const Spacer(),
                          if (_step > 0)
                            TextButton(
                              key: const Key('onboarding_skip'),
                              onPressed: action.isLoading
                                  ? null
                                  : () => unawaited(_skip()),
                              child: Text(l10n.skip),
                            ),
                          const SizedBox(width: 8),
                          FilledButton(
                            key: const Key('onboarding_next'),
                            onPressed: canProceed
                                ? (isLast ? () => unawaited(_finish()) : _next)
                                : null,
                            child: action.isLoading && isLast
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(isLast ? l10n.finish : l10n.next),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
