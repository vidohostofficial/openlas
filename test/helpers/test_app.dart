import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/app.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/profile/profile_providers.dart';

import 'fake_auth_repository.dart';
import 'fake_profile_repository.dart';

/// The whole app with every network-facing piece replaced by a fake.
/// By default the user already finished onboarding.
Widget buildTestApp({
  required FakeAuthRepository auth,
  FakeProfileRepository? profile,
  FakeTimezoneService? timezone,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      profileRepositoryProvider.overrideWithValue(
        profile ?? FakeProfileRepository(),
      ),
      timezoneServiceProvider.overrideWithValue(
        timezone ?? FakeTimezoneService(),
      ),
    ],
    child: const OpenlasApp(),
  );
}
