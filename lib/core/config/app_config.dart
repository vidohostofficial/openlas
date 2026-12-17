/// Build-time configuration. Values can be overridden with `--dart-define`.
///
/// The Supabase URL and the PUBLISHABLE key are public by design (they ship in
/// every app and are protected by Row Level Security). NEVER put a secret /
/// service-role key here.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Openlas';

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://btjkbcfhvwglxnzkimih.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_uGFtiXHfMqHooH7ZIw-inA_Xu-t87z2',
  );

  static bool get isProd => environment == 'prod';
}
