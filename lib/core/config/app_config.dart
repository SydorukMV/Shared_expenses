import 'package:flutter/services.dart';

enum AppEnvironment { dev, prod }

abstract final class AppConfig {
  static const _environmentName = String.fromEnvironment('APP_ENV');
  static const appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Shared Expenses',
  );
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const analyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED');
  static const crashlyticsEnabled = bool.fromEnvironment('CRASHLYTICS_ENABLED');
  static const firebaseEmulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
  );

  static AppEnvironment get environment {
    return AppEnvironment.values.byName(_environmentName);
  }

  static bool get isDev => environment == AppEnvironment.dev;

  static void validate() {
    final known = AppEnvironment.values.any((e) => e.name == _environmentName);
    if (!known || supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw StateError(
        'Не задано конфігурацію середовища. Запустіть застосунок з '
        'параметром --dart-define-from-file=config/dev.json або '
        'config/prod.json',
      );
    }
    if (appFlavor != null && appFlavor != _environmentName) {
      throw StateError(
        'Flavor "$appFlavor" не відповідає конфігурації "$_environmentName"',
      );
    }
  }
}
