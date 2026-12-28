import 'package:ayre_scanner/data/market/market_models.dart';

/// Fictional examples shared by the introduction, Learn and plan previews.
/// These never enter the market data cache or the alerts history.
abstract final class OnboardingSamples {
  static const recommendation = Signal(
    symbol: 'DEMO',
    name: 'Fablegrove',
    addedOn: '2026-06-09',
    entry: 100,
    stop: 90,
    exitPrice: 120,
    rationale: 'Repeat orders grew. The recommendation depends on customers returning.',
  );

  static final report = WeeklyReport(
    id: 'example',
    weekStart: DateTime(2026, 6, 8),
    weekEnd: DateTime(2026, 6, 12),
    stocks: [
      WeeklyReportStock(
        symbol: recommendation.symbol,
        name: recommendation.name,
        profitPct: 20,
        outcome: 'target',
        entryPrice: 100,
        exitPrice: 120,
        pnlAmount: 20,
        dateOfRecommendation: DateTime(2026, 6, 9),
        exitDate: DateTime(2026, 6, 12),
      ),
      WeeklyReportStock(
        symbol: 'SAMPLE',
        name: 'Paperhollow',
        profitPct: -10,
        outcome: 'stop_loss',
        entryPrice: 100,
        exitPrice: 90,
        pnlAmount: -10,
        dateOfRecommendation: DateTime(2026, 6, 9),
        exitDate: DateTime(2026, 6, 11),
      ),
    ],
  );
}
