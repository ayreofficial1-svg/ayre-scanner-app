import 'package:flutter/foundation.dart';

/// Tracks failed connections and dismissal of the offline banner.
/// The root listens for changes without rebuilding on every API response.
class ReachabilityStore extends ChangeNotifier {
  ReachabilityStore._();

  static final ReachabilityStore instance = ReachabilityStore._();

  bool _offline = false;
  bool _dismissed = false;

  bool get offline => _offline;
  bool get dismissed => _dismissed;

  /// Mirrors the old `ApiService.onReachabilityChanged` callback signature,
  /// so it can be assigned directly: `ApiService.onReachabilityChanged =
  /// ReachabilityStore.instance.setReachable;`
  void setReachable(bool reachable) {
    final nowOffline = !reachable;
    if (nowOffline == _offline) return;
    _offline = nowOffline;
    // A fresh disconnection earns a fresh banner.
    if (nowOffline) _dismissed = false;
    notifyListeners();
  }

  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    notifyListeners();
  }
}
