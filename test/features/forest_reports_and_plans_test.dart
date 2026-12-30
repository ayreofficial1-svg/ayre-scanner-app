import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/subscriptions/data/subscription_gateway.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/screens/paywall_screen.dart';
import 'package:ayre_scanner/features/subscriptions/screens/subscription_status_screen.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/features/subscriptions/widgets/paywall_widgets.dart';
import 'package:ayre_scanner/features/weekly_reports/ayre_weekly_report.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

const _annual = SubscriptionPlan(
  productId: 'annual',
  title: 'Annual',
  price: '₹8,999',
  period: 'year',
  trial: '7-day free trial',
  billingMonths: 12,
);

class _Store extends NoStoreSubscriptionGateway {
  final events = StreamController<GatewayUpdate>.broadcast(sync: true);
  bool available = true;
  bool? approveImmediately;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Stream<GatewayUpdate> get updates => events.stream;
  @override
  Future<List<OwnedSubscription>?> ownedSubscriptions() async => [];
  @override
  Future<PlanLoadResult> loadPlans(Set<String> productIds) async =>
      const PlanLoadResult.plans([_annual]);
  @override
  Future<SubscriptionOutcome> purchase(
    SubscriptionPlan plan, {
    String? accountId,
  }) async {
    final approved = approveImmediately;
    if (approved == null) {
      return const SubscriptionOutcome(SubscriptionOutcomeKind.success);
    }
    events.add(
      GatewayUpdate(state: EntitlementState.pending, productId: plan.productId),
    );
    events.add(
      approved
          ? GatewayUpdate(
              state: EntitlementState.active,
              productId: plan.productId,
            )
          : GatewayUpdate.cancelled(plan.productId),
    );
    return const SubscriptionOutcome(SubscriptionOutcomeKind.pending);
  }
}

class _SavedBoard implements MarketDataService {
  @override
  Future<DataResult<List<Signal>>> getSignals() async => DataResult.ready([
    for (var i = 0; i < 8; i++)
      Signal(
        id: 'company-$i',
        symbol: 'CMP$i',
        name: 'Company $i',
        entry: 10,
        exitPrice: 12,
        stop: 9,
        rationale: 'Illustrative reasoning. ' * (i + 1),
      ),
  ], stale: true);

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports({
    bool forceRefresh = false,
  }) async => const DataResult.empty();

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo({
    bool forceRefresh = false,
  }) async => const DataResult.empty();
}

Widget _app(Widget home, ThemeData theme, AppTextSize size) => MaterialApp(
  theme: theme,
  builder: (context, child) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: AppTextScaler.forWindow(media, size)),
      child: child!,
    );
  },
  home: home,
);

WeeklyReport _report(List<WeeklyReportStock> stocks) => WeeklyReport(
  id: 'june',
  weekStart: DateTime(2026, 6, 8),
  weekEnd: DateTime(2026, 6, 12),
  stocks: stocks,
);

void main() {
  testWidgets(
    'alerts find a lazy card in either direction and respect deactivation',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      final controller = SignalsSectionController();
      final board = _SavedBoard();
      Widget screen(bool active) => _app(
        Scaffold(
          body: CustomScrollView(
            slivers: [
              SignalsSection(
                active: active,
                controller: controller,
                marketData: board,
                sliverWrap: (child) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: child,
                ),
              ),
            ],
          ),
        ),
        AppTheme.dark,
        AppTextSize.large,
      );
      Future<bool> focus(String id) async {
        final result = controller.focusSignal(id);
        await tester.pumpAndSettle();
        return result;
      }

      await tester.pumpWidget(screen(true));
      await tester.pumpAndSettle();
      expect(await focus('id:company-7'), isTrue);
      expect(find.text('Company 7').hitTestable(), findsOneWidget);
      expect(await focus('company-1'), isTrue);
      expect(find.text('Company 1').hitTestable(), findsOneWidget);
      expect(await focus('id:missing'), isFalse);
      await tester.pumpWidget(screen(false));
      expect(await focus('company-2'), isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
  );

  const target = WeeklyReportStock(
    symbol: 'WOCKPHARMA',
    name: 'Wockhardt Limited',
    profitPct: 12.35,
    pnlAmount: 123.45,
    entryPrice: 1000,
    exitPrice: 1123.45,
    outcome: 'target',
  );
  const missing = WeeklyReportStock(
    symbol: 'NONE',
    profitPct: null,
    outcome: 'unknown',
  );
  const unknown = WeeklyReportStock(
    symbol: 'OTHER',
    profitPct: 0,
    outcome: 'unknown',
  );
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    for (final size in AppTextSize.values) {
      testWidgets(
        '320 dp · ${theme.brightness.name} · ${size.label} keeps returns below company and ticker',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(320, 1900);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(
              Scaffold(
                body: WeeklyReportCard(
                  stale: true,
                  checkedAt: DateTime(2026, 6, 14, 9),
                  reports: [
                    _report([target, missing]),
                  ],
                  onRefresh: () async {},
                ),
              ),
              theme,
              size,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Unavailable'), findsNWidgets(2));
          expect(find.text('Unclassified'), findsNothing);
          double top(Finder f) => tester.getTopLeft(f).dy;
          expect(
            top(find.textContaining('Last checked')),
            lessThan(top(find.text('Total picks'))),
          );
          final ticker = find.text('NSE: WOCKPHARMA');
          expect(top(find.text('Wockhardt Ltd')), lessThan(top(ticker)));
          expect(top(ticker), lessThan(top(find.textContaining('123.45 per'))));
          await tester.pumpWidget(
            _app(
              Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: PlanOptions(
                    plans: const [_annual],
                    selected: _annual,
                    onSelect: (_) {},
                  ),
                ),
              ),
              theme,
              size,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('₹8,999'), findsOneWidget);
          expect(find.text('Billed annually'), findsOneWidget);
        },
      );
    }
  }

  testWidgets(
    'week picker combines the current week and preserves historical navigation',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: WeeklyReportCard(
              reports: [
                _report([target]),
                WeeklyReport(
                  id: 'may',
                  weekStart: DateTime(2026, 5, 25),
                  weekEnd: DateTime(2026, 5, 29),
                  stocks: const [missing, unknown],
                ),
              ],
            ),
          ),
          AppTheme.dark,
          AppTextSize.large,
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder control) async {
        await tester.ensureVisible(control);
        await tester.pumpAndSettle();
        await tester.tap(control);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Reports').hitTestable().first);
      expect(find.text('Latest week · Selected'), findsOneWidget);
      expect(find.textContaining('Selected · '), findsNothing);
      await tap(find.byTooltip('Earlier month'));
      await tap(find.text('2 stocks'));
      await tap(find.text('Reports').hitTestable().first);
      expect(find.textContaining('Selected · '), findsOneWidget);
      expect(find.textContaining('Latest · '), findsOneWidget);
      await tap(find.text('Go to latest week'));
      expect(find.text('NSE: WOCKPHARMA'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('missing and unclassified returns share a counted breakdown', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: WeeklyReportCard(
            reports: [
              _report([missing, unknown]),
            ],
          ),
        ),
        AppTheme.light,
        AppTextSize.standard,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('2 other, 1 unavailable, 1 unclassified'),
      findsOneWidget,
    );
    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('Unclassified'), findsOneWidget);
  });

  testWidgets(
    'pending survives inconclusive checks and only its cancellation clears it',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = _Store();
      final service = SubscriptionService.instance;
      service.useGateway(store);
      await service.init();
      await service.attachUser('test');
      store.events.add(
        const GatewayUpdate(
          state: EntitlementState.pending,
          productId: 'annual',
        ),
      );
      await service.refresh();
      expect(service.entitlement, EntitlementState.pending);
      store.available = false;
      await service.attachUser('test');
      expect(service.entitlement, EntitlementState.pending);
      await tester.pumpWidget(
        _app(const PaywallScreen(), AppTheme.dark, AppTextSize.large),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SubscriptionStatusScreen), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('Continue for free'), findsNothing);
      store.events.add(const GatewayUpdate.cancelled('different'));
      expect(service.entitlement, EntitlementState.pending);
      store.events.add(const GatewayUpdate.cancelled('annual'));
      await tester.pumpAndSettle();
      expect(service.entitlement, EntitlementState.inactive);
      expect(find.text('STATUS UNCONFIRMED'), findsOneWidget);
      expect(find.text('View plans'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());

      store.available = true;
      await service.refresh();
      await tester.pumpWidget(
        _app(const PaywallScreen(), AppTheme.light, AppTextSize.standard),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.text('1 year'));
      await tap(find.text('Preview a stock pick'));
      await tap(find.byTooltip('Close'));
      expect(find.text(_annual.offer), findsOneWidget);
      store.approveImmediately = true;
      await tap(find.text('Start free trial'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Done'), findsOneWidget);
      store.events.add(const GatewayUpdate.cancelled('annual'));
      expect(service.entitlement, EntitlementState.active);
      await tester.pumpWidget(const SizedBox.shrink());
      await service.refresh();
      store.approveImmediately = false;
      store.available = false;
      final result = await service.purchase(_annual);
      expect(result.kind, SubscriptionOutcomeKind.cancelled);
      expect(service.entitlement, EntitlementState.inactive);
      expect(service.statusUnconfirmed, isTrue);
      await store.events.close();
      service.detachUser();
    },
  );
}
