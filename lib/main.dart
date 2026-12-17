import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/app.dart';
import 'package:openlas/core/config/app_config.dart';
import 'package:openlas/core/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabasePublishableKey,
  );

  appLogger.i('${AppConfig.appName} starting (${AppConfig.environment})');
  runApp(const ProviderScope(child: OpenlasApp()));
}
