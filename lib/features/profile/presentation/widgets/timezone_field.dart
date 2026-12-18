import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';

/// [options] must contain [value] (use buildTimezoneOptions).
class TimezoneField extends StatelessWidget {
  const TimezoneField({
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InputDecorator(
      decoration: InputDecoration(labelText: l10n.timezone),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: const Key('timezone_dropdown'),
          value: value,
          isExpanded: true,
          items: [
            for (final zone in options)
              DropdownMenuItem<String>(value: zone, child: Text(zone)),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}
