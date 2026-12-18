import 'package:flutter/material.dart';

/// Shown for a moment after sign-in while we check whether onboarding is
/// needed, so the Home screen never flashes first.
class StartupLoadingScreen extends StatelessWidget {
  const StartupLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: Key('startup_loading_screen'),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
