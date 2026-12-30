part of 'app.dart';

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
    required this.openingSignals,
    required this.retryAccount,
  });

  final ValueNotifier<_AccountState> accountState;
  final OpeningSignals openingSignals;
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
              _AccountState.ready => HomeShell(openingSignals: openingSignals),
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
