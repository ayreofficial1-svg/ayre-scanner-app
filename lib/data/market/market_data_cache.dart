import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:shared_preferences/shared_preferences.dart';

dynamic _decodeEnvelope(String raw) => jsonDecode(raw);

typedef SavedMarketData<T> = ({T value, DateTime? checkedAt, String? etag});

/// On-device persistence for the last-known-good payload behind every content
/// surface (signals, weekly reports, compliance info).
///
/// A storage failure should never prevent a live result from being shown.
class MarketDataCache {
  const MarketDataCache._();

  static const _prefix = 'market_cache::';

  // A refresh can outlive its screen or the account that started it. Keep
  // ownership here so a new service instance or a purge also supersedes it.
  static final _requests = <String, Object>{};
  static final _invalidated = <String>{};
  static final _inFlight = <String, ({
    String uid, Object request, bool forced, Future<Object> result,
  })>{};

  /// A manual refresh must never join a read that can return from disk alone.
  /// A purge or a change of account disqualifies any earlier request.
  static Future<T> share<T extends Object>(
    String key,
    String uid,
    bool forceRefresh,
    Future<T> Function(Object request) read,
  ) {
    final pending = _inFlight[key];
    if (pending != null && pending.uid == uid &&
        isCurrent(key, pending.request) && (!forceRefresh || pending.forced)) {
      return pending.result as Future<T>;
    }
    final request = beginRequest(key);
    final result = read(request).whenComplete(() {
      if (_inFlight[key]?.request == request) _inFlight.remove(key);
    });
    _inFlight[key] = (uid: uid, request: request, forced: forceRefresh, result: result);
    return result;
  }

  static Object beginRequest(String key) => _requests[key] = Object();

  static bool isCurrent(String key, Object request) =>
      identical(_requests[key], request);

  /// Saves [data] (anything `jsonEncode` accepts — the models' own `toJson`
  /// output) under [key], alongside the time it was written. Overwrites
  /// whatever was previously saved under that key, so the cache always holds
  /// the most recently seen good reading, never a stale one layered under an
  /// older one.
  static Future<void> save(
    String key,
    Object? data, {
    Object? request,
    String? ownerUid,
    String? etag,
  }) async {
    if (data == null) return;
    final owner = request ?? beginRequest(key);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!isCurrent(key, owner)) return;
      final saved = await prefs.setString(
        '$_prefix$key',
        jsonEncode({
          'ownerUid': ownerUid,
          'cachedAt': DateTime.now().toUtc().toIso8601String(),
          if (etag != null) 'etag': etag,
          'data': data,
        }),
      );
      if (saved && isCurrent(key, owner)) _invalidated.remove(key);
    } catch (_) {
      // Best-effort — see class doc.
    }
  }

  /// Loads whatever was last saved under [key] and runs it through [decode]
  /// (typically a model's `tryParse`). Returns null when nothing was ever
  /// saved, the saved value is corrupt, or [decode] itself returns null —
  /// every case collapses to "no fallback available" for the caller.
  static Future<SavedMarketData<T>?> read<T>(
    String key,
    T? Function(dynamic data) decode, {
    String? ownerUid,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_invalidated.contains(key)) return null;
      final raw = prefs.getString('$_prefix$key');
      if (raw == null) return null;
      final envelope = raw.length >= 64 * 1024
          ? await compute(_decodeEnvelope, raw)
          : jsonDecode(raw);
      if (_invalidated.contains(key)) return null;
      if (envelope is! Map<String, dynamic>) return null;
      if (envelope['ownerUid'] != ownerUid) return null;
      final value = decode(envelope['data']);
      if (value == null) return null;
      final tag = envelope['etag'];
      return (
        value: value,
        checkedAt: DateTime.tryParse(envelope['cachedAt']?.toString() ?? ''),
        etag: tag is String && RegExp(r'^(?:W/)?"[a-zA-Z0-9._-]{1,128}"$').hasMatch(tag)
            ? tag : null,
      );
    } catch (_) {
      return null;
    }
  }

  /// Removes a single cached surface. Used by the one-time legacy purge and
  /// by account switching.
  static Future<void> clear(String key) async {
    // Invalidate synchronously, even if storage is unavailable. An older
    // network reply must never restore data after this call.
    _requests.remove(key);
    _inFlight.remove(key);
    _invalidated.add(key);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_invalidated.contains(key)) await prefs.remove('$_prefix$key');
    } catch (_) {
      // Best-effort — see class doc.
    }
  }

  /// Removes every cached surface whose key starts with [keyPrefix] (used by
  /// the legacy purge for keys that carried a suffix).
  static Future<void> clearPrefix(String keyPrefix) async {
    final keys = _requests.keys.where((k) => k.startsWith(keyPrefix)).toSet();
    final clearing = Future.wait(keys.map(clear));
    try {
      final prefs = await SharedPreferences.getInstance();
      final full = '$_prefix$keyPrefix';
      for (final k in prefs.getKeys().where((k) => k.startsWith(full)).toList()) {
        final key = k.substring(_prefix.length);
        if (!_requests.containsKey(key) && !keys.contains(key)) {
          await clear(key);
        }
      }
    } catch (_) {
      // Best-effort — see class doc.
    }
    await clearing;
  }
}
