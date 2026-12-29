import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/weekly_reports/ayre_weekly_report.dart';
import 'package:ayre_scanner/shared/components/ayre_instrument_tile.dart';
import 'package:ayre_scanner/shared/components/ayre_stock_identity.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

void main() {
  test('shortens company suffixes without losing distinguishing words', () {
    expect(AyreStockIdentity.compactName(' Infosys  Limited '), 'Infosys Ltd');
    expect(AyreStockIdentity.compactName('HDFC Bank LTD.'), 'HDFC Bank Ltd');
    expect(
      AyreStockIdentity.compactName('State Bank of India'),
      'State Bank of India',
    );
    expect(
      AyreStockIdentity.compactName('Tata Consultancy Services Limited'),
      'Tata Consultancy Services',
    );
    expect(
      AyreStockIdentity.compactName('Mahindra & Mahindra Limited'),
      'Mahindra & Mahindra',
    );
  });

  Future<void> showBoth(
    WidgetTester tester, {
    required String symbol,
    String? name,
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 2200);
    addTearDown(tester.view.reset);
    final stock = WeeklyReportStock(
      symbol: symbol,
      name: name,
      profitPct: 10,
      pnlAmount: 10,
      entryPrice: 100,
      exitPrice: 110,
      outcome: 'target',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 2200),
              textScaler: TextScaler.linear(scale),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RecommendationCard(
                    signal: Signal(
                      symbol: symbol,
                      name: name,
                      addedOn: '2026-12-06',
                      revisedAt: '2026-12-07',
                      entry: 100,
                      exitPrice: 110,
                      stop: 90,
                    ),
                    status: RecommendationStatus.current,
                  ),
                  WeeklyResultCard(
                    stock: stock,
                    report: WeeklyReport(
                      id: 'test',
                      weekStart: DateTime(2026, 12, 6),
                      weekEnd: DateTime(2026, 12, 11),
                      stocks: [stock],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final (symbol, name, title) in [
    ('INFY', 'Infosys Limited', 'Infosys Ltd'),
    ('M&M', 'Mahindra & Mahindra Limited', 'Mahindra & Mahindra'),
    ('BAJAJ-AUTO', 'Bajaj Auto Limited', 'Bajaj Auto Ltd'),
    ('TCS', 'Tata Consultancy Services Limited', 'Tata Consultancy Services'),
  ]) {
    testWidgets('both cards show the name above NSE: $symbol', (tester) async {
      await showBoth(tester, symbol: symbol, name: name);
      final titles = find.text(title);
      final tickers = find.text('NSE: $symbol');
      expect(titles, findsNWidgets(2));
      expect(tickers, findsNWidgets(2));
      expect(find.text('Published 6 Dec 2026'), findsOneWidget);
      expect(find.text('Revised'), findsOneWidget);
      expect(find.text('Target hit'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        final top = tester.getRect(titles.at(i));
        final bottom = tester.getRect(tickers.at(i));
        expect(top.bottom, lessThanOrEqualTo(bottom.top));
        expect(top.left, bottom.left);
        expect(
          tester
              .widget<AyreInstrumentTile>(find.byType(AyreInstrumentTile).at(i))
              .symbol,
          symbol,
        );
      }
    });
  }

  testWidgets('long names and tickers at large text scale on narrow screens', (
    tester,
  ) async {
    await showBoth(
      tester,
      symbol: 'ADANIPORTS',
      name: 'Adani Ports and Special Economic Zone Limited',
      width: 320,
      scale: 1.6,
    );
    expect(find.text('NSE: ADANIPORTS'), findsNWidgets(2));
    expect(find.text('Target hit'), findsOneWidget);
    expect(find.text('Published 6 Dec 2026'), findsOneWidget);
  });

  testWidgets('older cached rows display the ticker only once', (tester) async {
    await showBoth(tester, symbol: 'OLD');
    expect(find.text('OLD'), findsNWidgets(2));
    expect(find.text('NSE: OLD'), findsNothing);
  });
}
