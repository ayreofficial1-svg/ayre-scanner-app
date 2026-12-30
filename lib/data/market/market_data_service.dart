import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;

import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/core/network/fault_injection.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';

import 'market_models.dart';

/// A section's result: the payload plus enough context for the UI to pick between
/// its ready / empty / failed / stale treatments without knowing anything about
/// the transport.
class DataResult<T> {
  const DataResult.ready(this.value, {this.stale = false, this.etag, this.checkedAt})
    : failure = null,
      isEmpty = false;

  const DataResult.empty({this.stale = false})
    : checkedAt = null,
      etag = null,
      value = null,
      failure = null,
      isEmpty = true;

  const DataResult.failed(this.failure)
    : checkedAt = null,
      etag = null,
      value = null,
      stale = false,
      isEmpty = false;

  final T? value;
  final String? etag;

  /// Last successful validation. Older saved copies may have no timestamp.
  final DateTime? checkedAt;
  final DataFailure? failure;

  /// Older than the feed's normal cadence. Last-known values stay visible and
  /// the UI flags the delay — this is degraded-but-shown, not an error.
  final bool stale;
  final bool isEmpty;

  bool get isReady => value != null;
  bool get isFailed => failure != null;

  /// An empty feed, lost access or an expired session supersedes any copy
  /// of this content, including a copy already on screen.
  bool get invalidatesCache =>
      isEmpty ||
      failure?.requiresReauth == true ||
      failure?.statusCode == 401 ||
      failure?.statusCode == 403;

  /// Keep a clearly identified saved copy during a temporary outage.
  DataResult<T> keepingLastGood(DataResult<T>? previous) {
    if (!isFailed || invalidatesCache) return this;
    if (previous == null || !previous.isReady) return this;
    return DataResult<T>.ready(
      previous.value,
      stale: true,
      checkedAt: previous.checkedAt,
    );
  }

  DataPhaseSnapshot get phase {
    if (isFailed) return DataPhaseSnapshot.failed;
    if (isEmpty) return DataPhaseSnapshot.empty;
    if (isReady) return DataPhaseSnapshot.ready;
    return DataPhaseSnapshot.empty;
  }
}

enum DataPhaseSnapshot { ready, empty, failed }

/// Everything the app needs from the Ayre backend: the analyst's published
/// work. Screens depend on this interface only, so the concrete source (the
/// Ayre backend or a QA double) is swappable without touching a widget.
abstract interface class MarketDataService {
  Future<DataResult<List<Signal>>> getSignals();

  /// Admin-entered weekly performance reports (`GET /api/weekly-report`),
  /// newest week first, shown on the Reports tab.
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports({bool forceRefresh = false});

  /// The SEBI Research Analyst registration number and its disclaimer, for
  /// the Research Analyst information screen (`GET /api/compliance`).
  Future<DataResult<ComplianceInfo>> getComplianceInfo({bool forceRefresh = false});
}

/// Optional, scoped to one read. A saved preview never completes the
/// network request or establishes a notification baseline.
abstract interface class PreviewSource {
  MarketDataService previewing(void Function(Object) receive);
}

extension SavedPreview on MarketDataService {
  MarketDataService withPreview<T extends Object>(
    void Function(DataResult<T>) receive,
  ) {
    final source = this;
    if (source is! PreviewSource) return source;
    return (source as PreviewSource).previewing((value) {
      if (value is DataResult<T>) {
        receive(value);
      } else if (value is T) {
        receive(DataResult<T>.ready(value, stale: true));
      }
    });
  }
}

// Keep the HTTP response and service on the caller's isolate. Only the raw
// text, simple metadata and a static model parser cross to the worker.
typedef _FeedInput<T> = ({
  String raw,
  List<String> rootKeys,
  T? Function(Map<String, dynamic>) parse,
  String? etag,
});

DataResult<List<T>> _decodeFeed<T>(_FeedInput<T> input) {
  final decoded = jsonDecode(input.raw);
  List<dynamic>? list;
  if (decoded is List) {
    list = decoded;
  } else if (decoded is Map<String, dynamic>) {
    for (final key in input.rootKeys) {
      if (decoded[key] is List) {
        list = decoded[key] as List;
        break;
      }
    }
  }
  if (list == null) throw const DataFailure.malformed();
  if (list.isEmpty) return DataResult<List<T>>.empty();

  final rows = <T>[];
  for (final entry in list) {
    if (entry is! Map) continue;
    final parsed = input.parse(entry.cast<String, dynamic>());
    if (parsed != null) rows.add(parsed);
  }
  // A nonempty response with no parseable rows is not a withdrawal.
  if (rows.isEmpty) throw const DataFailure.malformed();
  return DataResult.ready(
    rows,
    etag: rows.length == list.length ? input.etag : null,
  );
}

/// Reads every surface from the Ayre backend. All of it is analyst-published
/// content: recommendations, weekly reports and the
/// registration details.
class RemoteMarketDataService implements MarketDataService {
  const RemoteMarketDataService({
    this.baseUrl = ApiService.baseUrl,
    this.timeout = const Duration(seconds: 12),
  });

  final String baseUrl;
  final Duration timeout;

  // ── Endpoint contract, as the backend actually exposes it ────────────────
  static const _signals = '/api/signals';

  /// Admin-entered, read-only from this app's point of view — the website
  /// writes it via POST/DELETE (Phase 4); the app only ever GETs it.
  static const _weeklyReport = '/api/weekly-report';

  /// Two config strings, nothing computed per request.
  static const _compliance = '/api/compliance';

  @override
  Future<DataResult<List<Signal>>> getSignals() {
    return _parsedList(
      surface: DataSurface.signals,
      path: _signals,
      rootKeys: const ['signals', 'data'],
      parse: Signal.tryParse,
    );
  }

  // ── Plumbing ─────────────────────────────────────────────────────────────

  /// Retry policy for [_get]: up to [_maxAttempts] tries with these delays.
  static const int _maxAttempts = 3;
  static const List<Duration> _retryDelays = [
    Duration(milliseconds: 700),
    Duration(milliseconds: 1500),
  ];

  static bool _isTransientStatus(int code) =>
      code == 502 || code == 503 || code == 504;

  /// Every HTTP concern lives here: the bearer token, the timeout, retries,
  /// and the mapping from transport outcomes onto [DataFailure].
  ///
  /// Transient failures (socket/DNS errors while the network comes back after
  /// the app was backgrounded, gateway 502/503/504, one timeout) are retried
  /// with a short backoff. The app is only reported offline once every attempt
  /// has failed.
  Future<http.Response> _get(String path, {String? etag}) async {
    final uid = AuthService.instance.currentUser?.uid;
    void checkAccount() {
      if (uid == null || AuthService.instance.currentUser?.uid != uid) {
        throw const DataFailure.session();
      }
    }

    const budget = Duration(seconds: 18);
    final clock = Stopwatch()..start();
    DataFailure? lastFailure;
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      if (attempt > 0) {
        final delay = _retryDelays[attempt - 1];
        if (clock.elapsed + delay >= budget) break;
        await Future<void>.delayed(delay);
      }
      // Each retry creates a new authenticated request. Never let one
      // continue under a different account after the backoff.
      checkAccount();
      final remaining = budget - clock.elapsed;
      if (remaining <= Duration.zero) throw const DataFailure.timeout();
      try {
        final response = await ApiService.authedGet(
          Uri.parse('$baseUrl$path'),
          ifNoneMatch: etag,
          timeout: remaining < timeout ? remaining : timeout,
        );
        checkAccount();
        // ApiService has already refreshed the token once and, if the server
        // still refuses it, returned the user to Sign in.
        if (response.statusCode == 401) {
          throw const DataFailure.session();
        }
        // 403 means "not allowed here", never "signed out".
        if (response.statusCode == 403) {
          throw const DataFailure.api(statusCode: 403);
        }
        if (_isTransientStatus(response.statusCode)) {
          lastFailure = DataFailure.api(statusCode: response.statusCode);
          continue;
        }
        if (response.statusCode == 304 && etag != null) {
          ApiService.notifyReachable(true);
          return response;
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw DataFailure.api(statusCode: response.statusCode);
        }
        ApiService.notifyReachable(true);
        return response;
      } on ApiSessionChanged {
        throw const DataFailure.session();
      } on DataFailure {
        rethrow;
      } on TimeoutException {
        lastFailure = const DataFailure.timeout();
        // A timeout already cost `timeout` seconds; allow only one retry.
        if (attempt >= 1) break;
      } catch (_) {
        // DNS failure, socket error, malformed URL — "we couldn't reach it".
        lastFailure = const DataFailure.offline();
      }
    }
    checkAccount();
    final failure = lastFailure ?? const DataFailure.offline();
    if (failure.reason == DataFailureReason.offline) {
      ApiService.notifyReachable(false);
    }
    throw failure;
  }

  /// Wraps a fetch in fault injection and turns any [DataFailure] into a result
  /// the UI can render, so no screen ever sees a raw exception.
  Future<DataResult<T>> _run<T>(
    DataSurface surface,
    Future<DataResult<T>> Function() body, {
    DataResult<T> Function()? onEmpty,
  }) async {
    try {
      return await FaultInjector.instance.guard<DataResult<T>>(
        surface,
        body,
        onEmpty: onEmpty,
        onMalformed: () => const DataResult.failed(DataFailure.malformed()),
      );
    } on DataFailure catch (failure) {
      return DataResult.failed(failure);
    } catch (_) {
      return const DataResult.failed(DataFailure.malformed());
    }
  }

  Future<DataResult<List<T>>> _parsedList<T>({
    required DataSurface surface,
    required String path,
    required List<String> rootKeys,
    required T? Function(Map<String, dynamic> json) parse,
    DataResult<List<T>>? previous,
  }) {
    return _run(surface, () async {
      final response = await _get(path, etag: previous?.etag);
      if (response.statusCode == 304 && previous != null) return previous;
      final input = (
        raw: response.body,
        rootKeys: rootKeys,
        parse: parse,
        etag: path == _weeklyReport ? response.headers['etag'] : null,
      );
      // Large responses already used a worker for JSON. Construct the typed
      // rows there too, including each week's nested stocks and their dates.
      if (input.raw.length >= 64 * 1024) {
        return compute(_decodeFeed<T>, input, debugLabel: 'Decode $path');
      }
      return _decodeFeed<T>(input);
    }, onEmpty: () => DataResult<List<T>>.empty());
  }

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports({
    bool forceRefresh = false,
    DataResult<List<WeeklyReport>>? previous,
  }) {
    return _parsedList(
      previous: previous,
      surface: DataSurface.weeklyReport,
      path: _weeklyReport,
      rootKeys: const ['reports', 'data'],
      parse: WeeklyReport.tryParse,
    );
  }

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo({
    bool forceRefresh = false,
    DataResult<ComplianceInfo>? previous,
  }) {
    return _run(DataSurface.compliance, () async {
      final response = await _get(_compliance, etag: previous?.etag);
      if (response.statusCode == 304 && previous != null) return previous;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const DataFailure.malformed();
      final parsed = ComplianceInfo.tryParse(decoded);
      if (parsed == null) return const DataResult<ComplianceInfo>.empty();
      return DataResult.ready(parsed, etag: response.headers['etag']);
    }, onEmpty: () => const DataResult<ComplianceInfo>.empty());
  }
}
