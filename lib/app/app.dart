import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/app/navigation/home_shell.dart';
import 'package:ayre_scanner/core/device/device_info.dart';
import 'package:ayre_scanner/core/firebase/firebase_bootstrap.dart';
import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/core/network/reachability.dart';
import 'package:ayre_scanner/core/storage/legacy_cache_purge.dart';
import 'package:ayre_scanner/features/authentication/screens/login_screen.dart';
import 'package:ayre_scanner/features/authentication/screens/register_screen.dart';
import 'package:ayre_scanner/features/authentication/services/account_session.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/services/email_verification.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/recommendations/board/opening_signals.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_flow.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_store.dart';
import 'package:ayre_scanner/features/settings/settings_store.dart';
import 'package:ayre_scanner/features/subscriptions/data/store_subscription_gateway.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
// TEMPORARY (paywall test toggle) — remove before production
import 'package:ayre_scanner/features/subscriptions/testing/paywall_test_switch.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_logo.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/icons/finance_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';
import 'package:ayre_scanner/shared/theme/app_theme_controller.dart';

import 'splash_screen.dart';

part 'startup_gate.dart';

class AyreScannerApp extends StatefulWidget {
  const AyreScannerApp({super.key});

  @override
  State<AyreScannerApp> createState() => _AyreScannerAppState();
}

enum _AccountState { preparing, ready, failed }

class _AyreScannerAppState extends State<AyreScannerApp>
    with WidgetsBindingObserver {
  static const _themeModeKey = 'theme_mode';

  // Match the native launch surface until a saved preference is available.
  ThemeMode _themeMode = ThemeMode.system;
  bool _reduceMotion = false;
  AuthPhase? _lastPhase;
  Future<void> _accountWork = Future<void>.value();
  final _openingSignals = OpeningSignals();
  final _accountState = ValueNotifier(_AccountState.preparing);
  int _session = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reduceMotion = _platformReduceMotion;
    // Sign-in, sign-out and a session ended elsewhere all arrive here; the
    // gate below swaps screens by itself, so nothing pushes a login by hand.
    AuthService.instance.phase.addListener(_onAuthPhase);
    // Scoped to its own ChangeNotifier rather than this widget's setState —
    // see ReachabilityStore's doc for why a root-level setState here was a
    // problem.
    ApiService.onReachabilityChanged = ReachabilityStore.instance.setReachable;
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AuthService.instance.phase.removeListener(_onAuthPhase);
    _openingSignals.clear();
    _accountState.dispose();
    ApiService.onReachabilityChanged = null;
    ApiService.close();
    super.dispose();
  }

  void _onAuthPhase() {
    final phase = AuthService.instance.phase.value;
    final previous = _lastPhase;
    _lastPhase = phase;
    if (phase == previous) return;
    _session++;
    _openingSignals.clear();

    // Anything pushed over the gate (Register, Forgot password, Profile
    // sub-pages) must not outlive the state change.
    if (phase == AuthPhase.signedIn || phase == AuthPhase.signedOut) {
      PushService.instance.navigatorKey.currentState?.popUntil(
        (route) => route.isFirst,
      );
    }
    if (phase == AuthPhase.signedOut) {
      OnboardingStore.instance.takePlanChoice();
      OnboardingStore.instance.takeRestoreRequest();
      unawaited(PushService.instance.signedOut());
      if (previous == AuthPhase.signedIn) {
        _accountWork = _accountWork.then(
          (_) => _optional(AccountSession.clearLocalData()),
        );
      }
    }
    // Anyone who reaches the app signed in has no use for the introduction.
    // This also covers an updated install whose user was already signed in, so
    // a later sign-out lands on Login.
    if (phase == AuthPhase.signedIn) {
      unawaited(OnboardingStore.instance.markCompleted());
    }
    // Whenever someone signs in, make sure nothing left on this device by a
    // different account (or a cut-short sign-out) is shown to them.
    final uid = AuthService.instance.currentUser?.uid;
    if (phase == AuthPhase.signedIn && uid != null) {
      _prepareAccount(uid);
    }
  }

  void _prepareAccount(String uid) {
    final session = _session;
    _accountState.value = _AccountState.preparing;
    _accountWork = _accountWork.then((_) async {
      if (!mounted || session != _session) return;
      try {
        await AccountSession.onSignedIn(uid);
      } catch (_) {
        if (mounted && session == _session) {
          _accountState.value = _AccountState.failed;
        }
        return;
      }
      if (!mounted || session != _session) return;
      _openingSignals.start(uid, HomeShell.defaultMarketData);
      PushService.instance.startSession(uid);
      _accountState.value = _AccountState.ready;
    });
  }

  void _retryAccount() {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) _prepareAccount(uid);
  }

  Future<void> _optional(Future<void> work) async {
    try {
      await work;
    } catch (_) {
      debugPrint('Could not read or clear local app preferences.');
    }
  }

  Future<void> _bootstrap() async {
    // Finish local migrations before auth can expose any account's screens.
    EmailVerificationService.instance.init();
    // Start the shared native setup alongside storage. AuthService still
    // publishes the account only after the migrations and switches load.
    if (AuthService.instance is FirebaseAuthService &&
        FirebaseBootstrap.platformSupported) {
      unawaited(FirebaseBootstrap.ensureInitialised());
    }
    unawaited(DeviceInfo.load());
    await Future.wait(<Future<void>>[
      _loadThemeMode(),
      SettingsStore.instance.load(),
      OnboardingStore.instance.load(),
      NotificationLog.instance.load(),
      ApiService.purgeLegacyCookie(),
      LegacyCachePurge.run(),
      // TEMPORARY (paywall test toggle) — remove before production
      PaywallTestSwitch.instance.load(),
    ].map(_optional));
    if (!mounted) return;
    // Subscribed at start-up, not when the paywall opens, so purchases that
    // finish while the app was closed, pending approvals and renewals are
    // received. Not awaited: first paint never waits on the store, and
    // failures are contained inside the service.
    SubscriptionService.instance.useGateway(StoreSubscriptionGateway());
    unawaited(SubscriptionService.instance.init());
    PushService.instance.init();
    await AuthService.instance.init();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = switch (prefs.getString(_themeModeKey)) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
    if (!mounted || mode == _themeMode) return;
    setState(() => _themeMode = mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  // On iOS Reduce Motion is separate from MediaQuery.disableAnimations.
  // A change to that flag alone need not cause a MediaQuery rebuild.
  bool get _platformReduceMotion =>
      WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.reduceMotion;

  @override
  void didChangeAccessibilityFeatures() {
    final reduced = _platformReduceMotion;
    if (reduced != _reduceMotion) setState(() => _reduceMotion = reduced);
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    return AppThemeController(
      themeMode: _themeMode,
      setThemeMode: setThemeMode,
      child: MaterialApp(
        title: 'Investee',
        debugShowCheckedModeBanner: false,
        // Owned by PushService so a notification tap can return to the tab
        // shell, and a foreground push can show its banner.
        navigatorKey: PushService.instance.navigatorKey,
        scaffoldMessengerKey: PushService.instance.messengerKey,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        highContrastTheme: highContrast ? AppTheme.highContrastLight : null,
        highContrastDarkTheme: highContrast ? AppTheme.highContrastDark : null,
        themeMode: _themeMode,
        themeAnimationDuration: AppMotion.themeSwitch,
        builder: (context, child) {
          // Two pieces of app-wide chrome, applied once here rather than
          // re-implemented per screen: the offline notice, and the user's chosen
          // text size as a scale over everything (including Material's own
          // widgets, which theme tokens alone would miss).
          final settings = SettingsStore.instance;
          final reachability = ReachabilityStore.instance;
          return ListenableBuilder(
            listenable: Listenable.merge([
              settings.textSizeListenable,
              reachability,
            ]),
            builder: (context, _) {
              final media = MediaQuery.of(context);
              final showOffline =
                  reachability.offline && !reachability.dismissed;
              // System bars use the final palette in the same frame.
              final t = context.tokens;
              final darkDock = t.navBg.computeLuminance() < 0.179;
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: AppTheme.overlayStyleOver(
                  t.background,
                  Theme.of(context).brightness,
                ).copyWith(
                  systemNavigationBarColor: t.navBg,
                  systemNavigationBarIconBrightness:
                      darkDock ? Brightness.light : Brightness.dark,
                ),
                child: MediaQuery(
                  data: media.copyWith(
                    disableAnimations: media.disableAnimations || _reduceMotion,
                    textScaler: AppTextScaler.forWindow(media, settings.textSize),
                  ),
                  child: Column(
                    children: [
                      if (showOffline)
                        OfflineBanner(onDismiss: reachability.dismiss)
                      else
                        const SizedBox.shrink(),
                      Expanded(
                        child: Builder(
                          builder: (context) => MediaQuery.removePadding(
                            context: context,
                            removeTop: showOffline,
                            child: child ?? const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        home: _StartupGate(
          accountState: _accountState,
          openingSignals: _openingSignals,
          retryAccount: _retryAccount,
        ),
      ),
    );
  }
}
