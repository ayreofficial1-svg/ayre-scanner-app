import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/core/firebase/firebase_bootstrap.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';

/// A missing credential or a different account must invalidate private data.
class ApiSessionChanged implements Exception {
  const ApiSessionChanged();
}

/// The server's view of the signed-in account (`GET /api/app/me`).
class AppMe {
  const AppMe({
    required this.uid,
    required this.email,
    required this.emailVerified,
    required this.name,
  });

  final String uid;
  final String email;
  final bool emailVerified;
  final String name;
}

/// Handles all calls to the Ayre Scanner backend.
///
/// Authentication is a Firebase ID token sent as `Authorization: Bearer ...`.
/// The app never calls the website's `/api/auth/*` endpoints and never stores a
/// cookie, a password or a token itself — the Firebase SDK holds the session.
class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'INVESTEE_API_BASE_URL',
    defaultValue: 'https://ayre-scanner-production.up.railway.app',
  );

  static bool get configured {
    final uri = Uri.tryParse(baseUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        uri.path.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment;
  }

  static http.Client? _client;
  static final _validated = <Uri, ({String uid, String etag, http.Response body})>{};
  static int _generation = 0;

  static void close() {
    _client?.close();
    _client = null;
    _validated.clear();
    _generation++;
  }

  static const List<String> _contentCacheKeys = [
    'content_learn_articles',
    'content_insights',
  ];

  /// Every call in this file goes through this timeout. Without it, a
  /// stalled request (a slow cold-start on the hosted backend, a dropped
  /// connection, anything) leaves its `await` hanging forever — no error,
  /// no fallback, just a screen stuck on its loading skeleton for good.
  static const Duration _timeout = Duration(seconds: 12);

  /// Removes the cookie the previous (Railway-login) build kept on the device.
  static Future<void> purgeLegacyCookie() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('session_cookie')) {
      await prefs.remove('session_cookie');
    }
  }

  /// Clears per-account cached content (called when the user signs out).
  static Future<void> clearContentCaches() async {
    close();
    final prefs = await SharedPreferences.getInstance();
    for (final key in _contentCacheKeys) {
      await prefs.remove(key);
      await prefs.remove('${key}_saved_at');
    }
  }

  /// Other 403 responses (including a failed App Check) must not trigger
  /// the email prompt or sign the user out.
  static final ValueNotifier<bool> verificationRequired = ValueNotifier(false);

  static void _noteForbidden(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['code'] == 'email_not_verified') {
        verificationRequired.value = true;
      }
    } catch (_) {
      // Not JSON: an ordinary 403.
    }
  }

  /// Asks the server who it thinks is signed in. Returns null if the call
  /// fails for any reason; used as a cheap end-to-end check that token auth
  /// works and that the server sees the latest verification status.
  static Future<AppMe?> getAppMe() async {
    try {
      final response = await authedGet(Uri.parse('$baseUrl/api/app/me'));
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) return null;
      notifyReachable(true);
      return AppMe(
        uid: (body['uid'] ?? '').toString(),
        email: (body['email'] ?? '').toString(),
        emailVerified: body['email_verified'] == true,
        name: (body['name'] ?? '').toString(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Fires when a request succeeds or fails to reach the host at all, so the app
  /// can show or clear its offline banner without polling.
  static ValueChanged<bool>? onReachabilityChanged;

  static void notifyReachable(bool reachable) =>
      onReachabilityChanged?.call(reachable);

  static Future<Map<String, String>> _headers({
    bool json = false,
    bool forceRefresh = false,
  }) async {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    // Throws AuthFailure(network) when the token cannot be renewed offline;
    // callers already treat any thrown error as "could not reach the server".
    // Start attestation and ID-token refresh together.
    final attestation = FirebaseBootstrap.appCheckToken().timeout(
      const Duration(seconds: 3),
      onTimeout: () => null,
    );
    final token = await AuthService.instance.getIdToken(
      forceRefresh: forceRefresh,
    );
    if (token == null || token.isEmpty) {
      throw const ApiSessionChanged();
    }
    headers['Authorization'] = 'Bearer $token';
    final check = await attestation;
    if (check != null && check.isNotEmpty) headers['X-Firebase-AppCheck'] = check;
    return headers;
  }

  /// Sends an authenticated request. On a 401 it forces one token refresh and
  /// retries once; if the server still says 401 the session is over and the
  /// user is returned to Sign in. A 403 never signs the user out.
  static Future<http.Response> _send(
    Uri uri, {
    Object? body,
    Duration? timeout,
  }) async {
    if (!configured ||
        uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        uri.origin != Uri.parse(baseUrl).origin) {
      throw http.ClientException('Invalid API address.');
    }
    final auth = AuthService.instance;
    final uid = auth.currentUser?.uid;
    final limit = timeout ?? _timeout;
    final clock = Stopwatch()..start();
    final generation = _generation;
    Duration remaining() {
      final left = limit - clock.elapsed;
      if (left <= Duration.zero) throw TimeoutException('Request deadline');
      return left;
    }

    // Never retain recommendation bodies, identity responses or POSTs here.
    final conditional = body == null && !uri.hasQuery && const {
      '/api/learn', '/api/insights', '/api/weekly-report', '/api/compliance',
    }.contains(uri.path);
    final saved = conditional ? _validated[uri] : null;

    // A retry must never pick up a different user's token, particularly on
    // destructive requests. Discard late responses from the old session too.
    void requireSameSession() {
      if (generation != _generation || uid == null || auth.currentUser?.uid != uid) {
        throw const ApiSessionChanged();
      }
    }

    Future<http.Response> attempt({bool refresh = false}) async {
      requireSameSession();
      final headers = await _headers(
        json: body != null,
        forceRefresh: refresh,
      ).timeout(remaining());
      requireSameSession();
      if (saved != null && saved.uid == uid) headers['If-None-Match'] = saved.etag;
      final cancel = Completer<void>();
      final request = http.AbortableRequest(
        body == null ? 'GET' : 'POST', uri, abortTrigger: cancel.future,
      )
        ..followRedirects = false
        ..headers.addAll(headers);
      if (body != null) request.bodyBytes = utf8.encode(jsonEncode(body));
      final left = remaining();
      final client = _client ??= http.Client();
      final response = await client.send(request)
          .then(http.Response.fromStream)
          .timeout(left, onTimeout: () {
            cancel.complete();
            throw TimeoutException('Request deadline');
          });
      requireSameSession();
      if (response.statusCode == 304 && saved != null && saved.uid == uid) {
        return saved.body;
      }
      if (conditional) {
        final tag = response.headers['etag'];
        if (response.statusCode == 200 && tag != null &&
            response.bodyBytes.length <= 1024 * 1024) {
          // A raw Response also references request headers and credentials.
          final snapshot = http.Response.bytes(
            response.bodyBytes,
            200,
            headers: {
              'content-type': response.headers['content-type'] ?? 'application/json',
            },
          );
          _validated[uri] = (uid: uid!, etag: tag, body: snapshot);
        } else {
          _validated.remove(uri);
        }
      }
      return response;
    }

    try {
      var response = await attempt();
      if (response.statusCode == 401) {
        // A failed renewal after an explicit denial must not revive a
        // previously saved recommendation as an offline fallback.
        try {
          response = await attempt(refresh: true);
        } catch (_) {
          throw const ApiSessionChanged();
        }
        if (response.statusCode == 401) {
          requireSameSession();
          unawaited(auth.signOut(notice: AuthService.signedOutMessage));
        }
      }
      if (response.statusCode == 403) _noteForbidden(response);
      return response;
    } on AuthFailure catch (e) {
      throw http.ClientException(e.message);
    }
  }

  /// Authenticated GET used by every service that talks to the backend.
  static Future<http.Response> authedGet(Uri uri, {Duration? timeout}) =>
      _send(uri, timeout: timeout);

  /// Authenticated JSON POST.
  static Future<http.Response> authedPost(
    Uri uri,
    Object body, {
    Duration? timeout,
  }) => _send(
    uri,
    body: body,
    timeout: timeout,
  );

  // A redirected HTML sign-in page can also have status 200. Only accept the
  // acknowledgement defined by the endpoint.
  static bool _acknowledged(http.Response response, String key, bool value) {
    if (response.statusCode != 200) return false;
    try {
      final body = jsonDecode(response.body);
      return body is Map && body[key] == value;
    } on FormatException {
      return false;
    }
  }

  /// Registers this device's push token with the backend, along with which
  /// kinds of push it wants. Safe to call repeatedly — the backend treats the
  /// token as the identity and updates it in place. Zero means no response,
  /// -1 means an unexpected response.
  static Future<int> registerDevice({
    required String token,
    required String platform,
    required bool signals,
    String? appVersion,
  }) async {
    try {
      final response = await authedPost(Uri.parse('$baseUrl/api/devices/register'), {
        'token': token,
        'platform': platform,
        'signals': signals,
        'app_version': ?appVersion,
      });
      notifyReachable(true);
      if (response.statusCode == 200 &&
          !_acknowledged(response, 'registered', true)) {
        return -1;
      }
      return response.statusCode;
    } on ApiSessionChanged {
      return 401;
    } catch (_) {
      return 0;
    }
  }

  /// Removes this device's push token from the backend (push switched off).
  static Future<bool> unregisterDevice(String token) async {
    try {
      final response = await authedPost(Uri.parse('$baseUrl/api/devices/unregister'), {
        'token': token,
      });
      notifyReachable(true);
      return _acknowledged(response, 'registered', false);
    } catch (_) {
      return false;
    }
  }

  /// Asks the server to permanently delete the signed-in account: the login
  /// itself and every push device registered to it. Returns null on success,
  /// or a plain-words reason. Safe to retry.
  static Future<String?> deleteAccount({required String uid}) async {
    if (AuthService.instance.currentUser?.uid != uid) {
      return 'Your sign-in changed. Try again.';
    }
    try {
      final response = await authedPost(
        Uri.parse('$baseUrl/api/account/delete'),
        const <String, dynamic>{},
      );
      if (_acknowledged(response, 'deleted', true)) {
        notifyReachable(true);
        return null;
      }
      notifyReachable(true);
      return 'We couldn’t delete your account right now. Please try again '
          'in a moment.';
    } on ApiSessionChanged {
      return 'Your sign-in changed. Sign in again before deleting the account.';
    } catch (_) {
      notifyReachable(false);
      return 'No connection. Check your internet and try again.';
    }
  }
}
