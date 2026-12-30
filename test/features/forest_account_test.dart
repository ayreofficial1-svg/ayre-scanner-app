import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/authentication/screens/change_password_screen.dart';
import 'package:ayre_scanner/features/authentication/screens/delete_account_screen.dart';
import 'package:ayre_scanner/features/authentication/screens/forgot_password_screen.dart';
import 'package:ayre_scanner/features/authentication/screens/login_screen.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/widgets/auth_widgets.dart';
import 'package:ayre_scanner/features/authentication/widgets/verification_banner.dart';
import 'package:ayre_scanner/features/legal/screens/grievance_screen.dart';
import 'package:ayre_scanner/features/legal/screens/privacy_policy_screen.dart';
import 'package:ayre_scanner/features/legal/screens/research_analyst_screen.dart';
import 'package:ayre_scanner/features/legal/screens/risk_disclosure_screen.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_flow.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_plans.dart';
import 'package:ayre_scanner/features/profile/faq_screen.dart';
import 'package:ayre_scanner/features/profile/profile_tab.dart';
import 'package:ayre_scanner/features/settings/settings_screen.dart';
import 'package:ayre_scanner/features/subscriptions/data/subscription_gateway.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_config.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/shared/components/buttons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';
import 'package:ayre_scanner/shared/theme/app_theme_controller.dart';

class _SampleOffers extends NoStoreSubscriptionGateway {
  @override
  Future<PlanLoadResult> loadPlans(Set<String> productIds) async =>
      PlanLoadResult.plans(OnboardingPlans.previewPlans);
}

class _SavedRecord extends Fake implements MarketDataService {
  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo({
    bool forceRefresh = false,
  }) async => DataResult.ready(
    const ComplianceInfo(
      registrationNumber: 'SAMPLE',
      disclaimer: 'Sample record',
    ),
    stale: true,
    checkedAt: DateTime(2026, 2, 4, 9),
  );
}

class _Account extends Fake implements AuthService {
  @override
  final ValueNotifier<AuthUser?> user = ValueNotifier<AuthUser?>(
    const AuthUser(
      uid: 'sample',
      displayName: 'A rather long display name for testing small screens',
      email: 'a.very.long.email.address.for.testing@example.com',
      emailVerified: true,
    ),
  );

  @override
  AuthUser? get currentUser => user.value;
}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  AppTextSize size = AppTextSize.large,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AppThemeController(
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      setThemeMode: (_) {},
      child: MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(size.scale),
          ),
          child: child!,
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a returning user can sign in on the first chapter', (
    tester,
  ) async {
    OnboardingExit? route;
    await _show(
      tester,
      OnboardingFlow(onFinished: (exit, _, _) => route = exit),
    );
    expect(find.text('Skip to plans'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('onboarding-sign-in')));
    expect(route, OnboardingExit.signIn);
  });

  testWidgets(
    'Free stays available and the annual choice reveals billing and next step',
    (tester) async {
      SubscriptionService.instance.useGateway(_SampleOffers());
      await _show(tester, OnboardingFlow(onFinished: (_, _, _) {}));
      await _tap(tester, find.text('Skip to plans'));
      expect(find.text('Continue for free').hitTestable(), findsOneWidget);
      await _tap(tester, find.text('Free'));
      await _tap(tester, find.text('1 year'));
      expect(find.textContaining('Cancel in').hitTestable(), findsOneWidget);
      expect(
        find.text('Continue to registration').hitTestable(),
        findsOneWidget,
      );
      await _tap(tester, find.text('Continue to registration'));
      await tester.enterText(find.byType(TextField).first, 'Reader Name');
      await _tap(tester, find.text('Change plan'));
      await _tap(tester, find.text('Free'));
      await _tap(tester, find.text('Continue for free'));
      expect(find.text('Reader Name'), findsOneWidget);
      expect(find.text('Free · No payment required'), findsOneWidget);
    },
  );

  for (final size in AppTextSize.values) {
    for (final dark in [false, true]) {
      testWidgets(
        'preview retains sample prices and labels, ${size.label} dark=$dark',
        (tester) async {
          await _show(
            tester,
            const OnboardingFlow.preview(),
            size: size,
            dark: dark,
          );
          await _tap(tester, find.text('Skip'));
          await _tap(tester, find.text('1 year'));
          await _tap(tester, find.text('Continue to registration'));
          expect(find.text('Full name'), findsOneWidget);
          expect(find.text('Password requirements'), findsOneWidget);
          expect(find.text('Confirm password'), findsOneWidget);
          expect(find.text('Close preview'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final (form, label) in [
    (const LoginScreen(restoring: true), 'Sign in'),
    (const ChangePasswordScreen(), 'Update password'),
    (const ForgotPasswordScreen(), 'Send reset link'),
  ]) {
    testWidgets('$label focuses the first invalid field', (tester) async {
      await _show(tester, form);
      await _tap(tester, find.widgetWithText(AyreButton, label));
      final first = tester.widget<TextField>(find.byType(TextField).first);
      expect(first.focusNode!.hasFocus, isTrue);
      if (form is LoginScreen) {
        expect(find.text('Enter your password'), findsOneWidget);
        await tester.enterText(
          find.byType(TextField).first,
          'reader@example.com',
        );
        await _tap(tester, find.widgetWithText(AyreButton, label));
        expect(
          tester
              .widget<TextField>(find.byType(TextField).last)
              .focusNode!
              .hasFocus,
          isTrue,
        );
        expect(first.controller!.text, 'reader@example.com');
      }
    });
  }

  testWidgets('countdown is readable independently of the resend action', (
    tester,
  ) async {
    await _show(tester, const Scaffold(body: ResendStatus(seconds: 5)));
    expect(find.text('Resend in 5s'), findsOneWidget);
    await _show(tester, const Scaffold(body: ResendStatus(seconds: 0)));
    expect(find.text('You can resend now.'), findsOneWidget);
  });

  testWidgets(
    'long profile details and verified status survive Edit and Cancel',
    (tester) async {
      final original = AuthService.instance;
      final account = _Account();
      AuthService.instance = account;
      addTearDown(() {
        AuthService.instance = original;
        account.user.dispose();
      });
      await _show(
        tester,
        Scaffold(
          body: ProfileTab(accountName: '', marketData: _SavedRecord()),
        ),
        dark: true,
      );
      final email = account.currentUser!.email;
      expect(find.text(email), findsOneWidget);
      expect(find.byType(EmailVerificationChip), findsOneWidget);
      await _tap(tester, find.text('Edit'));
      expect(find.byType(EmailVerificationChip), findsOneWidget);
      expect(find.widgetWithText(SelectableText, email), findsOneWidget);
      expect(
        tester
            .widget<AyreButton>(find.widgetWithText(AyreButton, 'Save'))
            .onPressed,
        isNull,
      );
      await _tap(tester, find.text('Cancel'));
      await tester.scrollUntilVisible(find.text('Sign out'), 300);
      await _tap(tester, find.text('Sign out'));
      expect(find.textContaining('clears saved alerts'), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      expect(account.currentUser, isNotNull);
    },
  );

  testWidgets(
    'deletion warns about learning and store billing before password',
    (tester) async {
      await _show(tester, const DeleteAccountScreen(), dark: true);
      final password = tester.getTopLeft(find.text('Confirm your password')).dy;
      expect(
        tester.getTopLeft(find.textContaining('journal entries')).dy,
        lessThan(password),
      );
      expect(
        tester.getTopLeft(find.text('Manage subscription')).dy,
        lessThan(password),
      );
      expect(
        tester
            .widget<AyreButton>(
              find.widgetWithText(AyreButton, 'Delete account'),
            )
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('FAQ links to Reports and the notification settings', (
    tester,
  ) async {
    var opened = false;
    await _show(tester, FaqScreen(onOpenReports: () => opened = true));
    await _tap(tester, find.text('What is the weekly report?'));
    await _tap(tester, find.text('View weekly reports'));
    expect(opened, isTrue);
    await _tap(tester, find.text('How do I stop notifications?'));
    await _tap(tester, find.text('Open Settings'));
    expect(find.byType(SettingsScreen), findsOneWidget);
    await _tap(tester, find.text('Small'));
    expect(find.text('Small · 10% smaller than Default.'), findsOneWidget);
    await _tap(tester, find.text('Default'));
    await tester.pump(kEntitlementResolveTimeout);
  });

  testWidgets('Contents remains reachable after a jump to a late clause', (
    tester,
  ) async {
    await _show(tester, const MitcScreen(), dark: true);
    final contents = find.text('Contents');
    final initial = tester.getTopLeft(contents);
    await _tap(tester, contents);
    await _tap(tester, find.text('12. Account credentials'));
    expect(tester.getTopLeft(contents), initial);
    expect(find.text('Introduction').hitTestable(), findsNothing);
    await _tap(tester, contents);
    await _tap(tester, find.text('Introduction').last);
    expect(find.text('Introduction').hitTestable(), findsOneWidget);
  });

  testWidgets('registration source and disclosure date stay distinct', (
    tester,
  ) async {
    await _show(tester, ResearchAnalystScreen(marketData: _SavedRecord()));
    expect(find.textContaining('Record checked · 4 Feb 2026'), findsOneWidget);
    expect(find.textContaining('Document updated'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await _tap(tester, find.text('Contents'));
    await _tap(tester, find.text('Registration record').last);
    expect(find.text('Retry').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'a complaint keeps its sample counts and opens Privacy directly',
    (tester) async {
      await _show(tester, const GrievanceScreen(), dark: true);
      expect(find.text('[0]'), findsNWidgets(6));
      await _tap(tester, find.text('Privacy policy'));
      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      expect(find.text('In short'), findsOneWidget);
    },
  );
}
