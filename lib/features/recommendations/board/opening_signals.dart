import 'package:flutter/widgets.dart';

import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/core/network/fault_injection.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendation_access.dart';

typedef _Feed = DataResult<List<Signal>>;

/// Hand the first authorised read to Home as it mounts. The splash never
/// waits for this work. Unclaimed reads expire at the end of the first frame.
class OpeningSignals {
  Object? _attempt;
  Future<_Feed>? _live;
  _Feed? _saved;
  ValueChanged<_Feed>? _deliver;
  VoidCallback? _check;
  bool Function()? _current;

  void start(String uid, MarketDataService source) {
    clear();
    final access = RecommendationAccess.instance;
    final push = PushService.instance;
    final changes = push.recommendationChanges.value;
    final opens = push.openSignalsRequests.value;
    final attempt = _attempt = Object();
    bool current() {
      final state = WidgetsBinding.instance.lifecycleState;
      return AuthService.instance.currentUser?.uid == uid &&
          AuthService.instance.phase.value == AuthPhase.signedIn &&
          !push.hasPendingDailyConcept &&
          changes == push.recommendationChanges.value &&
          opens == push.openSignalsRequests.value &&
          state != AppLifecycleState.paused &&
          state != AppLifecycleState.hidden &&
          state != AppLifecycleState.detached;
    }

    void check() {
      if (!current() || access.isLocked || _live != null) {
        clear();
        return;
      }
      if (!access.isUnlocked) return;
      final feed = source.withPreview<List<Signal>>((saved) {
        if (_attempt != attempt || !current() || !access.isUnlocked ||
            AuthService.instance.currentUser?.emailVerified != true ||
            ApiService.verificationRequired.value) {
          return;
        }
        final deliver = _deliver;
        if (deliver == null) {
          _saved = saved;
        } else {
          deliver(saved);
        }
      });
      // Observe failures even if a deep link diverts this launch from Home.
      _live = feed.getSignals().catchError((Object error) {
        return _Feed.failed(
          error is DataFailure ? error : const DataFailure.malformed(),
        );
      }).whenComplete(() {
        // A completed response supersedes any undelivered saved preview.
        if (_attempt == attempt) _saved = null;
      });
    }

    _current = current;
    _check = check;
    access.addListener(check);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_attempt == attempt && _deliver == null) clear();
    });
    check();
  }

  Future<DataResult<List<Signal>>>? take(
    ValueChanged<DataResult<List<Signal>>> onPreview,
  ) {
    final live = _live;
    if (live == null || _deliver != null || _current?.call() != true ||
        !RecommendationAccess.instance.isUnlocked) {
      return null;
    }
    final attempt = _attempt;
    _deliver = onPreview;
    final saved = _saved;
    _saved = null;
    if (saved != null && AuthService.instance.currentUser?.emailVerified == true &&
        !ApiService.verificationRequired.value) {
      onPreview(saved);
    }
    final uid = AuthService.instance.currentUser?.uid;
    return live.then((result) {
      if (_attempt != attempt || uid == null ||
          AuthService.instance.currentUser?.uid != uid ||
          AuthService.instance.phase.value != AuthPhase.signedIn ||
          !RecommendationAccess.instance.isUnlocked) {
        return const _Feed.empty(stale: true);
      }
      if (result.stale && (AuthService.instance.currentUser?.emailVerified != true ||
          ApiService.verificationRequired.value)) {
        return const _Feed.failed(DataFailure.api(statusCode: 403));
      }
      return result;
    }).whenComplete(() {
      if (_attempt == attempt) clear();
    });
  }

  void clear() {
    final check = _check;
    if (check != null) RecommendationAccess.instance.removeListener(check);
    _check = null;
    _current = null;
    _attempt = null;
    _live = null;
    _saved = null;
    _deliver = null;
  }
}
