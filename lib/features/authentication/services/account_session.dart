import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/data/market/market_data_cache.dart';
import 'package:ayre_scanner/features/learning/journal/learning_journal.dart'
    show clearTradeJournalForAccount;
import 'package:ayre_scanner/features/learning/repositories/lesson_progress.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/recommendations/data/seen_signals_store.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';

import 'auth_service.dart';
import 'email_verification.dart';

/// Ties sign-in and sign-out to the things that must happen around them, so one
/// account's data never shows up under another.
class AccountSession {
  const AccountSession._();

  static const _ownerKey = 'data_owner_uid';

  /// User-initiated sign out. Order matters: the device's push token is removed
  /// from the backend first (it needs a still-valid sign-in), then the account
  /// is signed out. Local clean-up runs when the signed-out state arrives
  /// (see [clearLocalData]), so it also covers sessions ended elsewhere.
  /// Returns false if the same account is still signed in after the attempt.
  static Future<bool> signOut() async {
    final auth = AuthService.instance;
    final uid = auth.currentUser?.uid;
    try {
      await PushService.instance.unregisterForSignOut().timeout(
        const Duration(seconds: 6),
      );
    } catch (_) {
      // Best-effort: a failure here must never keep the user signed in.
    }
    if (uid == null || auth.currentUser?.uid != uid) return true;
    try {
      await auth.signOut();
    } catch (_) {
      // Some providers report failure by leaving the session unchanged.
    }
    if (auth.currentUser?.uid != uid) return true;
    PushService.instance.startSession(uid);
    return false;
  }

  /// Permanently deletes the signed-in account.
  ///
  /// The password is checked first, so a wrong one changes nothing. The
  /// backend then deletes the login and every push device registered to the
  /// account (all of its phones), and only after that is the local session
  /// ended. Local clean-up runs when the signed-out state arrives, as for sign
  /// out.
  ///
  /// Throws [AuthFailure] with a reader-ready message.
  static Future<void> deleteAccount({required String password}) async {
    final auth = AuthService.instance;
    final uid = auth.currentUser?.uid;
    await auth.reauthenticate(password: password);
    if (uid == null || auth.currentUser?.uid != uid) {
      throw const AuthFailure(AuthFailureKind.unknown, 'Your sign-in changed. Try again.');
    }
    await PushService.instance.prepareForDeletion();
    final problem = await ApiService.deleteAccount(uid: uid);
    if (problem != null) {
      if (auth.currentUser?.uid == uid) PushService.instance.startSession(uid);
      throw AuthFailure(AuthFailureKind.unknown, problem);
    }
    final currentUid = auth.currentUser?.uid;
    if (currentUid == null || currentUid == uid) {
      await auth.endSessionAfterDeletion();
      if (auth.currentUser == null || auth.currentUser?.uid == uid) {
        await PushService.instance.cancelDailyReminder();
      }
    }
    try {
      await Future.wait([
        LessonProgress.clearForAccount(uid),
        clearTradeJournalForAccount(uid),
      ]);
    } catch (_) {
      // Account deletion has already succeeded. Local storage may be unavailable.
    }
  }

  /// Called whenever someone is signed in. If the data on this device was left
  /// by a different account — or by no known account, such as an older build,
  /// or a sign-out that was cut short — it is cleared before use.
  static Future<void> onSignedIn(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_ownerKey) != uid) {
      await clearLocalData();
    }
    await prefs.setString(_ownerKey, uid);
    // After the owner key is set, so a different account's cached entitlement
    // is never read.
    if (AuthService.instance.currentUser?.uid == uid) {
      // Store refresh can require a network round trip. Local ownership is
      // established and the app can show its usual resolving state now.
      unawaited(SubscriptionService.instance.attachUser(uid));
    }
  }

  /// Removes data that belongs to the previous account: cached content, the
  /// alert log, the seen-signals list and verification state. Device
  /// preferences (theme, text size, alert switches) are kept.
  static Future<void> clearLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ownerKey);
    await ApiService.clearContentCaches();
    await MarketDataCache.clearPrefix('');
    await NotificationLog.instance.clear();
    await SeenSignalsStore.clear();
    EmailVerificationService.instance.reset();
    SubscriptionService.instance.detachUser();
  }
}
