import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/app/navigation/ayre_bottom_nav.dart';
import 'package:ayre_scanner/app/navigation/home_shell.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_sample_data.dart';
import 'package:ayre_scanner/features/subscriptions/testing/paywall_test_switch.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class _SampleMarket implements MarketDataService {
  @override
  Future<DataResult<List<Signal>>> getSignals() async =>
      const DataResult.ready([OnboardingSamples.recommendation]);

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports() async =>
      DataResult.ready([OnboardingSamples.report]);

  @override
  Future<DataResult<List<Course>>> getCourses() async =>
      const DataResult.empty();

  @override
  Future<DataResult<List<InsightNote>>> getInsightNotes() async =>
      const DataResult.empty();

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo() async =>
      const DataResult.empty();
}

void main() {
  testWidgets('the tutorial visits all four tabs without recording its alert', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'testing_paywall_enabled': false});
    await PaywallTestSwitch.instance.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeShell(marketData: _SampleMarket()),
      ),
    );
    await tester.pumpAndSettle();

    int selected() => tester
        .widget<AyreBottomNav>(find.byType(AyreBottomNav, skipOffstage: false))
        .selectedIndex;
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(selected(), 0);
    await tap(find.byKey(navDestinationKey('Profile')));
    expect(selected(), 3);
    await tap(find.text('Help and support'));
    await tap(find.text('App tutorial'));
    expect(selected(), 0);
    for (final (action, tab) in [
      ('Try the bell', 0),
      ('Open Reports', 1),
      ('Open Learn', 2),
      ('Open Profile', 3),
      ('Finish tour', 3),
    ]) {
      await tap(find.text(action));
      expect(selected(), tab);
    }
    expect(find.text('Finish tour'), findsNothing);
    expect(NotificationLog.instance.entries, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
