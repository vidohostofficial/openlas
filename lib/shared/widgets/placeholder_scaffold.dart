import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';

/// Temporary screen used by tabs that are built in later batches.
class PlaceholderScaffold extends StatelessWidget {
  const PlaceholderScaffold({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.actions = const <Widget>[],
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                subtitle,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(l10n.comingSoon, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
