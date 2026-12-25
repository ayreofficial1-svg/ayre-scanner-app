import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding/onboarding_flow.dart';
import 'onboarding/plan_choice.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/account_session.dart';
import 'services/api_service.dart';
import 'services/app_lifecycle.dart';
import 'services/auth_service.dart';
import 'services/device_info.dart';
import 'services/email_verification.dart';
import 'services/legacy_cache_purge.dart';
import 'services/onboarding_store.dart';
// TEMPORARY (paywall test toggle) — remove before production
import 'services/paywall_test_switch.dart';
import 'services/push_service.dart';
import 'services/reachability.dart';
import 'services/settings_store.dart';
import 'services/store_subscription_gateway.dart';
import 'services/subscription_service.dart';
import 'theme/app_theme.dart';
import 'widgets/ayre_components.dart';
import 'widgets/ayre_logo.dart';
import 'widgets/finance_icons.dart';
import 'widgets/state_views.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppLifecycleService.instance.init();
  runApp(const AyreScannerApp());
}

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scale = MediaQuery.devicePixelRatioOf(context);
      for (final size in [24, 26, 52]) {
        for (final path in [LogoGlyph.assetPathDark, LogoGlyph.assetPathLight]) {
          unawaited(precacheImage(
            ResizeImage.resizeIfNeeded((size * scale).round(), null, AssetImage(path)),
            context,
          ));
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AuthService.instance.phase.removeListener(_onAuthPhase);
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
    await Future.wait(<Future<void>>[
      DeviceInfo.load(),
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
            listenable: Listenable.merge([settings, reachability]),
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
                    textScaler: AppTextScaler(media.textScaler, settings.textSize),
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
          retryAccount: _retryAccount,
        ),
      ),
    );
  }
}

class AppThemeController extends InheritedWidget {
  const AppThemeController({
    super.key,
    required this.themeMode,
    required this.setThemeMode,
    required super.child,
  });

  /// System / Light / Dark — the segmented selector in Settings writes here.
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> setThemeMode;

  static AppThemeController of(BuildContext context) {
    final controller = context
        .dependOnInheritedWidgetOfExactType<AppThemeController>();
    assert(controller != null, 'No AppThemeController found in context');
    return controller!;
  }

  @override
  bool updateShouldNotify(AppThemeController oldWidget) {
    return oldWidget.themeMode != themeMode ||
        oldWidget.setThemeMode != setThemeMode;
  }
}

/// Blocking screen shown when sign-in cannot start (for example Firebase is not
/// configured in this build). The app is never entered unauthenticated.
class AuthUnavailableScreen extends StatelessWidget {
  const AuthUnavailableScreen({
    super.key,
    required this.onRetry,
    this.localDataError = false,
  });

  final VoidCallback onRetry;
  final bool localDataError;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.background,
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 360,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpace.gutterOf(context)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const LogoMark(placement: LogoPlacement.auth),
                  const SizedBox(height: AppSpace.s34),
                  Container(
                    width: AppShape.prominentTileSize,
                    height: AppShape.prominentTileSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.surfaceRaised,
                      borderRadius: AppShape.field,
                    ),
                    child: FinanceIcon(
                      FinanceGlyph.info,
                      size: 24,
                      color: t.foregroundMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpace.s21),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      localDataError ? 'Couldn’t open your account' : 'Sign-in unavailable',
                      textAlign: TextAlign.center,
                      style: AppTypo.sectionTitle(t),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Text(
                    localDataError
                        ? 'Check that your device has available storage and try again.'
                        : 'We couldn’t start sign-in. Check your connection and try again.',
                    textAlign: TextAlign.center,
                    style: AppTypo.body(t),
                  ),
                  const SizedBox(height: AppSpace.s21),
                  AyreButton(label: 'Try again', onPressed: onRetry),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keep the launch surface only while startup actually has work to do.
/// initialising → splash, unavailable → blocking error, signed out → the
/// introduction, then registration or sign-in,
/// signed in → the app. A cached signed-in user enters the app even offline.
class _StartupGate extends StatelessWidget {
  const _StartupGate({
    required this.accountState,
    required this.retryAccount,
  });

  final ValueNotifier<_AccountState> accountState;
  final VoidCallback retryAccount;

  @override
  Widget build(BuildContext context) {
    final store = OnboardingStore.instance;
    return ValueListenableBuilder<AuthPhase>(
      valueListenable: AuthService.instance.phase,
      builder: (context, phase, _) {
        return switch (phase) {
          AuthPhase.initializing => const AyreSplashScreen(),
          AuthPhase.unavailable => AuthUnavailableScreen(
            onRetry: () => unawaited(AuthService.instance.init()),
          ),
          // Only listen here. Dismissing a first-use tip should not cause
          // the signed-in shell to recreate its data services.
          AuthPhase.signedOut => ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              if (!store.loaded) {
                return const AyreSplashScreen(
                  status: 'Loading your preferences…',
                );
              }
              return _SignedOutFlow(
                introduce: shouldShowOnboarding(
                  phase: phase,
                  loaded: store.loaded,
                  completed: store.completed,
                ),
              );
            },
          ),
          AuthPhase.signedIn => ValueListenableBuilder<_AccountState>(
            valueListenable: accountState,
            builder: (context, state, _) => switch (state) {
              _AccountState.preparing => const AyreSplashScreen(
                status: 'Opening your account…',
              ),
              _AccountState.failed => AuthUnavailableScreen(
                onRetry: retryAccount,
                localDataError: true,
              ),
              _AccountState.ready => const HomeShell(),
            },
          ),
        };
      },
    );
  }
}

/// New users register inside the introduction. Existing users can switch to
/// Login, which still offers a way back to ordinary registration.
class _SignedOutFlow extends StatefulWidget {
  const _SignedOutFlow({required this.introduce});

  final bool introduce;

  @override
  State<_SignedOutFlow> createState() => _SignedOutFlowState();
}

class _SignedOutFlowState extends State<_SignedOutFlow> {
  OnboardingExit? _entry;

  void _finish(OnboardingExit exit, bool notificationsIntent, PlanChoice? plan) {
    // A first install stays opted out until the explanation is accepted on
    // Home. Existing installations never pass this branch.
    unawaited(SettingsStore.instance.setPushEnabled(false).catchError(
      (Object _) => debugPrint('Could not save the notification preference.'),
    ));
    final store = OnboardingStore.instance;
    if (exit == OnboardingExit.signIn || exit == OnboardingExit.restore) {
      if (exit == OnboardingExit.restore) store.requestRestore();
      setState(() => _entry = exit);
      unawaited(store.markCompleted(notificationsIntent: notificationsIntent));
    } else {
      // Only a successful registration should complete the introduction.
      // _onAuthPhase consumes these choices when the account is signed in.
      store.beginRegistration(
        notificationsIntent: notificationsIntent,
        plan: plan,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.introduce) return OnboardingFlow(onFinished: _finish);
    if (_entry == OnboardingExit.createAccount) {
      return RegisterScreen(
        onSignIn: () => setState(() => _entry = OnboardingExit.signIn),
      );
    }
    return LoginScreen(
      restoring: _entry == OnboardingExit.restore,
      onCreateAccount: _entry == null
          ? null
          : () {
              OnboardingStore.instance.takeRestoreRequest();
              setState(() => _entry = OnboardingExit.createAccount);
            },
    );
  }
}
