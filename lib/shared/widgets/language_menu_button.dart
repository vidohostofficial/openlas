import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/l10n/locale_controller.dart';

class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(localeControllerProvider.notifier);

    return PopupMenuButton<String>(
      tooltip: l10n.language,
      icon: const Icon(Icons.language),
      onSelected: (value) =>
          controller.setLocale(value == 'system' ? null : Locale(value)),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'system',
          child: Text(l10n.languageSystem),
        ),
        PopupMenuItem<String>(value: 'en', child: Text(l10n.languageEnglish)),
        PopupMenuItem<String>(value: 'hi', child: Text(l10n.languageHindi)),
      ],
    );
  }
}
