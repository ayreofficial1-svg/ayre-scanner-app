import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../services/app_lifecycle.dart';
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
import 'recommendation_theme.dart';
import 'responsive.dart';
import 'state_views.dart';

/// Lets a host reload a [SignalsSection] (pull-to-refresh, retry) without
/// owning its data. Attached by the section's state; every call is a no-op
/// while nothing is attached (before mount, after dispose).
class SignalsSectionController {
  _SignalsSectionState? _state;

  /// Reloads the signals. [silent] is kept for source compatibility; the
  /// section no longer fires a completion haptic (A5).
  Future<void> reload({bool silent = false}) async {
    await _state?._load(initial: silent);
  }
}

/// The signal board as a self-contained, scroll-agnostic section (Spec §13.2).
///
/// One view of every analyst-published stock pick the backend has published.
/// Each card shows the analyst's entry and target ranges, stop loss and
/// rationale. All picks sit under a single "Recommendations" heading and use
/// the same card, so no stock outranks another: there is no featured pick and no
/// "also on watch" tier, and there are deliberately no filters or per-card
/// Bullish/Bearish tags — an admin pick has no long/short direction of its own.
/// Order is exactly what `GET /api/signals` returns.
///
/// This widget **owns** the signals fetch, `keepingLastGood`, the
/// [SeenSignalsStore] diff and the [NotificationLog] write. It draws a plain
/// Column — no scrolling, refresh indicator or page title; the host supplies
/// those.
class SignalsSection extends StatefulWidget {
  const SignalsSection({
    super.key,
    required this.marketData,
    this.active = true,
    this.controller,
    this.forceColumns,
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

  @override
  State<SignalsSection> createState() => _SignalsSectionState();
}

class _SignalsSectionState extends State<SignalsSection> {
  DataResult<List<Signal>>? _result;
  int _request = 0;
  bool _loading = true;
  bool _lastLoadFailed = false;
  bool _hasShownRecommendations = false;
  bool _animateFirstList = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    if (widget.active) _load(initial: true);
    AppLifecycleService.instance.addListener(_onAppResumed);
  }

  /// Fired once, shortly after the app returns to the foreground. Reloads
  /// silently if the app was away long enough for the board to be out of date.
  void _onAppResumed() {
    if (!mounted || !widget.active || _result == null) return;
    if (AppLifecycleService.instance.lastAway < const Duration(seconds: 30)) {
      return;
    }
    _load(initial: true);
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    AppLifecycleService.instance.removeListener(_onAppResumed);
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
      _load(initial: true);
    }
  }

  Future<void> _load({bool initial = false}) async {
    final request = ++_request;
    final incoming = await widget.marketData.getSignals();
    if (!mounted || request != _request) return;
    final result = incoming.keepingLastGood(_result);
    setState(() {
      _result = result;
      _lastLoadFailed = incoming.isFailed;
      _loading = false;
      final hasRecommendations = result.value?.isNotEmpty == true;
      _animateFirstList =
          hasRecommendations &&
          !_hasShownRecommendations &&
          !result.stale &&
          !incoming.isFailed;
      _hasShownRecommendations = _hasShownRecommendations || hasRecommendations;
    });
    // A5: no completion haptic after a refresh.

    // A successful empty board establishes a baseline too. Never record a
    // saved copy as newly published or send internal IDs to the UI.
    if (incoming.stale || incoming.isFailed) return;
    final byKey = {
      for (final signal in incoming.value ?? const <Signal>[])
        signal.seenKey: signal,
    };
    final fresh = await SeenSignalsStore.diffAndRecord(byKey.keys);
    if (!mounted || request != _request || fresh.isEmpty) return;
    final newPick = fresh.length == 1 ? byKey[fresh.first] : null;
    final name = newPick?.name?.trim();
    final single = newPick == null
        ? null
        : NotificationCopy.signal(
            stock: name == null || name.isEmpty ? newPick.symbol : name,
            potentialReturnPct: newPick.potentialReturnPct,
          );
    await NotificationLog.instance.add(
      Notice(
        kind: NoticeKind.signal,
        signalKey: newPick?.seenKey,
        title: single?.title ?? '${fresh.length} new recommendations',
        body:
            single?.body ??
            '${fresh.take(4).map((key) => byKey[key]!.symbol).join(', ')}'
                '${fresh.length > 4 ? ', and more' : ''}',
        at: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = widget.forceColumns ?? AppBreakpoints.columns(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RecommendationHeading(withInfo: true),
        ..._board(columns),
      ],
    );
  }

  List<Widget> _board(int columns) {
    if (_loading) {
      return [
        Semantics(
          label: 'Loading recommendations',
          liveRegion: true,
          child: const _SignalsSkeleton(),
        ),
      ];
    }

    final result = _result!;
    final signals = result.value ?? const <Signal>[];
    final current = !result.stale && !_lastLoadFailed;
    if (result.isFailed || (signals.isEmpty && !current)) {
      return [
        StatePanel.failed(
          headline: "The scanner couldn't refresh",
          message: 'Try again to load the latest published recommendations.',
          onRetry: _load,
        ),
      ];
    }

    if (signals.isEmpty) {
      return const [_CaughtUp()];
    }

    // The backend returns every published signal in one neutral order, so
    // Flutter shows them all the same way and doesn't re-rank anything.
    return [
      if (!current) ...[
        Semantics(
          liveRegion: true,
          child: Text(
            'Showing saved recommendations. Pull down to refresh.',
            style: AppTypo.hint(context.tokens),
          ),
        ),
        const SizedBox(height: AppSpace.s13),
      ],
      _SignalList(
        key: const ValueKey('recommendation-list'),
        columns: columns,
        signals: signals,
        current: current,
        animate: _animateFirstList,
      ),
    ];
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
    required this.current,
    required this.animate,
  });

  final int columns;
  final List<Signal> signals;
  final bool current;
  final bool animate;

  Widget _card(int index) {
    final signal = signals[index];
    return Entrance(
      key: ValueKey((signal.seenKey, signal.addedOn)),
      index: index,
      animate: animate,
      child: RecommendationCard(signal: signal, current: current),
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

/// Live recommendations and the fictional walkthrough share the card shell.
/// Only the walkthrough supplies a marker for the interactive callouts.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    this.marker,
    required this.signal,
    required this.current,
  });

  final RecommendationMarker? marker;
  final Signal signal;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = signal.name?.trim();
    final symbolStyle = AppTypo.cardTitle(t);
    final range = _RecommendationRange.fromSignal(signal);
    const logoSize = AppSpace.s34;
    // Keep the Learn example's numbered controls and single-price arithmetic
    // separate. Home only receives the published bounds and the stop loss.
    final hasEntry = signal.entryRange != null || signal.entry?.isFinite == true;
    final hasExit = signal.exitRange != null || signal.exitPrice?.isFinite == true;
    final stop = signal.stop?.isFinite == true ? signal.stop : null;

    final identity = Row(
      children: [
        AyreInstrumentTile(
          symbol: signal.symbol,
          name: signal.name,
          size: logoSize,
        ),
        const SizedBox(width: AppSpace.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(signal.symbol, style: symbolStyle),
              if (name != null &&
                  name.isNotEmpty &&
                  name.toUpperCase() != signal.symbol.toUpperCase())
                Text(name, style: AppTypo.hint(t)),
            ],
          ),
        ),
      ],
    );
    const active = AyreChip(label: 'Active', tone: ChipTone.success, dot: true);

    Widget mark(RecommendationField part, Widget child) =>
        marker?.call(part, child) ?? child;

    final fields = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          mark(RecommendationField.identity, LayoutBuilder(
            builder: (context, constraints) {
              if (!current) return identity;
              final tickerWidth =
                  logoSize +
                  AppSpace.s8 +
                  singleLineTextWidth(context, signal.symbol, symbolStyle);
              final badgeWidth = active.singleLineWidth(context);
              if (constraints.maxWidth <
                  tickerWidth + AppSpace.s8 + badgeWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    identity,
                    const SizedBox(height: AppSpace.s8),
                    active,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: identity),
                  const SizedBox(width: AppSpace.s8),
                  SizedBox(width: badgeWidth, child: active),
                ],
              );
            },
          )),
          if (hasEntry || hasExit || stop != null) ...[
            const SizedBox(height: AppSpace.md),
            if (marker case final markField?)
              _WalkthroughLevels(
                signal: signal,
                range: range,
                marker: markField,
              )
            else
              RecommendationLevels(
                entry: signal.entryRange,
                exit: signal.exitRange,
                showRanges: hasEntry || hasExit,
                stop: stop,
              ),
          ],
          if (signal.rationale.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.s13),
            mark(
              RecommendationField.rationale,
              Text(
                signal.rationale,
                style: AppTypo.body(
                  t,
                  color: RecommendationTheme.isNight(context)
                      ? RecommendationInk.nightBody
                      : null,
                ),
              ),
            ),
          ],
        ],
    );

    // Keep the disclosure and info button separate from the card summary.
    return AyreCard(
      padding: const EdgeInsets.all(AppSpace.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (marker == null) MergeSemantics(child: fields) else fields,
          if (range != null) ...[
            const SizedBox(height: AppSpace.md),
            mark(
              RecommendationField.riskReward,
              RecommendationRiskReward(
                rewardRatio: range.rewardRatio,
                interactive: marker == null,
                animateDial: current && marker == null,
              ),
            ),
          ],
          if (marker == null) ...[
            const SizedBox(height: AppSpace.xs),
            const CardLessonLink.recommendation(),
          ],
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
    this.price, {
    this.change,
  });

  final RecommendationField field;
  final String label;
  final AyreGlyph icon;
  final Color tone;
  final String price;
  final double? change;
}

class _WalkthroughLevels extends StatelessWidget {
  const _WalkthroughLevels({
    required this.signal,
    required this.range,
    required this.marker,
  });

  final Signal signal;
  final _RecommendationRange? range;
  final RecommendationMarker marker;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final prices = <_Level>[
      if (signal.entry case final entry? when entry.isFinite)
        _Level(
          RecommendationField.entry,
          'Entry price',
          AyreGlyph.entry,
          t.textPrimary,
          '₹${formatPrice(entry)}',
        ),
      if (signal.stop case final stop? when stop.isFinite)
        _Level(
          RecommendationField.stop,
          'Stop',
          AyreGlyph.shield,
          t.negativeText,
          '₹${formatPrice(stop, decimals: stop % 1 == 0 ? 0 : 2)}',
          change: range?.stopPct,
        ),
      if (signal.exitPrice case final exit? when exit.isFinite)
        _Level(
          RecommendationField.target,
          'Target',
          AyreGlyph.target,
          t.positiveText,
          '₹${formatPrice(exit)}',
          change: range?.exitPct,
        ),
    ];
    final labelStyle = AppTypo.hint(t).copyWith(fontWeight: FontWeight.w700);
    final priceStyle = AppTypo.value(t, fontSize: 16);
    const iconSize = 18.0;
    const leading = iconSize + AppSpace.xs;

    return InkPanel(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s13),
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
            return leading + labelWidth + AppSpace.sm + valueWidth <=
                constraints.maxWidth;
          });

          Widget row(_Level level) {
            final label = Text(level.label, style: labelStyle);
            final value = Column(
              crossAxisAlignment: inline
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Text(level.price, style: priceStyle),
                if (level.change case final change?)
                  Text(
                    formatDelta(change),
                    style: AppTypo.value(t, fontSize: 12, color: level.tone),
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
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Row(
                crossAxisAlignment: inline
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  AyreIcon(level.icon, size: iconSize, color: level.tone),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(child: details),
                ],
              ),
            );
            return marker(level.field, content);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < prices.length; i++) ...[
                if (i > 0) const HairlineDivider(indent: leading),
                row(prices[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CaughtUp extends StatelessWidget {
  const _CaughtUp();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.positiveSoft,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 55,
                child: Center(
                  child: AyreIcon(
                    AyreGlyph.check,
                    size: 25,
                    color: t.positiveText,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s13),
            Text(
              'You’re all caught up',
              style: AppTypo.sectionHeading(t),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 3),
            Text(
              'New ideas appear here as soon as they’re published.',
              style: AppTypo.hint(t),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Mirrors the uniform card list, so nothing jumps when data lands.
class _SignalsSkeleton extends StatelessWidget {
  const _SignalsSkeleton();

  static const _card = AyreCard(
    padding: EdgeInsets.all(AppSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBlock(width: 160, height: 24),
        SizedBox(height: AppSpace.xs),
        SkeletonBlock(height: 12),
        SizedBox(height: AppSpace.xxs),
        SkeletonBlock(width: 220, height: 12),
        SizedBox(height: AppSpace.md),
        SkeletonBlock(height: 48, radius: AppRadius.inset),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card,
        SizedBox(height: AppSpace.cardGap),
        _card,
        SizedBox(height: AppSpace.cardGap),
        _card,
      ],
    );
  }
}
