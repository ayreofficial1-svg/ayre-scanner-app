import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/shared/theme/app_text.dart' show AppTextSize;

export 'package:ayre_scanner/shared/theme/app_text.dart' show AppTextSize;

/// Persisted user preferences.
///
/// Every value here changes something the app actually does, and every Settings
/// row is backed by one of them. Toggles for capability the app doesn't have
/// yet (price alerts on a watchlist, a weekly digest) are deliberately absent
/// rather than shipped inert — a switch that flips and changes nothing is worse
/// than a shorter Settings screen.
class SettingsStore extends ChangeNotifier {
  SettingsStore._();

  static final SettingsStore instance = SettingsStore._();

  static const _kInAppAlerts = 'alerts_in_app';
  static const _kNewSignals = 'alerts_new_signals';
  static const _kPush = 'alerts_push';
  static const _kDisplayName = 'profile_display_name';
  static const _kTextSize = 'appearance_text_size';
  static const _kHaptics = 'interaction_haptics';

  bool _inAppAlerts = true;
  bool _newSignalAlerts = true;
  bool _pushEnabled = true;
  AppTextSize _textSize = AppTextSize.standard;
  bool _haptics = true;

  /// A device preference, independent of the visual motion setting.
  bool get haptics => _haptics;

  /// The user's chosen text size. Applied as a text scale over the whole app, so
  /// it affects Material's own widgets too, not just our typography tokens.
  AppTextSize get textSize => _textSize;

  /// The master gate on the in-app alerts list.
  bool get inAppAlerts => _inAppAlerts;

  /// Records an entry when the scanner returns a pick you haven't seen. Also
  /// decides whether new-pick and updated-pick push notifications are sent to
  /// this device.
  bool get newSignalAlerts => _newSignalAlerts;

  /// Whether this device is registered for push notifications at all. Turning
  /// it off unregisters the device with the backend (see `PushService`).
  bool get pushEnabled => _pushEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _inAppAlerts = prefs.getBool(_kInAppAlerts) ?? true;
    _newSignalAlerts = prefs.getBool(_kNewSignals) ?? true;
    _pushEnabled = prefs.getBool(_kPush) ?? true;
    _haptics = prefs.getBool(_kHaptics) ?? true;
    // Retired in Phase 3: the name now lives on the account, not the device.
    // Dropped rather than migrated, because it may belong to a previous
    // account that used this phone.
    if (prefs.containsKey(_kDisplayName)) await prefs.remove(_kDisplayName);
    if (prefs.containsKey('seen_signal_symbols')) {
      await prefs.remove('seen_signal_symbols');
    }
    final storedSize = prefs.getString(_kTextSize);
    _textSize = AppTextSize.values.firstWhere(
      (size) => size.name == storedSize,
      orElse: () => AppTextSize.standard,
    );
    notifyListeners();
  }

  Future<void> setTextSize(AppTextSize value) async {
    if (_textSize == value) return;
    _textSize = value;
    // Applied immediately — no restart, because the scale is read from this
    // notifier at the top of the widget tree.
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTextSize, value.name);
  }

  Future<void> setInAppAlerts(bool value) =>
      _set(_kInAppAlerts, value, () => _inAppAlerts = value);

  Future<void> setNewSignalAlerts(bool value) =>
      _set(_kNewSignals, value, () => _newSignalAlerts = value);

  Future<void> setPushEnabled(bool value) =>
      _set(_kPush, value, () => _pushEnabled = value);

  Future<void> setHaptics(bool value) =>
      _set(_kHaptics, value, () => _haptics = value);

  Future<void> _set(String key, bool value, VoidCallback apply) async {
    apply();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }
}
