import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/core/network/reachability.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/notifications/notification_copy.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/recommendations/data/seen_signals_store.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_heading.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_levels.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_style.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_instrument_tile.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'recommendation_list.dart';
part 'recommendation_card.dart';
part 'walkthrough_levels.dart';
part 'recommendation_placeholders.dart';

/// Lets a host reload a [SignalsSection] (pull-to-refresh, retry) without
/// owning its data. Attached by the section's state; every call is a no-op
/// while nothing is attached (before mount, after dispose).
class SignalsSectionController extends ChangeNotifier {
  _SignalsSectionState? _state;

  /// A cached preview is still waiting on the initial network response.
  bool get loading => _state?._result == null;

  void _initialLoadFinished() => notifyListeners();

  /// Reloads the signals. [silent] is kept for source compatibility; the
  /// section no longer fires a completion haptic (A5).
  Future<void> reload({bool silent = false}) async {
    await _state?._load();
  }
}

/// The signal board as a self-contained, scroll-agnostic section (Spec §13.2).
///
/// Every published recommendation uses the same card for its entry and exit
/// price ranges, stop loss and rationale, in the order the API returns.
///
/// This widget **owns** the signals fetch, `keepingLastGood`, the
/// [SeenSignalsStore] diff and the [NotificationLog] write. Home supplies
/// the sliver gutters. Box hosts continue to use the single or multi-column grid.
class SignalsSection extends StatefulWidget {
  const SignalsSection({
    super.key,
    required this.marketData,
    this.active = true,
    this.controller,
    this.forceColumns,
    this.sliverWrap,
  });

  final MarketDataService marketData;

  /// Whether the host is currently showing. Loading is deferred until first
  /// active so a shell that mounts every tab doesn't fire all their requests in
  /// the same short window.
  final bool active;

  final SignalsSectionController? controller;

  /// Pins the card grid to this many columns regardless of screen width.
  /// Home passes 1: its content frame is a single reading column, so a
  /// multi-column grid there would only cramp the cards. The multi-column
  /// branch itself is kept for hosts that are wide enough.
  final int? forceColumns;
  final Widget Function(Widget)? sliverWrap;

  @override
  State<SignalsSection> createState() => _SignalsSectionState();
}

enum RecommendationStatus { preview, current, saved }

DateTime? _revisionDate(Signal signal) =>
    DateTime.tryParse(signal.revisedAt ?? '')?.toLocal();

String _revisionTime(DateTime local) {
  final hour = local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'am' : 'pm';
  final zone = local.timeZoneOffset == const Duration(hours: 5, minutes: 30)
      ? 'IST'
      : 'local time';
  return '${hour == 0 ? 12 : hour}:$minute $period $zone';
}

class _SignalsSectionState extends State<SignalsSection> with WidgetsBindingObserver {
  // A disk preview and a network fallback both arrive marked stale. Only a
  // completed request can establish that the board couldn't be refreshed.
  DataResult<List<Signal>>? _result;
  DataResult<List<Signal>>? _preview;
  DataResult<List<Signal>>? get _visible => _result ?? _preview;

  RecommendationStatus get _status {
    if (_preview != null) return RecommendationStatus.preview;
    if (_result?.stale == true) return RecommendationStatus.saved;
    return RecommendationStatus.current;
  }

  int _request = 0;
  Timer? _fallback;
  bool _background = false;
  bool _retrying = false;
  bool _hasShownRecommendations = false;
  bool _animateFirstList = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    final state = WidgetsBinding.instance.lifecycleState;
    _background = state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
    if (widget.active && !_background) _load();
    WidgetsBinding.instance.addObserver(this);
    PushService.instance.recommendationChanges.addListener(_onPublication);
    ReachabilityStore.instance.addListener(_onReachability);
    ApiService.verificationRequired.addListener(_onVerification);
  }

  void _onVerification() {
    if (!ApiService.verificationRequired.value &&
        AuthService.instance.currentUser?.emailVerified == true &&
        _result?.failure?.statusCode == 403) {
      _load();
    }
  }

  void _onPublication() {
    if (widget.active && !_background) unawaited(_load());
  }

  void _onReachability() {
    // A different API call can confirm recovery before the next scheduled
    // refresh. An active timer means our own request already finished.
    if (!ReachabilityStore.instance.offline && _fallback?.isActive == true &&
        (_result?.stale == true || _result?.isFailed == true)) {
      _onPublication();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _background = true;
      _fallback?.cancel();
    } else if (state == AppLifecycleState.resumed && _background) {
      _background = false;
      if (widget.active) unawaited(_load());
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    _fallback?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    PushService.instance.recommendationChanges.removeListener(_onPublication);
    ReachabilityStore.instance.removeListener(_onReachability);
    ApiService.verificationRequired.removeListener(_onVerification);
    super.dispose();
  }

  @override
  void didUpdateWidget(SignalsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller?._state == this) {
        oldWidget.controller!._state = null;
      }
      widget.controller?._state = this;
    }
    if (!widget.active) {
      _fallback?.cancel();
    } else if (!oldWidget.active && !_background) {
      _load();
    }
  }

  Future<void> _load() {
    // A publication or manual refresh can postdate an in-flight snapshot.
    // Fetch immediately and let only the newest reply update the board.
    _fallback?.cancel();
    final request = ++_request;
    return _fetch(request).whenComplete(() {
      if (!mounted || request != _request) return;
      // Recovery for a missed push, disabled alerts, or a silent withdrawal.
      // Start the timer only after the current read finishes.
      if (widget.active && !_background && _result?.failure?.statusCode != 403) {
        _fallback = Timer(const Duration(minutes: 1), () {
          if (mounted && widget.active && !_background) unawaited(_load());
        });
      }
    });
  }

  Future<void> _fetch(int request) async {
    if (!_retrying && (_result?.stale == true || _result?.isFailed == true)) {
      setState(() => _retrying = true);
    }
    final source = _visible != null
        ? widget.marketData
        : widget.marketData.withPreview<List<Signal>>((saved) {
            if (!mounted || request != _request || _visible != null) return;
            if (saved.value?.isNotEmpty != true) return;
            setState(() {
              _preview = saved;
              _hasShownRecommendations = true;
            });
          });
    final incoming = await source.getSignals();
    if (!mounted || request != _request) return;
    final initial = _result == null;
    final result = incoming.keepingLastGood(_visible);
    setState(() {
      _result = result;
      _preview = null;
      _retrying = false;
      final hasRecommendations = result.value?.isNotEmpty == true;
      _animateFirstList =
          hasRecommendations &&
          !_hasShownRecommendations &&
          !result.stale &&
          !incoming.isFailed;
      _hasShownRecommendations = _hasShownRecommendations || hasRecommendations;
    });
    if (initial) widget.controller?._initialLoadFinished();
    if (_animateFirstList && widget.sliverWrap != null) {
      // Existing rows keep their entrance. Rows created later by scrolling
      // (including recycled first rows) should be immediately readable.
      WidgetsBinding.instance.addPostFrameCallback((_) => _animateFirstList = false);
    }
    // A5: no completion haptic after a refresh.

    // A successful empty board establishes a baseline too. Never record a
    // saved copy as newly published or send internal IDs to the UI.
    if (incoming.stale || incoming.isFailed) return;
    final byKey = {
      for (final signal in incoming.value ?? const <Signal>[])
        signal.seenKey: signal,
    };
    final revisions = byKey.map(
      (key, signal) => MapEntry(key, _revisionDate(signal)),
    );
    final fresh = await SeenSignalsStore.diffAndRecord(revisions);
    if (!mounted || request != _request || fresh.isEmpty) return;
    // A refresh can contain both new picks and revisions. Give each update
    // its own stock, event type and deduplication key in the saved history.
    final now = DateTime.now();
    await NotificationLog.instance.addAll(fresh.map((key) {
      final signal = byKey[key]!;
      final revision = revisions[key];
      final copy = NotificationCopy.signal(
        stock: signal.symbol,
        revised: revision != null,
        potentialReturnPct: signal.potentialReturnPct,
      );
      return Notice(
        kind: revision == null ? NoticeKind.signal : NoticeKind.revised,
        signalKey: key,
        revisedAt: revision,
        title: copy.title,
        body: copy.body,
        at: now,
      );
    }));
  }

  @override
  Widget build(BuildContext context) {
    final columns = widget.forceColumns ?? AppBreakpoints.columns(context);

    final wrap = widget.sliverWrap;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RecommendationHeading(),
        ..._board(columns),
      ],
    );
    if (wrap == null) return heading;

    final signals = _visible?.value ?? const <Signal>[];
    return SliverMainAxisGroup(slivers: [
      SliverToBoxAdapter(child: wrap(heading)),
      if (signals.isNotEmpty)
        SliverList.builder(
          itemCount: signals.length,
          itemBuilder: (_, index) => wrap(Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpace.cardGap),
            child: _SignalList.card(
              signals[index],
              index,
              status: _status,
              animate: _animateFirstList,
            ),
          )),
        ),
    ]);
  }

  List<Widget> _board(int columns) {
    final result = _visible;
    if (result == null) return const [RecommendationsSkeleton()];
    final signals = result.value ?? const <Signal>[];
    if (result.failure?.statusCode == 403) {
      final email = ApiService.verificationRequired.value;
      return [
        StatePanel.failed(
          headline: email ? 'Verify your email' : 'Couldn’t verify access',
          message: email
              ? 'Open the link in your email to see recommendations.'
              : 'Use the latest version of Investee and try again.',
          onRetry: _load,
          retrying: _retrying,
        ),
      ];
    }
    if (result.isFailed || (signals.isEmpty && result.stale)) {
      return [
        StatePanel.failed(
          headline: 'Couldn’t load recommendations',
          message: 'Check your connection and pull down to try again.',
          onRetry: _load,
          retrying: _retrying,
        ),
      ];
    }

    if (signals.isEmpty) {
      return const [_EmptyRecommendations()];
    }

    // The backend returns every published signal in one neutral order, so
    // Flutter shows them all the same way and doesn't re-rank anything.
    return [
      AppMotion.resize(
        context,
        alignment: Alignment.topCenter,
        duration: AppMotion.expand,
        curve: AppMotion.easeInOut,
        child: _status == RecommendationStatus.saved
            ? Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s8),
                child: _SavedNotice(
                  onRetry: _retrying ? null : _load,
                ),
              )
            : const SizedBox.shrink(),
      ),
      const CardLessonLink.recommendation(),
      const SizedBox(height: AppSpace.s8),
      if (widget.sliverWrap == null)
        _SignalList(
          key: const ValueKey('recommendation-list'),
          columns: columns,
          signals: signals,
          status: _status,
          animate: _animateFirstList,
        ),
    ];
  }
}
