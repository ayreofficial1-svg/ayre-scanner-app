import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';

/// Device preferences. Signing out or deleting an account doesn't bring back
/// the introduction or dismissed tips. Replay never changes these values.
class OnboardingStore extends ChangeNotifier {
  OnboardingStore._();

  static final OnboardingStore instance = OnboardingStore._();

  /// A fresh, unloaded store so tests do not share the singleton's state.
  @visibleForTesting
  factory OnboardingStore.forTest() = OnboardingStore._;

  static const _key = 'onboarding_completed';
  static const _notificationsKey = 'onboarding_notifications_intent';
  static const _tipsKey = 'onboarding_tips_seen';

  bool _loaded = false;
  bool _completed = false;
  bool _notificationsIntent = false;
  final _tips = <String>{};

  // One-shot, never written to preferences.
  PlanChoice? _plan;
  bool _restoreRequested = false;

  // Only route to the signed-in controls. The store operation still requires
  // an explicit tap on Restore purchases for that account.
  void requestRestore() => _restoreRequested = true;

  bool takeRestoreRequest() {
    final requested = _restoreRequested;
    _restoreRequested = false;
    return requested;
  }

  // Inline registration publishes signedIn before its Future returns. Keep
  // just the two choices in memory until that event, never the form values.
  ({bool notifications, PlanChoice? plan})? _registration;

  void beginRegistration({required bool notificationsIntent, required PlanChoice? plan}) {
    _registration = (notifications: notificationsIntent, plan: plan);
  }

  void endRegistration() => _registration = null;

  PlanChoice? takePlanChoice() {
    final plan = _plan;
    _plan = null;
    return plan;
  }

  /// False until [load] has finished. The gate waits on this so a slow read
  /// can never flash the introduction at someone who has already seen it.
  bool get loaded => _loaded;
  bool get completed => _completed;
  bool get notificationsIntent => _notificationsIntent;
  Set<String> get firstUseTipsSeen => Set.unmodifiable(_tips);

  /// Reads the stored flag. Merges rather than overwrites, so a
  /// [markCompleted] that raced ahead of this read is not lost.
  ///
  /// On storage failure keep sign-in available and never assume consent.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _completed = _completed || (prefs.getBool(_key) ?? false);
      _tips.addAll(prefs.getStringList(_tipsKey) ?? const []);
      _notificationsIntent = _completed && (prefs.getBool(_notificationsKey) ?? false);
    } catch (e) {
      debugPrint('OnboardingStore.load failed: $e');
      _completed = true;
      _notificationsIntent = false;
    }
    _loaded = true;
    notifyListeners();
  }

  /// The gate advances synchronously. The existing completion key also covers
  /// devices that finished the previous two-page introduction.
  Future<void> markCompleted({bool notificationsIntent = false}) async {
    if (_completed) return;
    final registration = _registration;
    endRegistration();
    _completed = true;
    _notificationsIntent = registration?.notifications ?? notificationsIntent;
    _plan = registration?.plan;
    notifyListeners();
    await _persist((prefs) async {
      if (!await prefs.setBool(_notificationsKey, _notificationsIntent)) {
        return false;
      }
      return prefs.setBool(_key, true);
    });
  }

  /// The OS prompt follows an explicit Continue on Home. Consume the request
  /// when showing the explanation so dismissing it is also a lasting choice.
  Future<void> clearNotificationsIntent() async {
    if (!_notificationsIntent) return;
    _notificationsIntent = false;
    await _persist((prefs) => prefs.setBool(_notificationsKey, false));
  }

  Future<void> dismissTip(String id) async {
    if (!_tips.add(id)) return;
    notifyListeners();
    await _persist((prefs) => prefs.setStringList(_tipsKey, _tips.toList()));
  }

  Future<void> _persist(Future<bool> Function(SharedPreferences) write) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final prefs = await SharedPreferences.getInstance();
        if (await write(prefs)) return;
      } catch (e) {
        debugPrint('OnboardingStore write failed: $e');
      }
    }
  }
}

/// The introduction is shown once on a signed-out device after preferences
/// have loaded.
bool shouldShowOnboarding({
  required AuthPhase phase,
  required bool loaded,
  required bool completed,
}) => phase == AuthPhase.signedOut && loaded && !completed;
