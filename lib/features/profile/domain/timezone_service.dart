abstract interface class TimezoneService {
  /// IANA name such as Asia/Kolkata, or null when it cannot be detected.
  Future<String?> detect();
}
