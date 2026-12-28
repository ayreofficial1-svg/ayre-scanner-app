import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/core/network/fault_injection.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_gauge.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_levels.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

typedef _Result = DataResult<List<Signal>>;

const _saved = [Signal(symbol: 'PAST')];
const _latest = [Signal(symbol: 'LATEST')];
const _seenKey = 'seen_signal_ids_v2';

/// The disk read and the network reply can arrive in either order.
class _Feed extends Fake implements MarketDataService, PreviewSource {
  final controller = SignalsSectionController();
  late void Function(Object) preview;
  late Completer<_Result> pending;

  @override
  MarketDataService previewing(void Function(Object) receive) {
    preview = receive;
    return this;
  }

  @override
  Future<_Result> getSignals() {
    pending = Completer<_Result>();
    return pending.future;
  }
}

Future<_Feed> _mount(WidgetTester tester, {bool sliver = true}) async {
  SharedPreferences.setMockInitialValues({});
  final feed = _Feed();
  final section = SignalsSection(
    marketData: feed,
    controller: feed.controller,
    forceColumns: 1,
    sliverWrap: sliver ? (child) => child : null,
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: sliver
            ? CustomScrollView(slivers: [section])
            : SingleChildScrollView(child: section),
      ),
    ),
  );
  return feed;
}

void main() {
  testWidgets('Home confirms a preview in place without an outage notice', (
    tester,
  ) async {
    final feed = await _mount(tester);
    expect(find.byType(SkeletonGroup), findsOneWidget);
    feed.preview(_saved);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(SkeletonGroup), findsNothing);
    expect(feed.controller.loading, isTrue);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('PAST'), findsOneWidget);
    expect(find.text('SAVED'), findsOneWidget);
    expect(find.textContaining('Saved copy'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    final card = find.byType(RecommendationCard);
    expect(
      tester.widget<RecommendationCard>(card).status,
      RecommendationStatus.preview,
    );
    final original = tester.element(card);
    final position = tester.getTopLeft(card);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(_seenKey), isNull);

    feed.pending.complete(const _Result.ready(_saved));
    await tester.pumpAndSettle();
    expect(feed.controller.loading, isFalse);
    expect(
      tester.widget<RecommendationCard>(card).status,
      RecommendationStatus.current,
    );
    expect(find.text('SAVED'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.element(card), same(original));
    expect(tester.getTopLeft(card), position);
    expect(tester.widget<Entrance>(find.byType(Entrance)).animate, isFalse);
    expect(prefs.getStringList(_seenKey), ['PAST']);
  });

  testWidgets('confirming a revision preserves the card and its open dial', (
    tester,
  ) async {
    const items = [
      Signal(
        symbol: 'LONGSYMBOL',
        name: 'A company name long enough to wrap onto a second line',
        revisedAt: '2026-01-15',
        entry: 100,
        exitPrice: 120,
        stop: 90,
      ),
    ];
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    addTearDown(tester.view.reset);
    final feed = await _mount(tester);
    feed.preview(items);
    await tester.pump();
    final panel = find.byType(RecommendationRiskReward);
    final closedHeight = tester.getSize(panel).height;
    await tester.tap(find.text('Risk'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final expandedSize = tester.getSize(panel);
    expect(expandedSize.height, greaterThan(closedHeight));
    final gauge = find.byType(RecommendationRangeGauge);
    final original = tester.element(gauge);
    final card = find.byType(RecommendationCard);
    final origin = tester.getTopLeft(card);
    // The Revised badge is taller than Saved at this width. Check the
    // dial's placement within the card independently of the badge height.
    Offset inset() => tester.getBottomLeft(card) - tester.getBottomLeft(gauge);
    final originalInset = inset();
    feed.pending.complete(const _Result.ready(items));
    await tester.pumpAndSettle();
    expect(find.text('Revised'), findsOneWidget);
    expect(tester.getSize(panel), expandedSize);
    expect(find.text('₹2.00'), findsOneWidget);
    expect(tester.element(gauge), same(original));
    expect(tester.getTopLeft(card), origin);
    expect(inset(), originalInset);
  });

  testWidgets('a settled fallback identifies saved cards and offers retry', (
    tester,
  ) async {
    final feed = await _mount(tester, sliver: false);
    feed.preview(_saved);
    await tester.pump();
    expect(find.text('SAVED'), findsOneWidget);
    expect(find.textContaining('Saved copy'), findsNothing);
    expect(find.text('Retry'), findsNothing);

    // The persistent service returns a ready but stale result on an outage.
    feed.pending.complete(const _Result.ready(_saved, stale: true));
    await tester.pumpAndSettle();
    expect(find.text('PAST'), findsOneWidget);
    expect(find.text('SAVED'), findsOneWidget);
    expect(
      find.text('Saved copy · couldn’t check for updates.'),
      findsOneWidget,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(_seenKey), isNull);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('PAST'), findsOneWidget);
    expect(find.text('Saved copy · checking for updates…'), findsOneWidget);
    feed.pending.complete(const _Result.ready(_latest));
    await tester.pumpAndSettle();
    expect(find.text('LATEST'), findsOneWidget);
    expect(find.text('PAST'), findsNothing);
    expect(find.text('SAVED'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(prefs.getStringList(_seenKey), ['LATEST']);
  });

  testWidgets('an outage without a saved copy shows a load error', (
    tester,
  ) async {
    final feed = await _mount(tester);
    feed.pending.complete(const _Result.failed(DataFailure.offline()));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t load recommendations'), findsOneWidget);
    expect(find.byType(SkeletonGroup), findsNothing);
    expect(find.byType(RecommendationCard), findsNothing);
  });

  testWidgets('a transient failure keeps the last confirmed recommendations', (
    tester,
  ) async {
    final feed = await _mount(tester);
    feed.pending.complete(const _Result.ready(_latest));
    await tester.pumpAndSettle();
    final refresh = feed.controller.reload();
    await tester.pump();
    expect(find.text('LATEST'), findsOneWidget);
    expect(find.text('SAVED'), findsNothing);

    feed.pending.complete(const _Result.failed(DataFailure.offline()));
    await refresh;
    await tester.pumpAndSettle();
    expect(find.text('LATEST'), findsOneWidget);
    expect(find.text('SAVED'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  for (final (reply, headline) in const [
    (_Result.empty(), 'No active recommendations right now'),
    (
      _Result.failed(DataFailure.api(statusCode: 403)),
      'Couldn’t verify access',
    ),
    (_Result.failed(DataFailure.session()), 'Couldn’t load recommendations'),
  ]) {
    testWidgets('a preview is retired on “$headline”', (tester) async {
      final feed = await _mount(tester);
      feed.preview(_saved);
      await tester.pump();
      expect(find.text('PAST'), findsOneWidget);

      feed.pending.complete(reply);
      await tester.pumpAndSettle();
      expect(find.byType(RecommendationCard), findsNothing);
      expect(find.text(headline), findsOneWidget);
    });
  }

  testWidgets('a newer refresh wins over late previews and replies', (
    tester,
  ) async {
    final feed = await _mount(tester);
    final older = feed.pending;
    final latePreview = feed.preview;
    final refresh = feed.controller.reload();
    feed.pending.complete(const _Result.ready(_latest));
    await refresh;
    await tester.pumpAndSettle();

    latePreview(_saved);
    feed.preview(_saved);
    older.complete(const _Result.ready(_saved));
    await tester.pumpAndSettle();
    expect(find.text('LATEST'), findsOneWidget);
    expect(find.text('PAST'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(_seenKey), ['LATEST']);
  });
}
