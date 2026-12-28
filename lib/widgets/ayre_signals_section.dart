import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../services/api_service.dart';
import '../services/app_lifecycle.dart';
import '../services/auth_service.dart';
import '../services/market_data_service.dart';
import '../services/market_models.dart';
import '../services/notification_copy.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'ayre_instrument_tile.dart';
import 'figure.dart';
import 'recommendation_heading.dart';
import 'recommendation_levels.dart';
import 'recommendation_style.dart';
import 'responsive.dart';
import 'state_views.dart';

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

class _SignalsSectionState extends State<SignalsSection> {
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
  bool _retrying = false;
  bool _hasShownRecommendations = false;
  bool _animateFirstList = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    if (widget.active) _load();
    AppLifecycleService.instance.addListener(_onAppResumed);
    ApiService.verificationRequired.addListener(_onVerification);
  }

  void _onVerification() {
    if (!ApiService.verificationRequired.value &&
        AuthService.instance.currentUser?.emailVerified == true &&
        _result?.failure?.statusCode == 403) {
      _load();
    }
  }

  /// Fired once, shortly after the app returns to the foreground. Reloads
  /// silently if the app was away long enough for the board to be out of date.
  void _onAppResumed() {
    if (!mounted || !widget.active || _visible == null) return;
    if (AppLifecycleService.instance.lastAway < const Duration(seconds: 30)) {
      return;
    }
    _load();
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    AppLifecycleService.instance.removeListener(_onAppResumed);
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
    if (!oldWidget.active && widget.active && _request == 0) {
      _load();
    }
  }

  Future<void> _load() async {
    final request = ++_request;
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

class _SavedNotice extends StatelessWidget {
  const _SavedNotice({required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AyreCard(
      radius: AppRadius.control,
      color: t.neutralSoft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s13,
        vertical: AppSpace.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                onRetry == null
                    ? 'Saved copy · checking for updates…'
                    : 'Saved copy · couldn’t check for updates.',
                style: AppTypo.hint(t, color: t.neutralText),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size.square(AppSpace.minTarget),
              foregroundColor: t.neutralText,
            ),
            child: AyreActionContent(
              busy: onRetry == null,
              child: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every published signal, one identical card each. Single column below
/// [AppBreakpoints.twoColumn]; a multi-column grid at or above it — the same
/// column-count pattern `learn_tab.dart` applies to its course list.
class _SignalList extends StatelessWidget {
  const _SignalList({
    super.key,
    required this.columns,
    required this.signals,
    required this.status,
    required this.animate,
  });

  final int columns;
  final List<Signal> signals;
  final RecommendationStatus status;
  final bool animate;

  Widget _card(int index) =>
      card(signals[index], index, status: status, animate: animate);

  static Widget card(Signal signal, int index, {
    required RecommendationStatus status,
    required bool animate,
  }) {
    return Entrance(
      key: ValueKey((signal.seenKey, signal.addedOn)),
      index: index,
      animate: animate && index < 3,
      child: RecommendationCard(signal: signal, status: status),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < signals.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.cardGap),
            _card(i),
          ],
        ],
      );
    }

    // Cards carry variable content (rationale, levels), so rows size to their
    // tallest card instead of using a fixed aspect ratio.
    final rows = <Widget>[];
    for (var start = 0; start < signals.length; start += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.cardGap));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < columns; i++) ...[
              if (i > 0) const SizedBox(width: AppSpace.cardGap),
              Expanded(
                child: start + i < signals.length
                    ? _card(start + i)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

enum RecommendationField { identity, stop, entry, target, rationale, riskReward }

typedef RecommendationMarker = Widget Function(RecommendationField, Widget);

/// The same identity and price fields power live cards, Learn's interactive
/// walkthrough and the plan preview. Only real recommendations
/// receive publication metadata and current-status badges.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    this.marker,
    required this.signal,
    required this.status,
  }) : sample = false,
       showReason = true,
       reveal = null;

  const RecommendationCard.sample({
    super.key,
    required this.signal,
    this.reveal,
    this.showReason = false,
    bool publishedLayout = false,
  }) : sample = true,
       status = RecommendationStatus.preview,
       marker = publishedLayout ? null : _sampleMarker;

  static Widget _sampleMarker(RecommendationField field, Widget child) => child;

  final RecommendationMarker? marker;
  final Signal signal;
  final RecommendationStatus status;
  final bool sample;
  final bool showReason;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final name = signal.name?.trim();
    final symbolStyle = marker == null
        ? AppTypo.cardTitle(t).copyWith(fontSize: 18)
        : AppTypo.cardTitle(t);
    final secondaryStyle = AppTypo.body(t, color: t.foregroundMuted);
    final nameScaler = AppTextScaler.figuresOf(context);
    final range = _RecommendationRange.fromSignal(signal);
    final logoSize = marker == null ? AppSpace.minTarget : AppSpace.s34;
    final logoGap = marker == null ? AppSpace.sm : AppSpace.s8;
    final RecommendationPrices? calculation = range == null
        ? null
        : (entry: signal.entry!, target: signal.exitPrice!, stop: signal.stop!);
    final published = DateTime.tryParse(signal.addedOn ?? '')?.toLocal();
    final revised = _revisionDate(signal);
    // Older records can have a revision date without a time. In particular,
    // don't infer midnight just because DateTime.tryParse supplies it.
    final changed = revised != null;
    final revisionHasTime = RegExp(r'[Tt ]\d{2}:?\d{2}')
        .hasMatch(signal.revisedAt ?? '');
    final today = DateUtils.isSameDay(published, DateTime.now());
    final animation = MediaQuery.disableAnimationsOf(context) ? null : reveal;
    // Only the marked walkthrough replaces the standard risk panel with a bar.
    final walkthroughSample = sample && marker != null;
    ({Widget child, double width}) chip(AyreChip view) =>
        (child: view, width: view.singleLineWidth(context));
    final ({Widget child, double width})? badge;
    if (marker != null) {
      badge = chip(const AyreChip(label: 'Sample', tone: ChipTone.neutral));
    } else if (!sample && status != RecommendationStatus.current) {
      badge = chip(const AyreChip(label: 'Saved', tone: ChipTone.neutral));
    } else if (sample || changed) {
      final label = sample ? 'Sample' : 'Revised';
      const padding = EdgeInsets.symmetric(horizontal: 11, vertical: 6);
      final style = AppTypo.bodyStrong(t).copyWith(fontSize: 13);
      badge = (
        width: singleLineTextWidth(context, label, style) + padding.horizontal,
        child: Container(
          padding: padding,
          decoration: ShapeDecoration(
            color: t.accentSoft,
            shape: const StadiumBorder(),
          ),
          child: AyreText(label, style: style),
        ),
      );
    } else if (today) {
      badge = chip(const AyreChip(label: 'New', tone: ChipTone.badge));
    } else {
      badge = null;
    }

    final identity = Row(
      children: [
        AyreInstrumentTile(
          symbol: signal.symbol,
          name: signal.name,
          size: logoSize,
        ),
        SizedBox(width: logoGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(signal.symbol, style: symbolStyle, textScaler: nameScaler),
              if (name != null &&
                  name.isNotEmpty &&
                  name.toUpperCase() != signal.symbol.toUpperCase())
                Text(
                  name,
                  style: marker == null ? secondaryStyle : AppTypo.body(t),
                  textScaler: nameScaler,
                ),
            ],
          ),
        ),
      ],
    );

    Widget mark(RecommendationField part, Widget child) =>
        marker?.call(part, child) ?? child;

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        mark(
          RecommendationField.identity,
          LayoutBuilder(
            builder: (context, constraints) {
              if (badge == null) return identity;
              final tickerWidth = logoSize +
                  logoGap +
                  singleLineTextWidth(
                    context,
                    signal.symbol,
                    symbolStyle,
                    textScaler: nameScaler,
                  );
              final badgeWidth = badge.width;
              if (constraints.maxWidth <
                  tickerWidth + AppSpace.s8 + badgeWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    identity,
                    const SizedBox(height: AppSpace.s8),
                    badge.child,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: identity),
                  const SizedBox(width: AppSpace.s8),
                  SizedBox(width: badgeWidth, child: badge.child),
                ],
              );
            },
          ),
        ),
        if (!sample && (published != null || changed)) ...[
          const SizedBox(height: AppSpace.md),
          if (published != null)
            AyreText(
              'Published ${formatDisplayDate(published)}',
              style: secondaryStyle,
            ),
          if (revised != null)
            AyreText(
              'Revised ${formatDisplayDate(revised)}'
              '${revisionHasTime ? ' · ${_revisionTime(revised)}' : ''}',
              style: secondaryStyle,
            ),
        ],
        if (showReason &&
            marker == null &&
            signal.rationale.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          Text(
            'Why this stock?',
            style: AppTypo.bodyStrong(t).copyWith(fontSize: 16),
          ),
          const SizedBox(height: AppSpace.xxs),
          _Rationale(
            key: ValueKey(signal.rationale),
            text: signal.rationale,
            expandable: true,
          ),
        ],
        SizedBox(height: walkthroughSample ? AppSpace.s8 : AppSpace.lg),
        if (marker case final markField?)
          _WalkthroughLevels(
            signal: signal,
            range: range,
            marker: markField,
            compact: sample,
            reveal: animation,
          )
        else
          RecommendationLevels(signal: signal),
      ],
    );

    final card = AyreCard(
      color: palette.cardFill,
      borderColor: palette.cardBorder,
      padding: EdgeInsets.symmetric(
        horizontal: walkthroughSample ? AppSpace.s13 : AppSpace.gutterOf(context),
        vertical: walkthroughSample ? AppSpace.s13 : AppSpace.cardPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          fields,
          if (range != null && walkthroughSample)
            _SampleRangeBar(
              signal: signal,
              ratio: range.rewardRatio,
              reveal: animation,
            ),
          if (marker != null &&
              showReason &&
              signal.rationale.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.s13),
            mark(
              RecommendationField.rationale,
              _Rationale(
                key: ValueKey(signal.rationale),
                text: signal.rationale,
                expandable: false,
              ),
            ),
          ],
          if (range != null && !walkthroughSample) ...[
            const SizedBox(height: AppSpace.s13),
            mark(
              RecommendationField.riskReward,
              RecommendationRiskReward(
                rewardRatio: range.rewardRatio,
                prices: calculation,
                interactive: marker == null,
                animateDial: status == RecommendationStatus.current && marker == null,
              ),
            ),
          ],
        ],
      ),
    );
    if (!sample && marker == null) return card;
    return Semantics(
      container: true,
      label: 'Sample, not a real recommendation',
      child: card,
    );
  }
}

class _Rationale extends StatefulWidget {
  const _Rationale({
    super.key,
    required this.text,
    required this.expandable,
  });

  final String text;
  final bool expandable;

  @override
  State<_Rationale> createState() => _RationaleState();
}

class _RationaleState extends State<_Rationale> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = AppTypo.reading(t);
    if (!widget.expandable) return AyreText(widget.text, style: style);
    return LayoutBuilder(
      builder: (context, constraints) {
        const lines = 5;
        final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
        final run = AyreText.layout(
          widget.text,
          MediaQuery.boldTextOf(context)
              ? effectiveStyle.copyWith(fontWeight: FontWeight.bold)
              : effectiveStyle,
          MediaQuery.textScalerOf(context),
        );
        final painter = TextPainter(
          text: run.span,
          maxLines: lines,
          textDirection: Directionality.of(context),
          textScaler: run.scaler,
          locale: Localizations.maybeLocaleOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        final text = AyreText(
          widget.text,
          style: style,
          maxLines: _expanded ? null : lines,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        );
        if (!overflows) return text;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppMotion.resize(
              context,
              alignment: AlignmentDirectional.topStart,
              duration: AppMotion.expand,
              curve: AppMotion.easeInOut,
              child: text,
            ),
            Semantics(
              expanded: _expanded,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: t.link,
                  minimumSize: const Size.square(AppSpace.minTarget),
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? 'Read less' : 'Read more',
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// First three beats reveal the rows, then the bar draws over rangeDraw.
final _rowStagger = AppMotion.entranceStagger.inMilliseconds;
final _revealMs = 3 * _rowStagger + AppMotion.rangeDraw.inMilliseconds;

class _SampleRangeBar extends StatelessWidget {
  const _SampleRangeBar({
    required this.signal,
    required this.ratio,
    this.reveal,
  });

  final Signal signal;
  final double ratio;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = RecommendationRiskReward.ratioLabel(ratio);
    final riskShare = (1000 / (1 + ratio)).round().clamp(1, 999).toInt();
    final draw = reveal?.drive(CurveTween(
      curve: Interval(3 * _rowStagger / _revealMs, 1, curve: AppMotion.ease),
    ));
    // Paint one pixel inside each segment to keep the split at its actual
    // position, even when the two colours look identical in grayscale.
    Widget segment(Color color, {required bool first}) {
      if (!t.isDark) return ColoredBox(color: color);
      final edge = BorderSide(color: t.surface);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          border: first ? BorderDirectional(end: edge) : BorderDirectional(start: edge),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(
            'Risk to potential gain · $label',
            style: AppTypo.bodyStrong(t),
          ),
          const SizedBox(height: AppSpace.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: ColoredBox(
              color: t.surfaceSunken,
              child: SizedBox(
                height: AppSpace.s8,
                child: AnimatedBuilder(
                  animation: draw ?? kAlwaysCompleteAnimation,
                  builder: (context, child) => Transform.scale(
                    alignment: AlignmentDirectional.centerStart.resolve(
                      Directionality.of(context),
                    ),
                    scaleX: draw?.value ?? 1,
                    child: child,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: riskShare,
                        child: segment(t.negative, first: true),
                      ),
                      Expanded(
                        flex: 1000 - riskShare,
                        child: segment(t.positive, first: false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          // Only the fictional plan example uses the straight price line.
          // The published recommendation keeps its expandable dial.
          LayoutBuilder(
            builder: (context, constraints) {
              final style = AppTypo.meta(t, color: t.textPrimary);
              final labels = [
                'Stop ${recommendationPrice(signal.stop!)}',
                'Entry ${recommendationPrice(signal.entry!)}',
                'Target ${recommendationPrice(signal.exitPrice!)}',
              ];
              final widths = [
                for (final text in labels)
                  singleLineTextWidth(context, text, style),
              ];
              final split = constraints.maxWidth * riskShare / 1000;
              final before = split - widths[1] / 2 - widths[0];
              final after =
                  constraints.maxWidth - split - widths[1] / 2 - widths[2];
              if (before < AppSpace.xs || after < AppSpace.xs) {
                return Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.xxs,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    for (final label in labels) AyreText(label, style: style),
                  ],
                );
              }
              return Row(
                children: [
                  AyreText(labels[0], style: style),
                  SizedBox(width: before),
                  AyreText(labels[1], style: style),
                  const Spacer(),
                  AyreText(labels[2], style: style),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpace.s8),
          Text(
            'The line compares price distances. It doesn’t show the chance of success.',
            style: AppTypo.hint(t),
          ),
        ],
      ),
    );
  }
}

/// Relative price distances for a positive, ordered long setup.
class _RecommendationRange {
  const _RecommendationRange({
    required this.stopPct,
    required this.exitPct,
    required this.rewardRatio,
  });

  final double stopPct;
  final double exitPct;
  final double rewardRatio;

  static _RecommendationRange? fromSignal(Signal signal) {
    final stop = signal.stop;
    final entry = signal.entry;
    final exit = signal.exitPrice;
    if (stop == null ||
        entry == null ||
        exit == null ||
        !stop.isFinite ||
        !entry.isFinite ||
        !exit.isFinite ||
        stop <= 0 ||
        stop >= entry ||
        entry >= exit) {
      return null;
    }

    final risk = (entry - stop).toDouble();
    final reward = (exit - entry).toDouble();
    final stopPct = -risk / entry * 100;
    final exitPct = signal.potentialReturnPct;
    final ratio = reward / risk;
    if (exitPct == null || !ratio.isFinite) return null;
    return _RecommendationRange(
      stopPct: stopPct,
      exitPct: exitPct,
      rewardRatio: ratio,
    );
  }
}

class _Level {
  const _Level(
    this.field,
    this.label,
    this.icon,
    this.tone,
    this.fill,
    this.price, {
    this.change,
  });

  final RecommendationField field;
  final String label;
  final AyreGlyph icon;
  final Color tone;
  final Color fill;
  final String price;
  final double? change;
}

class _WalkthroughLevels extends StatelessWidget {
  const _WalkthroughLevels({
    required this.signal,
    required this.range,
    required this.marker,
    required this.compact,
    this.reveal,
  });

  final Signal signal;
  final _RecommendationRange? range;
  final RecommendationMarker marker;
  final bool compact;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    String quote(num? value, {int minimumDecimals = 0}) =>
        value == null || !value.isFinite || value <= 0
        ? 'Unavailable'
        : recommendationPrice(value, minimumDecimals: minimumDecimals);
    final prices = <_Level>[
      _Level(
        RecommendationField.entry,
        'Entry price',
        AyreGlyph.entry,
        t.textPrimary,
        palette.entryFill,
        quote(signal.entry, minimumDecimals: 2),
      ),
      _Level(
        RecommendationField.target,
        'Target',
        AyreGlyph.target,
        t.positiveText,
        palette.targetFill,
        quote(signal.exitPrice, minimumDecimals: 2),
        change: range?.exitPct,
      ),
      _Level(
        RecommendationField.stop,
        'Stop loss',
        AyreGlyph.shield,
        t.negativeText,
        palette.stopFill,
        quote(signal.stop, minimumDecimals: 2),
        change: range?.stopPct,
      ),
    ];
    final labelStyle = AppTypo.hint(t).copyWith(fontWeight: FontWeight.w700);
    final priceStyle = AppTypo.value(t, fontSize: 20);
    const iconSize = 18.0;
    const leading = iconSize + AppSpace.xs;
    const inset = AppSpace.s13;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.cardFill,
        borderRadius: AppShape.field,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: palette.border),
        borderRadius: AppShape.field,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Switch the whole group together so the labels and prices stay
          // aligned even with long prices or larger accessibility text.
          final inline = prices.every((level) {
            final labelWidth = singleLineTextWidth(
              context,
              level.label,
              labelStyle,
            );
            final valueWidth = singleLineTextWidth(
              context,
              level.price,
              priceStyle,
            );
            final deltaWidth = compact || level.change == null
                ? 0.0
                : singleLineTextWidth(
                    context,
                    formatDelta(level.change!),
                    AppTypo.value(t, fontSize: 13),
                  );
            final width = valueWidth > deltaWidth ? valueWidth : deltaWidth;
            return 2 * inset + leading + labelWidth + AppSpace.sm + width <=
                constraints.maxWidth;
          });

          Widget row(_Level level) {
            final entry = t.isDark && level.field == RecommendationField.entry;
            final label = Text(
              level.label,
              style: entry ? labelStyle.copyWith(color: t.textPrimary) : labelStyle,
            );
            final value = Column(
              crossAxisAlignment: inline
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                AyreText(level.price, style: priceStyle.copyWith(color: level.tone)),
                if (!compact && level.change != null)
                  AyreText(
                    formatDelta(level.change!),
                    style: AppTypo.value(t, fontSize: 13, color: level.tone),
                  ),
              ],
            );
            final details = inline
                ? Row(
                    children: [
                      Expanded(child: label),
                      const SizedBox(width: AppSpace.sm),
                      value,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label,
                      const SizedBox(height: AppSpace.xxs),
                      value,
                    ],
                  );
            final content = Padding(
              padding: EdgeInsets.symmetric(
                vertical: compact ? AppSpace.xs : AppSpace.sm,
              ),
              child: Row(
                crossAxisAlignment: inline
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  AyreIcon(
                    level.icon,
                    size: iconSize,
                    color: entry ? t.positive : level.tone,
                    strokeWidth: entry ? 1.7 : null,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(child: details),
                ],
              ),
            );
            // Keep Learn's selected marker above the fill and inside the rim.
            final markedRow = ColoredBox(
              color: level.fill,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: inset),
                child: marker(level.field, content),
              ),
            );
            final animation = reveal;
            if (animation == null) return markedRow;
            final start = prices.indexOf(level) * _rowStagger;
            return FadeTransition(
              opacity: animation.drive(CurveTween(
                curve: Interval(start / _revealMs, (start + _rowStagger) / _revealMs),
              )),
              child: markedRow,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < prices.length; i++) ...[
                if (i > 0)
                  ColoredBox(
                    color: t.isDark && prices[i].field == RecommendationField.stop
                        ? palette.stopDivider
                        : palette.border,
                    child: const SizedBox(height: 1),
                  ),
                row(prices[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EmptyRecommendations extends StatelessWidget {
  const _EmptyRecommendations();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Column(
          children: [
            Text(
              'No active recommendations right now',
              style: AppTypo.sectionHeading(t),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 3),
            Text(
              'New ones appear here as soon as they are published.',
              style: AppTypo.hint(t),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Reserve the first unlocked pick's header, dates, rationale, price rows
/// and collapsed risk summary.
class RecommendationsSkeleton extends StatelessWidget {
  const RecommendationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final card = AyreCard(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.gutterOf(context),
        vertical: AppSpace.cardPadding,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBlock(
                width: AppSpace.minTarget,
                height: AppSpace.minTarget,
                radius: AppRadius.iconTile,
              ),
              SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBlock(width: 112, height: 18),
                    SizedBox(height: AppSpace.xs),
                    SkeletonBlock(width: 164),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpace.md),
          SkeletonBlock(width: 130),
          SizedBox(height: AppSpace.lg),
          SkeletonBlock(width: 112, height: 16),
          SizedBox(height: AppSpace.xs),
          SkeletonBlock(),
          SizedBox(height: AppSpace.xs),
          SkeletonBlock(width: 184),
          SizedBox(height: AppSpace.lg),
          SkeletonBlock(
            height: RecommendationStyle.levelsHeight,
            radius: AppSpace.md,
          ),
          SizedBox(height: AppSpace.s13),
          SkeletonBlock(height: 64, radius: AppRadius.inset),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CardLessonLink.recommendation(),
        const SizedBox(height: AppSpace.s8),
        SkeletonGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              card,
              const SizedBox(height: AppSpace.cardGap),
              card,
            ],
          ),
        ),
      ],
    );
  }
}
