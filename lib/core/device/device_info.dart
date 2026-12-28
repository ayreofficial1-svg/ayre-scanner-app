import 'package:flutter/services.dart';

/// Read the installed build, including overrides used for TestFlight and Play.
class DeviceInfo {
  const DeviceInfo._();

  static const channel = MethodChannel('investee/device_settings');
  static String? _version;
  static String? get version => _version;
  static String get versionLabel {
    final value = _version;
    if (value == null) return 'Unavailable';
    final split = value.lastIndexOf('+');
    if (split < 0) return value;
    return '${value.substring(0, split)} (${value.substring(split + 1)})';
  }

  static Future<void> load() async {
    try {
      _version = await channel.invokeMethod<String>('getAppVersion')
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // Missing metadata must never prevent sign-in or registration.
    }
  }
}
