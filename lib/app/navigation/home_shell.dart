import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';

import 'package:ayre_scanner/app/testing/app_tutorial.dart';
import 'package:ayre_scanner/data/market/gated_market_data_service.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/persistent_market_data_service.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/authentication/widgets/verification_banner.dart';
import 'package:ayre_scanner/features/home/home_tab.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/screens/daily_concept_screen.dart';
import 'package:ayre_scanner/features/learning/screens/learn_tab.dart';
import 'package:ayre_scanner/features/notifications/notifications_screen.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/features/recommendations/board/opening_signals.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_store.dart';
import 'package:ayre_scanner/features/profile/profile_tab.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/screens/paywall_screen.dart';
import 'package:ayre_scanner/features/subscriptions/screens/subscription_status_screen.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_config.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/features/weekly_reports/weekly_reports_tab.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_host.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'ayre_bottom_nav.dart';

/// The signed-in shell: four destinations, each hosting **its own
/// [Navigator]** kept mounted in a stack, so the dock (or rail)
/// stays visible on in-tab detail screens and every tab keeps its own back
/// stack while another tab is shown.
///
/// Stays on the **root** navigator (full screen, covers the dock): splash,
/// onboarding, the auth screens, sheets and dialogs.
///
/// Behaviour owned here:
///  * A1 — Android Back: sheets/dialogs first, then the active tab's
///    stack, then Home, then the app exits.
///  * A2 — re-tapping the active tab pops it to its root, else scrolls to top.
///  * Deep links — a signal tap selects Home and its root; an exit/alert tap
///    opens Alerts on Home's navigator. A daily concept tap opens the concept
///    on Learn's navigator.
class HomeShell extends StatefulWidget {
  // Keep the gate outside persistence so locked screens never read saved picks.
  static const defaultMarketData = GatedMarketDataService(
    PersistentMarketDataService(RemoteMarketDataService()),
  );

  const HomeShell({super.key, MarketDataService? marketData, this.openingSignals})
    : marketData = marketData ?? defaultMarketData;

  final OpeningSignals? openingSignals;

  /// Injected so every screen can be rendered with known data in tests.
  final MarketDataService marketData;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _learnIndex = 2;
  late final _learning = LearningRepository(
    openProduct: (reports) {
      final target = reports ? 1 : 0;
      _navKeys[target].currentState?.popUntil((route) => route.isFirst);
      _select(target);
      if (!reports) {
        setState(() {
          _signalKey = null;
          _signalsFocusToken++;
        });
      }
    },
  );

  int _index = 0;
  bool _planHandoff = false;
  bool _planInterrupted = false;
  bool _notificationPromptQueued = false;

  /// Bumped each time a signal notification asks to see Signals; Home scrolls
  /// the Signals section into view whenever it changes.
  int _signalsFocusToken = 0;
  String? _signalKey;

  /// Only the Home stack can change whether Android Back exits the shell.
  /// Other stacks are consulted on demand, without rebuilding all four
  /// navigators on each lesson push or replacement.
  final List<GlobalKey<NavigatorState>> _navKeys = [
    for (final d in kNavDestinations)
      GlobalKey<NavigatorState>(debugLabel: 'tab-${d.label}'),
  ];
  late final _homeObserver = _StackObserver(_onStackChanged);
  bool _stackCheckQueued = false;
  bool _homeCanPopAtBuild = false;

  // Measured with this state's inherited text, locale and window settings.
  // A tab selection or a route push does not change any label dimensions.
  AyreDockLayout? _dockLayout;
  AyreRailLayout? _railLayout;

  late final _learnObserver = _LessonReturnObserver((origin) {
    if (mounted && _index == _learnIndex) _select(origin);
  });
  // Each root subscribes to _ShellScope. Reuse the navigators themselves
  // through selection, keyboard and theme changes.
  final _tabsKey = GlobalKey(debugLabel: 'visited-tabs');
  late final _tabs = List<Widget>.generate(
    kNavDestinations.length,
    _tabNavigator,
    growable: false,
  );

  /// One scroll controller per tab (A2), handed to the tab's list.
  final List<ScrollController> _scrollControllers = [
    for (var i = 0; i < kNavDestinations.length; i++) ScrollController(),
  ];

  bool get _androidBackRules => defaultTargetPlatform == TargetPlatform.android;

  bool get _activeTabCanPop => _navKeys[_index].currentState?.canPop() ?? false;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
    final push = PushService.instance;
    // A notification tapped while the app was closed lands here on first
    // build; one tapped while it's running arrives through the notifier.
    // Signals live on Home (index 0) now, so a signal tap opens Home.
    final signal = push.consumePendingOpenSignals();
    if (signal != null) {
      _signalKey = signal.key;
      _index = 0;
      _signalsFocusToken = 1;
    }
    push.openSignalsRequests.addListener(_onOpenSignalsRequested);
    push.openAlertsRequests.addListener(_onOpenAlertsRequested);
    push.openDailyConceptRequests.addListener(_onOpenDailyConceptRequested);
    // Same for an exit notification: it lands on the Alerts screen, which can
    // only be pushed once this shell has built.
    final openingAlerts = push.consumePendingOpenAlerts();
    if (openingAlerts) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAlerts());
    }
    if (push.consumePendingOpenDailyConcept()) {
      _index = _learnIndex;
      _queueDailyConcept();
    }
    final plan = OnboardingStore.instance.takePlanChoice();
    final restore = OnboardingStore.instance.takeRestoreRequest();
    final canOpen = !openingAlerts && _index == 0 && _signalsFocusToken == 0;
    if (restore && canOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
        Navigator.of(context, rootNavigator: true).push(
          terminalRoute<void>(
            builder: (_) => const SubscriptionStatusScreen(restoreFirst: true),
          ),
        );
      });
    } else if (plan != null && canOpen) {
      _planHandoff = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openRequestedPlan(plan));
      });
    }
  }

  void _invalidateNavigationLayout() {
    _dockLayout = null;
    _railLayout = null;
  }

  void _onFontsChanged() => setState(_invalidateNavigationLayout);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _invalidateNavigationLayout();
    if (_planHandoff && ModalRoute.isCurrentOf(context) == false) {
      _planInterrupted = true;
    }
  }

  // AccountSession starts the entitlement lookup before Home mounts. The
  // locked card may also have started loading this account's fresh plans.
  Future<bool> _waitForPlan(SubscriptionService store) async {
    final ready = Completer<bool>();
    void check() {
      if (ready.isCompleted) return;
      if (!store.hasUser ||
          store.entitlement == EntitlementState.active ||
          store.entitlement == EntitlementState.pending ||
          (store.entitlement == EntitlementState.inactive && !store.busy)) {
        ready.complete(true);
      }
    }

    if (!store.busy) unawaited(store.loadPlans());
    store.addListener(check);
    try {
      check();
      return await ready.future.timeout(
        kEntitlementResolveTimeout,
        onTimeout: () => false,
      );
    } finally {
      store.removeListener(check);
    }
  }

  Future<void> _openRequestedPlan(PlanChoice choice) async {
    final store = SubscriptionService.instance;
    final uid = AuthService.instance.currentUser?.uid;
    bool canPresent() =>
        mounted &&
        !_planInterrupted &&
        _index == 0 &&
        _signalsFocusToken == 0 &&
        !_activeTabCanPop &&
        ModalRoute.isCurrentOf(context) == true &&
        uid != null &&
        AuthService.instance.currentUser?.uid == uid &&
        store.hasUser &&
        store.entitlement != EntitlementState.active &&
        store.entitlement != EntitlementState.pending;

    try {
      if (!canPresent()) return;
      final ready = await _waitForPlan(store);
      if (!mounted || !canPresent()) return;
      if (ready &&
          store.entitlement == EntitlementState.inactive &&
          !store.busy) {
        await PaywallScreen.open(context, onboardingChoice: choice);
        return;
      }
      await ScaffoldMessenger.of(context)
          .showSnackBar(
            const SnackBar(
              content: Text(
                'Couldn’t check your plan. Try again later from View plans.',
              ),
            ),
            snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
          )
          .closed;
    } finally {
      // Dismissing checkout should not lead into a prompt for paid alerts.
      if (mounted &&
          store.entitlement != EntitlementState.active &&
          OnboardingStore.instance.notificationsIntent) {
        unawaited(OnboardingStore.instance.clearNotificationsIntent());
      }
      if (mounted) setState(() => _planHandoff = false);
    }
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    PushService.instance.openSignalsRequests.removeListener(
      _onOpenSignalsRequested,
    );
    PushService.instance.openAlertsRequests.removeListener(
      _onOpenAlertsRequested,
    );
    PushService.instance.openDailyConceptRequests.removeListener(
      _onOpenDailyConceptRequested,
    );
    _learning.dispose();
    for (final c in _scrollControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onStackChanged() {
    // A popUntil may send several notifications in the same frame. Only
    // crossing the root boundary affects Back and the verification banner.
    if (_stackCheckQueued) return;
    _stackCheckQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _stackCheckQueued = false;
      if (!mounted || _index != 0) return;
      final canPop = _activeTabCanPop;
      if (_planHandoff && canPop) _planInterrupted = true;
      if (canPop != _homeCanPopAtBuild) setState(() {});
    });
  }

  int? _tourTab;
  final _settingsRow = GlobalKey();

  Future<void> _previewTutorial() async {
    if (_tourTab != null) return;
    try {
      final finished = await showAppTutorial(
        context,
        showTab: (tab) {
          if (!mounted) return;
          setState(() => _tourTab = tab);
          if (tab == 3) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final row = _settingsRow.currentContext;
              if (row != null) Scrollable.ensureVisible(row, alignment: .15);
            });
          }
        },
      );
      // Only a completed tour leaves Help. Skip and system Back restore it.
      if (mounted && finished && _index == 3) {
        await _navKeys[3].currentState?.maybePop();
      }
    } finally {
      if (mounted) setState(() => _tourTab = null);
    }
  }

  void _onOpenAlertsRequested() {
    if (!mounted) return;
    if (PushService.instance.consumePendingOpenAlerts()) _openAlerts();
  }

  /// Alerts open on Home's navigator (A3), so the dock stays visible. Home is
  /// selected without discarding a detail the reader has already opened.
  void _openAlerts({bool retried = false}) {
    if (!mounted) return;
    if (_planHandoff) _planInterrupted = true;
    _select(0);
    final nav = _navKeys[0].currentState;
    if (nav == null) {
      if (!retried) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _openAlerts(retried: true),
        );
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navKeys[0].currentState?.push(
        terminalRoute(builder: (_) => const NotificationsScreen()),
      );
    });
  }

  void _onOpenSignalsRequested() {
    if (!mounted) return;
    final request = PushService.instance.consumePendingOpenSignals();
    if (request == null) return;
    final nav = _navKeys[0].currentState;
    _select(0);
    if (nav != null && nav.canPop()) {
      nav.pushNamed<void>(NotificationsScreen.pickRoute, arguments: request.key);
      return;
    }
    setState(() {
      _signalKey = request.key;
      _signalsFocusToken++;
    });
  }

  void _onOpenDailyConceptRequested() {
    if (!mounted || !PushService.instance.consumePendingOpenDailyConcept()) {
      return;
    }
    _openInLearn(const DailyConceptScreen());
  }

  // A contextual lesson is a detour. Back should reveal the original week,
  // alert or card, with both tabs' scroll positions and nested routes intact.
  void _openInLearn(Widget page) {
    final origin = _index;
    _select(_learnIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _index != _learnIndex) return;
      final nav = _navKeys[_learnIndex].currentState;
      if (nav == null) return;
      final route = terminalRoute<void>(builder: (_) => page);
      if (origin != _learnIndex) _learnObserver.origins[route] = origin;
      nav.push(route);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _queueDailyConcept() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _index != _learnIndex) return;
      final nav = _navKeys[_learnIndex].currentState;
      nav?.push(terminalRoute(builder: (_) => const DailyConceptScreen()));
    });
    // The Learn tab may already be selected when a reminder is tapped.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _select(int index) {
    if (index == _index) return;
    if (_planHandoff) _planInterrupted = true;
    setState(() => _index = index);
  }

  /// A2: a tap on the already-selected destination. Pops that tab to its root;
  /// if it is already there, scrolls it to the top; if it is already at the
  /// top, does nothing. User taps only: notifications use [_select].
  void _onReselected(int index) {
    if (index == _learnIndex) _learnObserver.origins.clear();
    final nav = _navKeys[index].currentState;
    if (nav != null && nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
      return;
    }
    final controller = _scrollControllers[index];
    if (!controller.hasClients) return;
    final position = controller.positions.first;
    if (position.pixels <= 0.5) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpTo(0);
    } else {
      controller.animateTo(
        0,
        duration: AppMotion.pageTransition,
        curve: AppMotion.ease,
      );
    }
  }

  /// A1 (Android only): reached when system Back is not consumed by anything
  /// above the shell. Unwinds the active tab's stack, then goes Home. (When on
  /// Home with nothing to pop, [PopScope] lets the app exit.)
  void _onBack() {
    final nav = _navKeys[_index].currentState;
    if (nav != null && nav.canPop()) {
      unawaited(nav.maybePop());
      return;
    }
    if (_index != 0) _select(0);
  }

  Future<void> _explainNotifications() async {
    final store = OnboardingStore.instance;
    final push = PushService.instance;
    final uid = AuthService.instance.currentUser?.uid;
    if (!mounted ||
        uid == null ||
        !store.notificationsIntent ||
        SubscriptionService.instance.entitlement != EntitlementState.active ||
        !push.available ||
        _index != 0 ||
        _activeTabCanPop ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    unawaited(store.clearNotificationsIntent());
    final proceed = await showAyreSheet<bool>(
      context: context,
      builder: (context) => AyreSheet(
        title: 'Recommendation alerts',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "We’ll tell you when a new recommendation is published. "
              'Allow notifications on the next screen.',
              style: AppTypo.reading(context.tokens),
            ),
            const SizedBox(height: AppSpace.s21),
            AyreButton(
              label: 'Continue',
              onPressed: () => Navigator.pop(context, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
    if (!mounted ||
        proceed != true ||
        AuthService.instance.currentUser?.uid != uid) {
      return;
    }
    await push.setEnabledFromSettings(true);
  }

  @override
  Widget build(BuildContext context) {
    if (AyreNavMetrics.usesRail(MediaQuery.sizeOf(context).width)) {
      _railLayout ??= AyreNavMetrics.railLayoutOf(context);
    } else {
      _dockLayout ??= AyreNavMetrics.dockLayoutOf(context);
    }

    return ListenableBuilder(
      listenable: AuthService.instance.user,
      builder: (context, _) {
        final name = AuthService.instance.currentUser?.shownName ?? '';
        // The keyboard animates through many inset values. Keep the same
        // shell child until the dock actually changes visibility.
        final closed = Builder(
          builder: (context) => _build(context, name, keyboardOpen: false),
        );
        final open = Builder(
          builder: (context) => _build(context, name, keyboardOpen: true),
        );
        return Builder(
          builder: (context) =>
              MediaQuery.viewInsetsOf(context).bottom > 0 ? open : closed,
        );
      },
    );
  }

  /// The root page of one tab. Reads the shell's live values from
  /// [_ShellScope], because a route's page is built once and would otherwise
  /// never see later changes to the active tab or the account name.
  Widget _tabRoot(int index, {bool preview = false}) {
    return Builder(
      builder: (context) {
        // Profile needs the name but has no active-tab work. Detail routes
        // opened from Profile still subscribe to their own tab below.
        final scope = _ShellScope.of(
          context,
          index == 3 ? _ShellScope.accountOnly : index,
        );
        final controller = preview ? null : _scrollControllers[index];
        return switch (index) {
          0 => HomeTab(
            marketData: widget.marketData,
            accountName: scope.accountName,
            openingSignals: preview ? null : widget.openingSignals,
            onOpenProfile: () => _select(3),
            onOpenReports: () => _select(1),
            active: preview ||
                (scope.index == 0 && ModalRoute.isCurrentOf(context) == true),
            signalsFocusToken: preview ? 0 : scope.signalsFocusToken,
            signalKey: _signalKey,
            scrollController: controller,
          ),
          1 => WeeklyReportsTab(
            marketData: widget.marketData,
            active: preview || scope.index == 1,
            scrollController: controller,
          ),
          _learnIndex => LearnTab(
            active: preview || scope.index == _learnIndex,
            scrollController: controller,
          ),
          _ => ProfileTab(
            accountName: scope.accountName,
            marketData: widget.marketData,
            onPreviewTutorial: _previewTutorial,
            onOpenReports: () => _select(1),
            settingsKey: preview ? _settingsRow : null,
            scrollController: controller,
          ),
        };
      },
    );
  }

  Widget _tabNavigator(int index) {
    return Navigator(
      key: _navKeys[index],
      observers: [
        if (index == 0) _homeObserver,
        if (index == _learnIndex) _learnObserver,
      ],
      onGenerateRoute: (settings) {
        // A history link belongs to the stack it came from, including
        // Profile. Returning should reveal that same list and scroll offset.
        if (settings.name == NotificationsScreen.pickRoute) {
          return terminalRoute<void>(
            settings: settings,
            builder: (context) => HomeTab(
              marketData: widget.marketData,
              accountName: '',
              fromAlert: true,
              active: _ShellScope.of(context, index).index == index &&
                  ModalRoute.isCurrentOf(context) == true,
              signalKey: settings.arguments as String?,
              onOpenReports: () => _select(1),
            ),
          );
        }
        return PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => _tabRoot(index),
        );
      },
    );
  }

  Widget _build(BuildContext context, String name, {required bool keyboardOpen}) {
    final t = context.tokens;

    // Below the pivot the floating dock; at/above it a side rail. The dock is
    // hidden while the keyboard is open so it never rides above it.
    final wide = _railLayout != null;
    final showDock = !wide && !keyboardOpen;
    final clearance = showDock
        ? AyreNavMetrics.barHeightFor(
            labelHeight: _dockLayout!.labelHeight,
            bottomInset: MediaQuery.viewPaddingOf(context).bottom,
          )
        : 0.0;
    if (_index == 0) _homeCanPopAtBuild = _activeTabCanPop;

    // Wait until Home is visible. A cold-start notification can open a
    // detail or Learn first. No drag recognizer competes with those pages.
    if (!_notificationPromptQueued && !_planHandoff &&
        _index == 0 && OnboardingStore.instance.notificationsIntent) {
      _notificationPromptQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_explainNotifications().whenComplete(() {
          _notificationPromptQueued = false;
        }));
      });
    }
    final tabContent = VerificationBannerHost(
      showBanner: _tourTab == null && (_index != 0 || _homeCanPopAtBuild),
      key: _tabsKey,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: _tourTab != null,
            child: TickerMode(
              enabled: _tourTab == null,
              child: _TabFade(index: _index, tabs: _tabs),
            ),
          ),
          if (_tourTab case final tab?)
            KeyedSubtree(
              key: ValueKey(tab),
              child: _tabRoot(tab, preview: true),
            ),
        ],
      ),
    );

    final body = _ShellScope(
      index: _index,
      accountName: name,
      signalsFocusToken: _signalsFocusToken,
      child: AyreTabHost(
        clearance: clearance,
        child: wide
            ? Row(
                children: [
                  AyreNavRail(
                    layout: _railLayout,
                    selectedIndex: _tourTab ?? _index,
                    onSelected: _select,
                    onReselected: _onReselected,
                  ),
                  Expanded(child: tabContent),
                ],
              )
            : tabContent,
      ),
    );

    return PopScope(
      // Android only: Back may leave the app only from Home with nothing to
      // pop; otherwise `_onBack` unwinds the tab, then goes Home.
      canPop: !_androidBackRules || (_index == 0 && !_homeCanPopAtBuild),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onBack();
      },
      child: Scaffold(
        backgroundColor: t.background,
        extendBody: !wide,
        // Pushed screens own their keyboard handling; the shell must not also
        // lift the dock.
        resizeToAvoidBottomInset: false,
        body: LearningScope(
          repository: _learning,
          openInLearn: _openInLearn,
          child: body,
        ),
        bottomNavigationBar: showDock
            ? AyreBottomNav(
                layout: _dockLayout,
                selectedIndex: _tourTab ?? _index,
                onSelected: _select,
                onReselected: _onReselected,
              )
            : null,
      ),
    );
  }
}

/// Live shell values for the tab root pages (see [_HomeShellState._tabRoot]).
class _ShellScope extends InheritedModel<int> {
  const _ShellScope({
    required this.index,
    required this.accountName,
    required this.signalsFocusToken,
    required super.child,
  });

  final int index;
  final String accountName;
  final int signalsFocusToken;

  static const accountOnly = -1;

  static _ShellScope of(BuildContext context, int aspect) =>
      InheritedModel.inheritFrom<_ShellScope>(context, aspect: aspect)!;

  @override
  bool updateShouldNotify(_ShellScope old) =>
      old.index != index ||
      old.accountName != accountName ||
      old.signalsFocusToken != signalsFocusToken;

  // Do not rebuild all previously visited roots on every tab switch.
  @override
  bool updateShouldNotifyDependent(_ShellScope old, Set<int> tabs) =>
      (index != old.index && (tabs.contains(index) || tabs.contains(old.index))) ||
      (tabs.contains(0) && old.signalsFocusToken != signalsFocusToken) ||
      ((tabs.contains(0) || tabs.contains(accountOnly)) &&
          old.accountName != accountName);
}

/// A lesson can replace itself with its path or next lesson. That completes
/// the original push Future, but only a real Back should restore the source.
class _LessonReturnObserver extends NavigatorObserver {
  _LessonReturnObserver(this.onReturn);

  final ValueChanged<int> onReturn;
  final origins = <Route<dynamic>, int>{};

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final origin = origins.remove(oldRoute);
    if (newRoute != null && origin != null) origins[newRoute] = origin;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final origin = origins.remove(route);
    if (origin != null) onReturn(origin);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    origins.remove(route);
  }
}

/// Reports every change to a tab navigator's stack.
class _StackObserver extends NavigatorObserver {
  _StackObserver(this._onChanged);

  final VoidCallback _onChanged;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onChanged();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onChanged();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onChanged();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _onChanged();
}

/// Crossfades the two visible tabs while retaining visited navigators.
class _TabFade extends StatefulWidget {
  const _TabFade({required this.index, required this.tabs});

  final int index;
  final List<Widget> tabs;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  int? _outgoingIndex;
  late final _visited = <int>{widget.index};

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.tabFade)
      ..value = 1.0
      ..addStatusListener(_onFadeStatus);
    _opacity = _controller.drive(CurveTween(curve: AppMotion.easeInOut));
  }

  void _onFadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _outgoingIndex != null) {
      setState(() => _outgoingIndex = null);
    }
  }

  void _finishFade() {
    _outgoingIndex = null;
    _controller.value = 1;
  }

  @override
  void didUpdateWidget(_TabFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    _visited.add(widget.index);
    if (oldWidget.index == widget.index) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _finishFade();
      return;
    }

    final progress = _controller.value;
    final returning = widget.index == _outgoingIndex;
    // Reversing a fade preserves its blend. For a third tab, start over the
    // more visible of the two screens.
    if (returning || progress >= 0.5 || _outgoingIndex == null) {
      _outgoingIndex = oldWidget.index;
    }
    _controller.forward(from: returning ? 1 - progress : 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _finishFade();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.index;
    final outgoing = _outgoingIndex;
    final background = context.tokens.background;

    Widget tab(int index) {
      final selected = index == active;
      return Offstage(
        key: ValueKey(index),
        offstage: !selected && index != outgoing,
        child: IgnorePointer(
          ignoring: !selected,
          child: ExcludeSemantics(
            excluding: !selected,
            child: ExcludeFocus(
              excluding: !selected,
              child: TickerMode(
                enabled: selected,
                child: FadeTransition(
                  opacity: selected ? _opacity : kAlwaysCompleteAnimation,
                  child: ColoredBox(
                    color: background,
                    child: widget.tabs[index],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.tabs.length; i++)
          if (_visited.contains(i) && i != active && i != outgoing) tab(i),
        if (outgoing != null) tab(outgoing),
        tab(active),
      ],
    );
  }
}
