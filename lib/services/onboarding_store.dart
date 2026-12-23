import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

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

  // Only the requested plan's identifier crosses the sign-in gate. Never
  // persist a trial request or reuse product details from before sign-in.
  String? _trialSelectionId;

  // Inline registration publishes signedIn before its Future returns. Keep
  // just the two choices in memory until that event, never the form values.
  ({bool notifications, String? trial})? _registration;

  void beginRegistration({
    required bool notificationsIntent,
    required String? trialSelectionId,
  }) {
    _registration = (notifications: notificationsIntent, trial: trialSelectionId);
  }

  void endRegistration() => _registration = null;

  String? takeTrialSelection() {
    final id = _trialSelectionId;
    _trialSelectionId = null;
    return id;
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
      _notificationsIntent =
          _completed && (prefs.getBool(_notificationsKey) ?? false);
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
  Future<void> markCompleted({
    bool notificationsIntent = false,
    String? trialSelectionId,
  }) async {
    if (_completed) return;
    final registration = _registration;
    endRegistration();
    _completed = true;
    _notificationsIntent = registration?.notifications ?? notificationsIntent;
    _trialSelectionId = registration?.trial ?? trialSelectionId;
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
