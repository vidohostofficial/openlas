import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:openlas/core/utils/app_logger.dart';
import 'package:openlas/features/profile/domain/timezone_service.dart';

class DeviceTimezoneService implements TimezoneService {
  const DeviceTimezoneService();

  @override
  Future<String?> detect() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final identifier = info.identifier;
      return identifier.isEmpty ? null : identifier;
    } catch (error) {
      appLogger.w('Could not detect the time zone: $error');
      return null;
    }
  }
}
