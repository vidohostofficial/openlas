import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/profile_validators.dart';

String goalLabel(AppLocalizations l10n, GoalType goal) {
  return switch (goal) {
    GoalType.loseWeight => l10n.goalLoseWeight,
    GoalType.buildMuscle => l10n.goalBuildMuscle,
    GoalType.stayFit => l10n.goalStayFit,
    GoalType.buildHabits => l10n.goalBuildHabits,
    GoalType.beProductive => l10n.goalBeProductive,
  };
}

IconData goalIcon(GoalType goal) {
  return switch (goal) {
    GoalType.loseWeight => Icons.monitor_weight_outlined,
    GoalType.buildMuscle => Icons.fitness_center,
    GoalType.stayFit => Icons.directions_run,
    GoalType.buildHabits => Icons.repeat,
    GoalType.beProductive => Icons.checklist,
  };
}

String? heightErrorText(AppLocalizations l10n, ProfileFieldError? error) {
  return switch (error) {
    null => null,
    ProfileFieldError.notANumber => l10n.errorNumber,
    ProfileFieldError.outOfRange => l10n.errorHeightRange,
  };
}

String? weightErrorText(AppLocalizations l10n, ProfileFieldError? error) {
  return switch (error) {
    null => null,
    ProfileFieldError.notANumber => l10n.errorNumber,
    ProfileFieldError.outOfRange => l10n.errorWeightRange,
  };
}

/// The language the app is showing right now (only languages we support).
String currentLanguageCode(BuildContext context) {
  final code = Localizations.localeOf(context).languageCode;
  final supported = AppLocalizations.supportedLocales.any(
    (locale) => locale.languageCode == code,
  );
  return supported ? code : 'en';
}

const List<String> commonTimezones = <String>[
  'UTC',
  'Asia/Kolkata',
  'Asia/Dubai',
  'Asia/Karachi',
  'Asia/Dhaka',
  'Asia/Kathmandu',
  'Asia/Colombo',
  'Asia/Singapore',
  'Asia/Shanghai',
  'Asia/Tokyo',
  'Australia/Sydney',
  'Pacific/Auckland',
  'Europe/London',
  'Europe/Paris',
  'Europe/Berlin',
  'Europe/Moscow',
  'Africa/Cairo',
  'Africa/Lagos',
  'Africa/Johannesburg',
  'America/New_York',
  'America/Chicago',
  'America/Denver',
  'America/Los_Angeles',
  'America/Sao_Paulo',
];

/// Current + detected zone first (always present), then the common ones.
List<String> buildTimezoneOptions({
  required String current,
  String? detected,
}) {
  final options = <String>[];
  for (final zone in <String?>[current, detected, ...commonTimezones]) {
    if (zone != null && zone.isNotEmpty && !options.contains(zone)) {
      options.add(zone);
    }
  }
  return options;
}

String formatNumber(double value) {
  final rounded = (value * 10).round() / 10;
  return rounded == rounded.roundToDouble()
      ? rounded.toStringAsFixed(0)
      : rounded.toStringAsFixed(1);
}
