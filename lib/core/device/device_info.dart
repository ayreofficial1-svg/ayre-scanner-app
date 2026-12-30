import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Read the installed build, including overrides used for TestFlight and Play.
class DeviceInfo {
  const DeviceInfo._();

  static const channel = MethodChannel('investee/device_settings');
  static final _version = ValueNotifier<String?>(null);
  static ValueListenable<String?> get versionListenable => _version;
  static String? get version => _version.value;
  static String get versionLabel {
    final value = version;
    if (value == null) return 'Unavailable';
    final split = value.lastIndexOf('+');
    if (split < 0) return value;
    return '${value.substring(0, split)} (${value.substring(split + 1)})';
  }

  // The installed build is constant for this process. Registration can join
  // the startup lookup without holding up authentication or the first tab.
  static final _lookup = _readVersion();
  static Future<void> load() => _lookup;

  static Future<void> _readVersion() async {
    try {
      _version.value = await channel.invokeMethod<String>('getAppVersion')
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // Missing metadata must never prevent sign-in or registration.
    }
  }
}
