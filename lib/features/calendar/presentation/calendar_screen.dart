import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/shared/widgets/placeholder_scaffold.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      key: const Key('calendar_screen'),
      title: l10n.navCalendar,
      subtitle: l10n.calendarSubtitle,
      icon: Icons.calendar_month_outlined,
    );
  }
}
