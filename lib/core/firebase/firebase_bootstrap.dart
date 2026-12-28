import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, debugPrint, kIsWeb, kReleaseMode;

/// One idempotent place that initialises Firebase, shared by authentication and
/// push so neither depends on the other having run first.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<bool>? _pending;
  static Future<void>? _activation;
  static Future<String?>? _attestation;

  // Release builds ask for real Play Integrity / DeviceCheck credentials.
  // Server enforcement is rolled out separately after app registration.
  static const _enabled = bool.fromEnvironment(
    'INVESTEE_APP_CHECK', defaultValue: kReleaseMode,
  );

  static Future<String?> appCheckToken() {
    if (!_enabled || !platformSupported) {
      return Future.value(null);
    }
    return _attestation ??= _token().whenComplete(() => _attestation = null);
  }

  static Future<String?> _token() async {
    try {
      if (!isInitialised) return null;
      final check = FirebaseAppCheck.instance;
      await (_activation ??= check.activate().catchError((Object error) {
        _activation = null;
        throw error;
      }));
      return await check.getToken();
    } catch (_) {
      // A local provider failure must never sign the account out. The server
      // decides whether missing attestation is acceptable for this request.
      return null;
    }
  }

  /// True on the two mobile platforms with native Firebase configuration.
  static bool get platformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// True once the default Firebase app exists.
  static bool get isInitialised => Firebase.apps.isNotEmpty;

  /// Initialises the default Firebase app if needed. Returns false when Firebase
  /// is not configured for this build (for example `google-services.json` is
  /// missing). A failed attempt is not cached, so Retry can try again.
  static Future<bool> ensureInitialised() {
    if (isInitialised) return Future.value(true);
    if (!platformSupported) return Future.value(false);
    return _pending ??= _initialise().whenComplete(() => _pending = null);
  }

  static Future<bool> _initialise() async {
    try {
      await Firebase.initializeApp();
      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'duplicate-app') return true;
      debugPrint('Firebase unavailable: ${e.code}');
      return false;
    } catch (e) {
      debugPrint('Firebase unavailable: $e');
      return false;
    }
  }
}
