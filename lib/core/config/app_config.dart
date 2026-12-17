/// Build-time configuration. Values come from `--dart-define`, never from
/// source code. Never put secret keys here.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Openlas';

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static bool get isProd => environment == 'prod';
}
