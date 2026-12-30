import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/app/navigation/ayre_bottom_nav.dart';
import 'package:ayre_scanner/app/navigation/home_shell.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_sample_data.dart';
import 'package:ayre_scanner/features/profile/profile_tab.dart';
import 'package:ayre_scanner/features/profile/support_screen.dart';
import 'package:ayre_scanner/features/subscriptions/testing/paywall_test_switch.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class _TourMarket implements MarketDataService {
  @override
  Future<DataResult<List<Signal>>> getSignals() async =>
      const DataResult.ready([OnboardingSamples.recommendation]);

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports({
    bool forceRefresh = false,
  }) async => DataResult.ready([OnboardingSamples.report]);

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo({
    bool forceRefresh = false,
  }) async => const DataResult.empty();
}

class _TourAccount extends Fake implements AuthService {
  @override
  final ValueNotifier<AuthUser?> user = ValueNotifier<AuthUser?>(
    const AuthUser(
      uid: 'tour-test',
      displayName: 'A rather long display name for landscape tour testing',
      email: 'a.long.email.address.for.the.profile.tour@example.com',
      emailVerified: true,
    ),
  );

  @override
  AuthUser? get currentUser => user.value;
}

void main() {
  testWidgets('landscape tour reveals Settings and finishes on Profile', (
    tester,
  ) async {
    const window = Size(812, 320);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = window;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'testing_paywall_enabled': false});
    await PaywallTestSwitch.instance.load();
    final original = AuthService.instance;
    final account = _TourAccount();
    AuthService.instance = account;
    addTearDown(() {
      AuthService.instance = original;
      account.user.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) {
          final media = MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.7));
          return MediaQuery(
            data: media.copyWith(
              textScaler: AppTextScaler.forWindow(media, AppTextSize.large),
            ),
            child: child!,
          );
        },
        home: HomeShell(marketData: _TourMarket()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byKey(navDestinationKey('Profile')));
    await tester.scrollUntilVisible(
      find.text('Help and support'),
      200,
      scrollable: find.descendant(
        of: find.byType(ProfileTab),
        matching: find.byType(Scrollable),
      ),
    );
    await tap(find.text('Help and support'));
    await tap(find.text('App tutorial'));
    for (final action in [
      'Try the bell',
      'Open Reports',
      'Open Learn',
      'Open Profile',
    ]) {
      await tap(find.text(action));
    }

    // The tutorial must position this row itself, behind the modal coach.
    final preview = tester.widget<ProfileTab>(find.byType(ProfileTab));
    final anchor = find.byKey(preview.settingsKey!);
    expect(
      find.descendant(of: anchor, matching: find.text('Settings')),
      findsOneWidget,
    );
    final row = tester.getRect(anchor);
    expect(row.top, greaterThanOrEqualTo(0));
    expect(row.bottom, lessThanOrEqualTo(window.height));
    await tap(find.text('Finish tour'));
    expect(find.text('Finish tour'), findsNothing);
    expect(find.byType(SupportScreen), findsNothing);
    expect(
      tester.widget<ProfileTab>(find.byType(ProfileTab)).settingsKey,
      isNull,
    );
    expect(
      tester.widget<AyreNavRail>(find.byType(AyreNavRail)).selectedIndex,
      3,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
