import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/core/network/fault_injection.dart';
import 'package:ayre_scanner/core/network/reachability.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/notifications/notification_copy.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/onboarding/first_use_tip.dart';
import 'package:ayre_scanner/features/recommendations/board/opening_signals.dart';
import 'package:ayre_scanner/features/recommendations/board/saved_copy_notice.dart';
import 'package:ayre_scanner/features/recommendations/data/seen_signals_store.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_heading.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_levels.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_style.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_stock_identity.dart';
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
  SignalsSectionController({this.opening});

  final OpeningSignals? opening;
  _SignalsSectionState? _state;

  /// A cached preview is still waiting on the initial network response.
  bool get loading => _state?._result == null;

  /// An alert can be newer than the request started during sign-in.
  bool get readPredatesAlert {
    final read = _state?._reading;
    return read != null &&
        read.opens != PushService.instance.openSignalsRequests.value;
  }

  void _initialLoadFinished() => notifyListeners();

  /// Search only the board currently mounted behind the access gate.
  Future<bool> focusSignal(String id) async =>
      await _state?._focusSignal(id) ?? false;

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
    this.onlySignalKey,
    this.forceColumns,
    this.sliverWrap,
    this.onOpenReports,
  });

  final MarketDataService marketData;

  /// Whether the host is currently showing. Loading is deferred until first
  /// active so a shell that mounts every tab doesn't fire all their requests in
  /// the same short window.
  final bool active;

  final SignalsSectionController? controller;

  /// A history link must never show a different company's figures, even
  /// while refreshing. Filter for display only, after access checks.
  final String? onlySignalKey;
  final VoidCallback? onOpenReports;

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

DateTime? _localSignalDate(String? value) =>
    value == null || value.isEmpty ? null : DateTime.tryParse(value)?.toLocal();

DateTime? _revisionDate(Signal signal) => _localSignalDate(signal.revisedAt);

final _revisionTimePattern = RegExp(r'[Tt ]\d{2}:?\d{2}');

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

  // Keep the last successful check with the pick, including a pick opened
  // directly from an alert. A disk preview is still waiting for its request.
  Widget? _savedNotice(int index) => _status == RecommendationStatus.saved
      ? SavedCopyNotice(
          // Every saved pick has a Retry action, but they share one request.
          announce: index == 0,
          checking: _retrying,
          checkedAt: _result?.checkedAt,
          onRetry: _load,
        )
      : null;

  final _anchors = <int, GlobalKey>{};
  GlobalKey _anchor(int index) => _anchors.putIfAbsent(index, () => GlobalKey());
  int _focusRequest = 0;

  Future<bool> _focusSignal(String id) async {
    final request = ++_focusRequest;
    // Also handle a focus request made at the end of the current frame.
    WidgetsBinding.instance.ensureVisualUpdate();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !widget.active || id.isEmpty) return false;
    final scroll = Scrollable.maybeOf(context)?.position;
    final duration = MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled ? Duration.zero : AppMotion.pageTransition;
    final signals = _visible?.value;
    if (signals == null || scroll == null || !scroll.hasContentDimensions) {
      return false;
    }
    final index = signals.indexWhere((s) => s.seenKey == id || s.id == id);
    if (index < 0) return false;
    // Rows vary with the company's rationale and text size. Advance one
    // viewport at a time so a lazy sliver can build the actual target before
    // aligning it. Recheck the feed and access after each layout.
    while (request == _focusRequest && identical(signals, _visible?.value)) {
      if (!mounted || !widget.active) return false;
      final target = _anchor(index).currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0,
          duration: duration,
          curve: AppMotion.ease,
        );
        return mounted && widget.active && identical(signals, _visible?.value);
      }
      if (scroll.viewportDimension <= 0 || scroll.isScrollingNotifier.value) {
        return false;
      }
      final earlier = _anchors.entries.any(
        (item) => item.key > index && item.value.currentContext != null,
      );
      final step = earlier ? -scroll.viewportDimension : scroll.viewportDimension;
      final destination = (scroll.pixels + step)
          .clamp(scroll.minScrollExtent, scroll.maxScrollExtent)
          .toDouble();
      if (destination == scroll.pixels) return false;
      scroll.jumpTo(destination);
      await WidgetsBinding.instance.endOfFrame;
    }
    return false;
  }

  // A second board (for example, a history link) can supersede this
  // board's cache request. Only the latest read can survive a quick detour.
  static int _latestRead = 0;
  ({
    int id,
    String? uid,
    int publication,
    int opens,
    MarketDataService source,
  })? _reading;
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
    // A read made before verification changed cannot cover a return to Home.
    _reading = null;
    if (ApiService.verificationRequired.value) {
      if (_visible?.stale == true) {
        _fallback?.cancel();
        setState(() {
          _preview = null;
          if (_result != null) _result = _verificationFailure;
        });
      }
      return;
    }
    // Returning to this tab or resuming the app already fetches the board.
    if (widget.active && !_background &&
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
      _reading = null;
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
      final pending = _reading;
      if (pending != null &&
          pending.id == _latestRead &&
          pending.uid == AuthService.instance.currentUser?.uid &&
          pending.publication == PushService.instance.recommendationChanges.value &&
          pending.opens == PushService.instance.openSignalsRequests.value &&
          identical(pending.source, widget.marketData) &&
          oldWidget.onlySignalKey == widget.onlySignalKey) {
        return;
      }
      _load();
    }
  }

  Future<void> _load() {
    // A publication or manual refresh can postdate an in-flight snapshot.
    // Fetch immediately and let only the newest reply update the board.
    _fallback?.cancel();
    final request = ++_request;
    _reading = (
      id: ++_latestRead,
      uid: AuthService.instance.currentUser?.uid,
      publication: PushService.instance.recommendationChanges.value,
      opens: PushService.instance.openSignalsRequests.value,
      source: widget.marketData,
    );
    return _fetch(request).whenComplete(() {
      if (!mounted || request != _request) return;
      _reading = null;
      // Recovery for a missed push, disabled alerts, or a silent withdrawal.
      // Start the timer only after the current read finishes.
      if (widget.active && !_background && _result?.failure?.statusCode != 403) {
        _fallback = Timer(const Duration(minutes: 1), () {
          if (mounted && widget.active && !_background) unawaited(_load());
        });
      }
    });
  }

  static const _verificationFailure =
      DataResult<List<Signal>>.failed(DataFailure.api(statusCode: 403));

  bool get _canRetainCopy => !ApiService.verificationRequired.value &&
      AuthService.instance.currentUser?.emailVerified != false;

  Future<void> _fetch(int request) async {
    if (!_retrying && (_result?.stale == true || _result?.isFailed == true ||
        _result?.isEmpty == true || _result?.value?.isEmpty == true)) {
      setState(() => _retrying = true);
    }
    void preview(DataResult<List<Signal>> saved) {
      if (!mounted || request != _request || _visible != null) return;
      if (!_canRetainCopy || saved.value?.isNotEmpty != true) return;
      setState(() {
        _preview = saved;
        _hasShownRecommendations = true;
      });
    }

    // A saved copy that arrived before mount can populate the first build.
    final opening = request == 1 ? widget.controller?.opening?.take(preview) : null;
    final incoming = await (opening ??
        (_visible != null
            ? widget.marketData
            : widget.marketData.withPreview<List<Signal>>(preview)).getSignals());
    if (!mounted || request != _request) return;
    _reading = null;
    final initial = _result == null;
    // Verification may have changed while a preview was on screen. A
    // transient network error must not bring that copy back.
    var result = incoming;
    if (_canRetainCopy) {
      result = incoming.keepingLastGood(_visible);
    } else if (incoming.stale ||
        (incoming.isFailed && ApiService.verificationRequired.value)) {
      result = _verificationFailure;
    }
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
        stock: NotificationCopy.stockLabel(signal.symbol, signal.name),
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
    final all = _visible?.value ?? const <Signal>[];
    final key = widget.onlySignalKey;
    final signals = key == null
        ? all
        : all.where((s) => s.seenKey == key).take(1).toList();
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (key == null)
          RecommendationHeading(guide: signals.isNotEmpty)
        else if (signals.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpace.s8),
            child: CardLessonLink.recommendation(),
          ),
        ..._board(columns, signals),
      ],
    );
    if (wrap == null) return heading;

    return SliverMainAxisGroup(slivers: [
      SliverToBoxAdapter(child: wrap(heading)),
      if (signals.isNotEmpty)
        SliverList.builder(
          itemCount: signals.length,
          itemBuilder: (_, index) => wrap(Padding(
            key: _anchor(index),
            padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpace.cardGap),
            child: _SignalList.card(
              signals[index],
              index,
              status: _status,
              savedNotice: _savedNotice(index),
              animate: _animateFirstList,
            ),
          )),
        ),
    ]);
  }

  List<Widget> _board(int columns, List<Signal> signals) {
    final result = _visible;
    if (result == null) return const [RecommendationsSkeleton()];
    if (result.failure?.statusCode == 403) {
      final email = ApiService.verificationRequired.value;
      return [
        StatePanel.failed(
          primaryAction: true,
          headline: email ? 'Verify your email' : 'Couldn’t verify access',
          message: email
              ? 'Open the link in your email to see recommendations.'
              : 'Use the latest version of Investee and try again.',
          onRetry: _load,
          retrying: _retrying,
        ),
      ];
    }
    if (signals.isEmpty && widget.onlySignalKey != null && !result.isFailed) {
      if (_status == RecommendationStatus.preview) {
        return const [RecommendationsSkeleton()];
      }
      if (!result.stale) {
        return [
          StatePanel.empty(
            primaryAction: true,
            headline: 'This pick is no longer active',
            message: 'The latest recommendations no longer include this pick. '
                'You can check weekly reports for published results.',
            pullToRefreshHint: false,
            action: StateAction.viewReports,
            onRetry: widget.onOpenReports,
          ),
        ];
      }
    }
    if (result.isFailed || (signals.isEmpty && result.stale)) {
      return [
        StatePanel.failed(
          primaryAction: true,
          headline: 'Couldn’t load recommendations',
          message: 'Check your connection and pull down to try again.',
          onRetry: _load,
          retrying: _retrying,
        ),
      ];
    }

    if (signals.isEmpty) {
      return [
        AyreCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.tokens.accentSoft,
                    borderRadius: AppShape.field,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.sm),
                    child: AyreIcon(AyreGlyph.history, color: context.tokens.accentInk),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s13),
              const _EmptyRecommendations(),
              const SizedBox(height: AppSpace.s13),
              if (widget.onOpenReports != null)
                AyreButton(
                  label: 'View weekly reports',
                  glyph: AyreGlyph.report,
                  onPressed: widget.onOpenReports,
                ),
              TextButton.icon(
                onPressed: _retrying ? null : _load,
                icon: const AyreIcon(AyreGlyph.refresh, size: 18),
                label: AyreActionContent(busy: _retrying, child: const Text('Refresh')),
              ),
            ],
          ),
        ),
      ];
    }

    // The backend returns every published signal in one neutral order, so
    // Flutter shows them all the same way and doesn't re-rank anything.
    return [
      if (widget.onlySignalKey == null) const FirstUseTip.home(),
      if (widget.sliverWrap == null)
        _SignalList(
          key: const ValueKey('recommendation-list'),
          anchor: _anchor,
          columns: columns,
          signals: signals,
          status: _status,
          savedNotice: _savedNotice,
          animate: _animateFirstList,
        ),
    ];
  }
}
