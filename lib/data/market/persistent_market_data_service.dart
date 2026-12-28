import 'dart:async';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';

import 'market_data_cache.dart';
import 'market_data_service.dart';
import 'market_models.dart';

/// Saves published content for use during outages. An authoritative empty
/// response or denial of access retires the saved copy immediately.
class PersistentMarketDataService implements MarketDataService, PreviewSource {
  /// Cached payloads hold analyst-published content only (see
  /// `LegacyCachePurge` for the one-time removal of older market caches).
  const PersistentMarketDataService(this.inner, {this.onSaved});

  final void Function(Object)? onSaved;

  @override
  MarketDataService previewing(void Function(Object) receive) =>
      PersistentMarketDataService(inner, onSaved: receive);

  final MarketDataService inner;

  // ── cache keys — one per independently-persisted surface ────────────────
  static const _kSignals = 'signals';
  static const _kCourses = 'courses';
  static const _kInsightNotes = 'insight_notes';
  static const _kWeeklyReports = 'weekly_reports';
  static const _kCompliance = 'compliance';

  // ── generic plumbing ─────────────────────────────────────────────────────

  Future<DataResult<T>> _persisted<T>(
    String key,
    Future<DataResult<T>> Function() fetch,
    Object? Function(T value) encode,
    T? Function(dynamic json) decode,
  ) async {
    final request = MarketDataCache.beginRequest(key);
    final user = AuthService.instance.currentUser;
    final uid = user?.uid;
    final live = fetch();
    final receive = onSaved;
    var pending = true;
    Future<T?>? preview;
    if (receive != null && user != null &&
        (key != _kSignals || user.emailVerified)) {
      preview = MarketDataCache.load<T>(key, decode, ownerUid: uid);
      unawaited(preview.then((value) {
        if (pending && value != null && MarketDataCache.isCurrent(key, request) &&
            AuthService.instance.currentUser?.uid == uid) {
          receive(value);
        }
      }));
    }
    final result = await live.whenComplete(() {
      pending = false;
    });
    if (AuthService.instance.currentUser?.uid != uid) {
      return DataResult<T>.empty(stale: true);
    }
    // A superseded reply cannot establish an empty notification baseline.
    if (!MarketDataCache.isCurrent(key, request)) {
      return DataResult<T>.empty(stale: true);
    }

    if (result.invalidatesCache) {
      // clear() invalidates synchronously. Retire the previous on-screen
      // copy without waiting for the platform's disk operation.
      unawaited(MarketDataCache.clear(key));
      return result;
    }
    if (result.isReady) {
      if (!result.stale) {
        unawaited(
          MarketDataCache.save(key, encode(result.value as T),
              request: request, ownerUid: uid),
        );
      }
      return result;
    }

    if (key == _kSignals && user != null && !user.emailVerified) return result;
    final cached = await (preview ??
        MarketDataCache.load<T>(key, decode, ownerUid: uid));
    if (!MarketDataCache.isCurrent(key, request) ||
        AuthService.instance.currentUser?.uid != uid) {
      return DataResult<T>.empty(stale: true);
    }
    if (cached != null) return DataResult<T>.ready(cached, stale: true);
    return result;
  }

  /// Same as [_persisted], for the list-returning surfaces — nearly all of
  /// them. Kept as a thin wrapper around [_persisted] rather than a
  /// parallel implementation, so both share one fallback/session-failure
  /// rule.
  Future<DataResult<List<T>>> _persistedList<T>(
    String key,
    Future<DataResult<List<T>>> Function() fetch,
    Object? Function(T value) encodeItem,
    T? Function(dynamic json) decodeItem,
  ) {
    return _persisted<List<T>>(
      key,
      fetch,
      (list) => list.map(encodeItem).toList(),
      (data) {
        if (data is! List) return null;
        final out = <T>[];
        for (final entry in data) {
          final item = decodeItem(entry);
          if (item != null) out.add(item);
        }
        return out.isEmpty ? null : out;
      },
    );
  }

  // ── MarketDataService ────────────────────────────────────────────────────

  @override
  Future<DataResult<List<Signal>>> getSignals() => _persistedList(
    _kSignals,
    inner.getSignals,
    (s) => s.toJson(),
    (j) => j is Map ? Signal.tryParse(j.cast<String, dynamic>()) : null,
  );

  @override
  Future<DataResult<List<Course>>> getCourses() => _persistedList(
    _kCourses,
    inner.getCourses,
    (c) => c.toJson(),
    (j) => j is Map ? Course.tryParse(j.cast<String, dynamic>()) : null,
  );

  @override
  Future<DataResult<List<InsightNote>>> getInsightNotes() => _persistedList(
    _kInsightNotes,
    inner.getInsightNotes,
    (n) => n.toJson(),
    (j) => j is Map ? InsightNote.tryParse(j.cast<String, dynamic>()) : null,
  );

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports() => _persistedList(
    _kWeeklyReports,
    inner.getWeeklyReports,
    (w) => w.toJson(),
    (j) => j is Map ? WeeklyReport.tryParse(j.cast<String, dynamic>()) : null,
  );

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo() => _persisted(
    _kCompliance,
    inner.getComplianceInfo,
    (c) => c.toJson(),
    (j) =>
        j is Map ? ComplianceInfo.tryParse(j.cast<String, dynamic>()) : null,
  );
}
