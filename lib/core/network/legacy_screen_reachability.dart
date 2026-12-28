// Retained from the old screens directory. The app uses reachability.dart.
import 'package:flutter/foundation.dart';

/// Tracks whether the last API call reached the backend, for the app-wide
/// offline banner.
///
/// This used to be plain state on `_AyreScannerAppState` (the app's root
/// widget), updated via `ApiService.onReachabilityChanged` from `app/app.dart`.
/// Every successful API response calls `ApiService.notifyReachable(true)`
/// (see `market_data_service.dart`'s `_get()`), and with several tabs each
/// independently fetching (`HomeTab`, `SignalsSection`, `LearnTab` — all kept
/// mounted forever by `HomeShell`'s `IndexedStack`), that meant a `setState`
/// on the root widget on every response for the entire session, cascading a
/// rebuild through the whole tree (`MaterialApp` → the text-scale `MediaQuery`
/// wrap → `IndexedStack` → all four tabs) every time — compounding the longer
/// the app stayed open.
///
/// Moving this into its own `ChangeNotifier` means only the offline banner
/// (via a `ListenableBuilder` scoped to just that widget) rebuilds when
/// reachability changes; nothing above it does.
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
