import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/app.dart';
import 'package:openlas/core/config/app_config.dart';
import 'package:openlas/core/utils/app_logger.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  appLogger.i('${AppConfig.appName} starting (${AppConfig.environment})');
  runApp(const ProviderScope(child: OpenlasApp()));
}
