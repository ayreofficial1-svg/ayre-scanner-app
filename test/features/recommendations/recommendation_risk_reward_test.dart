import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_gauge.dart';
import 'package:ayre_scanner/features/recommendations/widgets/recommendation_levels.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  double width = 306,
  bool dark = false,
  bool reduced = false,
  double scale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      builder: (context, content) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduced,
          textScaler: AppTextScaler(
            TextScaler.linear(scale),
            AppTextSize.standard,
          ),
        ),
        child: content!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Layout decisions depend on the real widths of the bundled rupee figures.
  setUpAll(() async {
    final fonts = FontLoader(AppTypo.family);
    for (final weight in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      fonts.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));
    }
    await fonts.load();
  });

  final gauge = find.byType(RecommendationRangeGauge);
  final panel = find.byType(RecommendationRiskReward);
  final info = find.byType(SectionInfoButton);
  final sheet = find.byType(AyreSheet);

  testWidgets('uses the analyst levels and keeps the explanation behind info', (
    tester,
  ) async {
    final signal = Signal.tryParse({
      'symbol': 'SAMPLE',
      'entry_price': 100,
      'entry_low': 99,
      'entry_high': 101,
      'exit_price': 120,
      'exit_low': 118,
      'exit_high': 130,
      'stop_loss': 90,
    })!;
    await _show(
      tester,
      RecommendationCard(signal: signal, status: RecommendationStatus.current),
      width: 348,
    );
    expect(gauge, findsNothing);
    expect(find.text('₹1'), findsOneWidget);
    expect(find.text('₹2.00'), findsOneWidget);
    final height = tester.getSize(panel).height;
    expect(height, greaterThanOrEqualTo(AppSpace.minTarget));
    expect(
      tester.getCenter(find.text('Risk')).dy,
      tester.getCenter(find.text('Potential gain')).dy,
    );
    expect(
      tester.getCenter(find.text('₹1')).dy,
      tester.getCenter(find.text('₹2.00')).dy,
    );

    await tester.tap(find.text('Potential gain'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<RecommendationRangeGauge>(gauge).position,
      closeTo(1 / 3, 1e-10),
    );
    final entry = find.descendant(of: gauge, matching: find.text('Entry'));
    expect(
      tester.getCenter(entry).dx,
      closeTo(tester.getCenter(panel).dx, .01),
    );
    expect(find.text('Loss at stop'), findsOneWidget);
    expect(find.text('Gain at target'), findsOneWidget);
    expect(find.text('per share'), findsNWidgets(2));
    expect(find.textContaining('₹100 − ₹90', findRichText: true), findsNothing);
    expect(find.textContaining('₹120 − ₹100', findRichText: true), findsNothing);
    expect(
      tester
          .getTopRight(find.descendant(of: panel, matching: find.text('₹10')))
          .dx,
      tester
          .getTopRight(find.descendant(of: panel, matching: find.text('₹20')))
          .dx,
    );
    expect(sheet, findsNothing);

    await tester.tap(info);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    for (final formula in ['₹100 − ₹90', '₹120 − ₹100']) {
      expect(
        find.descendant(
          of: sheet,
          matching: find.textContaining(formula, findRichText: true),
        ),
        findsOneWidget,
      );
    }
    expect(
      find.textContaining('ratio is 1:2', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('₹200 before costs', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('how likely', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.textContaining(
          'lose more than planned',
          findRichText: true,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, greaterThan(height));
    await tester.tap(find.text('Risk'));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, height);
  });

  testWidgets(
    'opening info alone leaves the dial closed and scales before rounding',
    (tester) async {
      await _show(tester, const RecommendationRiskReward(rewardRatio: 2 / 3));
      expect(find.text('₹0.67'), findsOneWidget);
      await tester.tap(info);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('₹66.67 before costs', findRichText: true),
        findsOneWidget,
      );
      expect(gauge, findsNothing);
    },
  );

  testWidgets('small gains stay positive and Learn leaves the dial visible', (
    tester,
  ) async {
    await _show(
      tester,
      const RecommendationRiskReward(rewardRatio: .001, interactive: false),
    );
    expect(find.text('<₹0.01'), findsOneWidget);
    expect(
      find.textContaining('less than ₹0.01', findRichText: true),
      findsOneWidget,
    );
    expect(info, findsNothing);
    expect(
      tester.widget<RecommendationRangeGauge>(gauge).position,
      greaterThan(.99),
    );
  });

  testWidgets(
    'narrow panels adapt to large text, long gains and reduced motion',
    (tester) async {
      for (final ratio in [2.0, 1234.56]) {
        await _show(
          tester,
          RecommendationRiskReward(key: ValueKey(ratio), rewardRatio: ratio),
          width: 268,
          dark: true,
          scale: 2,
          reduced: true,
        );
        expect(
          tester.getCenter(find.text('Risk')).dy,
          lessThan(tester.getCenter(find.text('Potential gain')).dy),
        );
        await tester.tap(find.text('Potential gain'));
        await tester.pumpAndSettle();
        expect(tester.widget<RecommendationRangeGauge>(gauge).animate, isFalse);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('omits the comparison if the trade has no usable levels', (
    tester,
  ) async {
    for (final item in const [
      Signal(symbol: 'SAMPLE', entry: 100, exitPrice: 120),
      Signal(symbol: 'SAMPLE', entry: 100, stop: 100, exitPrice: 120),
      Signal(symbol: 'SAMPLE', entry: 100, stop: 90, exitPrice: 98),
    ]) {
      await _show(
        tester,
        RecommendationCard(signal: item, status: RecommendationStatus.current),
      );
      expect(panel, findsNothing);
    }
  });
}
