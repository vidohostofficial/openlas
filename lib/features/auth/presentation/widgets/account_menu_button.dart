import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/core/router/app_router.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/auth/presentation/auth_controller.dart';

class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;
    final isGuest = user?.isGuest ?? false;
    final label = isGuest ? l10n.guestLabel : (user?.email ?? '');

    return PopupMenuButton<String>(
      tooltip: l10n.account,
      icon: const Icon(Icons.account_circle_outlined),
      onSelected: (value) {
        if (value == 'upgrade') {
          unawaited(context.push<void>(AppRoutes.upgrade));
        } else if (value == 'signout') {
          unawaited(_signOut(context, ref, isGuest));
        }
      },
      itemBuilder: (context) => [
        if (label.isNotEmpty)
          PopupMenuItem<String>(enabled: false, child: Text(label)),
        if (isGuest)
          PopupMenuItem<String>(
            value: 'upgrade',
            child: Text(l10n.upgradeAccount),
          ),
        PopupMenuItem<String>(value: 'signout', child: Text(l10n.signOut)),
      ],
    );
  }

  Future<void> _signOut(
    BuildContext context,
    WidgetRef ref,
    bool isGuest,
  ) async {
    if (isGuest) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext);
          return AlertDialog(
            title: Text(l10n.leaveGuestTitle),
            content: Text(l10n.leaveGuestBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.signOutAnyway),
              ),
            ],
          );
        },
      );
      if (confirmed != true) return;
    }
    await ref.read(authControllerProvider.notifier).signOut();
  }
}
