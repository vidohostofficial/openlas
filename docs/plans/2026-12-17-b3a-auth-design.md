# B3a - Email/password, guest mode, session (design)

- supabase_flutter ^2.12 initialised in main() with AppConfig.supabaseUrl / supabasePublishableKey (public values, overridable with --dart-define).
- Clean Architecture: auth/domain (AuthUser, AuthRepository, validators), auth/data (SupabaseAuthRepository), auth/presentation (controller, screens, widgets). Tests use a FakeAuthRepository, no Supabase mocks.
- Router: redirect to /auth/login when signed out, to /home when signed in; refreshListenable follows the auth state stream.
- Guest mode: signInAnonymously; upgrade with updateUser(email, password) keeps the same user id (and so all data).
- Password reset: 6-digit emailed code (verifyOTP recovery) then updateUser(password). Needs the Supabase "Reset Password" email template to contain {{ .Token }}.
- Email confirmation is OFF in development (turn ON in B23).
- Known gaps (later): Google login (B3c), onboarding/profile (B3b), full localisation of server error messages, INTERNET permission in the main AndroidManifest before release builds (B26).
