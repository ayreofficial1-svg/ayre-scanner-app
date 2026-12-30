import 'dart:async';

import 'package:ayre_scanner/core/network/api_service.dart';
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
  static const _kWeeklyReports = 'weekly_reports';
  static const _kCompliance = 'compliance';

  // A recommendation fetch always starts immediately. Slow-changing content
  // can reuse a verified copy, and manual refresh still validates its ETag.
  Future<DataResult<T>> _persisted<T extends Object>(
    String key,
    Future<DataResult<T>> Function(DataResult<T>? previous) fetch,
    Object Function(T value) encode,
    T? Function(dynamic json) decode, {
    Duration? lifetime,
    bool forceRefresh = false,
  }) {
    final user = AuthService.instance.currentUser;
    final uid = user?.uid;
    Future<DataResult<T>> read(Object request) async {
      bool current() => MarketDataCache.isCurrent(key, request) &&
          AuthService.instance.currentUser?.uid == uid;
      bool canRead() => uid != null && (key != _kSignals ||
          (AuthService.instance.currentUser?.emailVerified == true &&
              !ApiService.verificationRequired.value));
      final receive = onSaved;
      DataResult<T> preview(SavedMarketData<T> copy) => DataResult<T>.ready(
        copy.value, stale: true, checkedAt: copy.checkedAt,
      );
      final immediate = lifetime == null ? fetch(null) : null;
      var pending = true;
      Future<SavedMarketData<T>?>? saved;
      DataResult<T>? previous;
      if (canRead() && (receive != null || lifetime != null)) {
        saved = MarketDataCache.read<T>(
          key,
          decode,
          ownerUid: uid,
          reuseList: key == _kWeeklyReports,
        );
        if (lifetime != null) {
          final copy = await saved;
          if (!current()) return DataResult<T>.empty(stale: true);
          if (copy != null) {
            previous = DataResult<T>.ready(
              copy.value, etag: copy.etag, checkedAt: copy.checkedAt,
            );
            final checkedAt = copy.checkedAt;
            if (!forceRefresh && checkedAt != null) {
              final age = DateTime.now().difference(checkedAt);
              if (!age.isNegative && age < lifetime) return previous;
            }
            receive?.call(preview(copy));
          }
        } else if (receive != null) {
          unawaited(saved.then((copy) {
            if (pending && current() && canRead() && copy != null) {
              receive(preview(copy));
            }
          }));
        }
      }

      if (!current()) return DataResult<T>.empty(stale: true);
      final result = await (immediate ?? fetch(previous)).whenComplete(() {
        pending = false;
      });
      if (!current()) return DataResult<T>.empty(stale: true);
      if (result.invalidatesCache) {
        unawaited(MarketDataCache.clear(key));
        return result;
      }
      final value = result.value;
      if (value != null) {
        if (!result.stale && uid != null) {
          unawaited(MarketDataCache.save(
            key,
            encode(value),
            request: request,
            ownerUid: uid,
            etag: result.etag,
            decodedRows: key == _kWeeklyReports && value is List<WeeklyReport>
                ? value
                : null,
          ));
        }
        if (result.stale) return result;
        return DataResult<T>.ready(
          value, etag: result.etag, checkedAt: result.checkedAt ?? DateTime.now(),
        );
      }
      if (!canRead()) return result;
      final copy = await (saved ?? MarketDataCache.read<T>(key, decode, ownerUid: uid));
      if (!current()) return DataResult<T>.empty(stale: true);
      return copy == null || !canRead() ? result : preview(copy);
    }

    if (lifetime == null || uid == null) {
      return read(MarketDataCache.beginRequest(key));
    }
    return MarketDataCache.share(key, uid, forceRefresh, read);
  }

  static List<T>? _decodeList<T>(dynamic data, T? Function(Map<String, dynamic>) parse) {
    if (data is! List || data.isEmpty) return null;
    final items = <T>[];
    for (final row in data) {
      if (row is! Map) return null;
      final item = parse(row.cast<String, dynamic>());
      // An incomplete copy must not validate against a full response's ETag.
      if (item == null) return null;
      items.add(item);
    }
    return items;
  }

  @override
  Future<DataResult<List<Signal>>> getSignals() => _persisted<List<Signal>>(
    _kSignals,
    (_) => inner.getSignals(),
    (items) => items.map((s) => s.toJson()).toList(),
    (data) => _decodeList(data, Signal.tryParse),
  );

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports({
    bool forceRefresh = false,
  }) {
    final remote = inner;
    return _persisted<List<WeeklyReport>>(
      _kWeeklyReports,
      (previous) => remote is RemoteMarketDataService
          ? remote.getWeeklyReports(previous: previous)
          : remote.getWeeklyReports(forceRefresh: forceRefresh),
      (items) => items.map((w) => w.toJson()).toList(),
      (data) => _decodeList(data, WeeklyReport.tryParse),
      lifetime: const Duration(hours: 1),
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo({
    bool forceRefresh = false,
  }) {
    final remote = inner;
    return _persisted<ComplianceInfo>(
      _kCompliance,
      (previous) => remote is RemoteMarketDataService
          ? remote.getComplianceInfo(previous: previous)
          : remote.getComplianceInfo(forceRefresh: forceRefresh),
      (info) => info.toJson(),
      (data) => data is Map
          ? ComplianceInfo.tryParse(data.cast<String, dynamic>()) : null,
      lifetime: const Duration(hours: 24),
      forceRefresh: forceRefresh,
    );
  }
}
