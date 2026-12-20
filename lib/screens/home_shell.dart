import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../learning/learning_repository.dart';
import '../services/auth_service.dart';
import '../services/gated_market_data_service.dart';
import '../services/market_data_service.dart';
import '../services/persistent_market_data_service.dart';
import '../services/push_service.dart';
import '../services/tour_service.dart';
import '../onboarding/tour_content.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_bottom_nav.dart';
import '../widgets/ayre_nav_metrics.dart';
import '../widgets/ayre_tab_host.dart';
import '../widgets/spotlight_tour.dart';
import '../widgets/verification_banner.dart';
import 'daily_concept_screen.dart';
import 'home_tab.dart';
import 'learn_tab.dart';
import 'notifications_screen.dart';
import 'profile_tab.dart';
import 'weekly_reports_tab.dart';

/// The signed-in shell: four destinations, each hosting **its own
/// [Navigator]** kept mounted in a stack, so the dock (or rail)
/// stays visible on in-tab detail screens and every tab keeps its own back
/// stack while another tab is shown.
///
/// Stays on the **root** navigator (full screen, covers the dock): splash,
/// onboarding, the auth screens, sheets/dialogs and the spotlight tour.
///
/// Behaviour owned here:
///  * A1 — Android Back: sheets/dialogs/tour first, then the active tab's
///    stack, then Home, then the app exits.
///  * A2 — re-tapping the active tab pops it to its root, else scrolls to top.
///  * Deep links — a signal tap selects Home and its root; an exit/alert tap
///    opens Alerts on Home's navigator. A daily concept tap opens the concept
///    on Learn's navigator.
class HomeShell extends StatefulWidget {
  // Not const: the default service is built at runtime. Wrapped in
  // `PersistentMarketDataService` so the published research content (signals,
  // courses, notes, reports) falls back to the last on-device saved copy when
  // the backend is unreachable or the app was relaunched after being closed.
  // `GatedMarketDataService` sits outside it, so while recommendations are
  // locked nothing is requested, read from the saved copy, or written to it.
  HomeShell({super.key, MarketDataService? marketData})
    : marketData =
          marketData ??
          GatedMarketDataService(
            PersistentMarketDataService(RemoteMarketDataService()),
          );

  /// Injected so every screen can be rendered with known data in tests.
  final MarketDataService marketData;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _learnIndex = 2;
  late final _learning = LearningRepository(
    widget.marketData,
    openProduct: (reports) {
      final target = reports ? 1 : 0;
      _navKeys[target].currentState?.popUntil((route) => route.isFirst);
      _select(target);
      if (!reports) setState(() => _signalsFocusToken++);
    },
  );

  int _index = 0;
  double _tabSwipeDistance = 0;
  String _accountName = '';

  /// Bumped each time a signal notification asks to see Signals; Home scrolls
  /// the Signals section into view whenever it changes.
  int _signalsFocusToken = 0;

  /// One navigator per tab (A3) and the observers that tell the shell when a
  /// stack changed (Back handling depends on `canPop`).
  final List<GlobalKey<NavigatorState>> _navKeys = [
    for (final d in kNavDestinations)
      GlobalKey<NavigatorState>(debugLabel: 'tab-${d.label}'),
  ];
  late final List<_StackObserver> _observers = [
    for (var i = 0; i < kNavDestinations.length; i++)
      _StackObserver(_onStackChanged),
  ];

  /// One scroll controller per tab (A2), handed to the tab's list.
  final List<ScrollController> _scrollControllers = [
    for (var i = 0; i < kNavDestinations.length; i++) ScrollController(),
  ];

  bool get _androidBackRules => defaultTargetPlatform == TargetPlatform.android;

  bool get _activeTabCanPop => _navKeys[_index].currentState?.canPop() ?? false;

  @override
  void initState() {
    super.initState();
    final push = PushService.instance;
    // A notification tapped while the app was closed lands here on first
    // build; one tapped while it's running arrives through the notifier.
    // Signals live on Home (index 0) now, so a signal tap opens Home.
    if (push.consumePendingOpenSignals()) {
      _index = 0;
      _signalsFocusToken = 1;
    }
    push.openSignalsRequests.addListener(_onOpenSignalsRequested);
    push.openAlertsRequests.addListener(_onOpenAlertsRequested);
    push.openDailyConceptRequests.addListener(_onOpenDailyConceptRequested);
    // Same for an exit notification: it lands on the Alerts screen, which can
    // only be pushed once this shell has built.
    if (push.consumePendingOpenAlerts()) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAlerts());
    }
    if (push.consumePendingOpenDailyConcept()) {
      _index = _learnIndex;
      _queueDailyConcept();
    }
    // The spotlight tutorial: once automatically after the welcome pages, and
    // whenever Settings asks for a replay.
    TourService.instance.appTourRequests.addListener(_onAppTourRequested);
    TourService.instance.profileTourRequests.addListener(
      _onProfileTourRequested,
    );
    unawaited(_startPendingTour());
  }

  @override
  void dispose() {
    // A tutorial must not outlive the shell (sign-out swaps this screen for
    // Login while the overlay would still be on top of it).
    TourService.instance.appTourRequests.removeListener(_onAppTourRequested);
    TourService.instance.profileTourRequests.removeListener(
      _onProfileTourRequested,
    );
    SpotlightTour.dismiss();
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
    // Observers fire during navigation (possibly mid-build): refresh the Back
    // handling once the frame is done.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _onOpenAlertsRequested() {
    if (!mounted) return;
    if (PushService.instance.consumePendingOpenAlerts()) _openAlerts();
  }

  /// Alerts open on Home's navigator (A3), so the dock stays visible. Home is
  /// selected and returned to its root first so the push is what the person
  /// sees, whatever tab or depth they were at.
  void _openAlerts({bool retried = false}) {
    if (!mounted) return;
    final nav = _navKeys[0].currentState;
    if (nav == null) {
      if (!retried) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _openAlerts(retried: true),
        );
      }
      return;
    }
    if (_index != 0) setState(() => _index = 0);
    nav.popUntil((route) => route.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navKeys[0].currentState?.push(
        terminalRoute(builder: (_) => const NotificationsScreen()),
      );
    });
  }

  void _onOpenSignalsRequested() {
    if (!mounted) return;
    // Signals live on Home (index 0).
    if (PushService.instance.consumePendingOpenSignals()) {
      _navKeys[0].currentState?.popUntil((route) => route.isFirst);
      setState(() {
        _index = 0;
        _signalsFocusToken++;
      });
    }
  }

  void _onOpenDailyConceptRequested() {
    if (!mounted || !PushService.instance.consumePendingOpenDailyConcept()) {
      return;
    }
    _select(_learnIndex);
    _queueDailyConcept();
  }

  void _openInLearn(Widget page) {
    final navigator = _navKeys[_learnIndex].currentState;
    if (navigator == null) return;
    _select(_learnIndex);
    navigator.push(terminalRoute<void>(builder: (_) => page));
  }

  void _queueDailyConcept() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _index != _learnIndex) return;
      final nav = _navKeys[_learnIndex].currentState;
      nav?.popUntil((route) => route.isFirst);
      nav?.push(terminalRoute(builder: (_) => const DailyConceptScreen()));
    });
    // The Learn tab may already be selected when a reminder is tapped.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _select(int index) {
    if (index == _index) return;
    _tabSwipeDistance = 0;
    setState(() => _index = index);
  }

  void _finishTabSwipe(DragEndDetails details) {
    const swipeDistance = 48.0;
    const flingVelocity = 450.0;
    final distance = _tabSwipeDistance;
    _tabSwipeDistance = 0;
    final velocity = details.primaryVelocity ?? 0;
    if (distance.abs() < swipeDistance && velocity.abs() < flingVelocity) {
      return;
    }

    final swipedLeft =
        (distance.abs() >= swipeDistance ? distance : velocity) < 0;
    final leftToRight = Directionality.of(context) == TextDirection.ltr;
    final next = _index + (swipedLeft == leftToRight ? 1 : -1);
    if (next < 0 || next >= kNavDestinations.length) return;

    HapticFeedback.selectionClick();
    _select(next);
  }

  /// A2: a tap on the already-selected destination. Pops that tab to its root;
  /// if it is already there, scrolls it to the top; if it is already at the
  /// top, does nothing. User taps only: tours and notifications use [_select].
  void _onReselected(int index) {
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

  /// Returns every tab to its root. True when something was popped, so the
  /// caller can wait for the transitions before measuring anything.
  bool _returnTabsToRoot() {
    var popped = false;
    for (final key in _navKeys) {
      final nav = key.currentState;
      if (nav != null && nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
        popped = true;
      }
    }
    return popped;
  }

  Future<void> _startPendingTour() async {
    if (await TourService.instance.takePending()) await _startAppTour();
  }

  void _onAppTourRequested() => unawaited(_startAppTour());

  void _onProfileTourRequested() => unawaited(_startProfileTour());

  Future<void> _settleTourTargets() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      await WidgetsBinding.instance.endOfFrame;
    } else {
      await Future<void>.delayed(AppMotion.pageTransition);
    }
  }

  /// Switches to Profile and walks every option on it, then returns to the tab
  /// the person was on. The verification step is left out once the email is
  /// confirmed, because those rows are not on screen then.
  Future<void> _startProfileTour() async {
    await _settleTourTargets();
    if (!mounted || SpotlightTour.isActive) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    // A tab can have a detail open now (A3), so return every tab to its root
    // before anything is measured.
    if (_returnTabsToRoot()) {
      await _settleTourTargets();
      if (!mounted || SpotlightTour.isActive) return;
    }
    final origin = _index;
    final verified = AuthService.instance.currentUser?.emailVerified ?? true;
    SpotlightTour.show(
      context,
      steps: [
        for (final s in kProfileTourSteps)
          if (!s.onlyWhenUnverified || !verified)
            SpotlightStep(
              target: s.target,
              title: s.title,
              body: s.body,
              onEnter: () => _select(3),
            ),
      ],
      onClosed: (_) {
        if (mounted) _select(origin);
      },
    );
  }

  /// Walks the four tabs, switching to each so its nav item (and, on Home, the
  /// header controls) can be highlighted, then returns to the tab the person
  /// was on.
  Future<void> _startAppTour() async {
    // Let first paint, or a pop back from Settings, settle before measuring.
    await _settleTourTargets();
    if (!mounted || SpotlightTour.isActive) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    if (_returnTabsToRoot()) {
      await _settleTourTargets();
      if (!mounted || SpotlightTour.isActive) return;
    }
    final origin = _index;
    SpotlightTour.show(
      context,
      steps: [
        for (final s in buildAppTourSteps())
          SpotlightStep(
            target: s.target,
            title: s.title,
            body: s.body,
            onEnter: () => _select(s.tab),
          ),
      ],
      onClosed: (_) {
        if (mounted) _select(origin);
      },
    );
  }

  void _onAccountResolved(String name) {
    if (name == _accountName) return;
    setState(() => _accountName = name);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance.user,
      builder: (context, _) {
        final name =
            AuthService.instance.currentUser?.shownName ?? _accountName;
        return _build(context, name);
      },
    );
  }

  /// The root page of one tab. Reads the shell's live values from
  /// [_ShellScope], because a route's page is built once and would otherwise
  /// never see later changes to the active tab or the account name.
  Widget _tabRoot(int index) {
    return Builder(
      builder: (context) {
        final scope = _ShellScope.of(context);
        final controller = _scrollControllers[index];
        return switch (index) {
          0 => HomeTab(
            marketData: widget.marketData,
            onAccountResolved: _onAccountResolved,
            onOpenProfile: () => _select(3),
            onOpenReports: () => _select(1),
            active: scope.index == 0,
            signalsFocusToken: scope.signalsFocusToken,
            scrollController: controller,
          ),
          1 => WeeklyReportsTab(
            marketData: widget.marketData,
            active: scope.index == 1,
            scrollController: controller,
          ),
          _learnIndex => LearnTab(
            repository: _learning,
            active: scope.index == _learnIndex,
            scrollController: controller,
          ),
          _ => ProfileTab(
            accountName: scope.accountName,
            marketData: widget.marketData,
            scrollController: controller,
          ),
        };
      },
    );
  }

  Widget _tabNavigator(int index) {
    return Navigator(
      key: _navKeys[index],
      observers: [_observers[index]],
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        settings: settings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, _, _) => _tabRoot(index),
      ),
    );
  }

  Widget _build(BuildContext context, String name) {
    final t = context.tokens;
    final media = MediaQuery.of(context);

    // Below the pivot the floating dock; at/above it a side rail. The dock is
    // hidden while the keyboard is open so it never rides above it.
    final wide = AyreNavMetrics.usesRail(media.size.width);
    final keyboardOpen = media.viewInsets.bottom > 0;
    final showDock = !wide && !keyboardOpen;
    final clearance = showDock ? AyreNavMetrics.clearanceOf(context) : 0.0;

    final tabContent = VerificationBannerHost(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onHorizontalDragStart: keyboardOpen
            ? null
            : (_) => _tabSwipeDistance = 0,
        onHorizontalDragUpdate: keyboardOpen
            ? null
            : (details) => _tabSwipeDistance += details.primaryDelta ?? 0,
        onHorizontalDragEnd: keyboardOpen ? null : _finishTabSwipe,
        child: _TabFade(
          index: _index,
          tabs: [
            for (var i = 0; i < kNavDestinations.length; i++) _tabNavigator(i),
          ],
        ),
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
                    selectedIndex: _index,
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
      canPop: !_androidBackRules || (_index == 0 && !_activeTabCanPop),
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
                selectedIndex: _index,
                onSelected: _select,
                onReselected: _onReselected,
              )
            : null,
      ),
    );
  }
}

/// Live shell values for the tab root pages (see [_HomeShellState._tabRoot]).
class _ShellScope extends InheritedWidget {
  const _ShellScope({
    required this.index,
    required this.accountName,
    required this.signalsFocusToken,
    required super.child,
  });

  final int index;
  final String accountName;
  final int signalsFocusToken;

  static _ShellScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShellScope>()!;

  @override
  bool updateShouldNotify(_ShellScope old) =>
      old.index != index ||
      old.accountName != accountName ||
      old.signalsFocusToken != signalsFocusToken;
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

/// Crossfades the two visible tabs while keeping every navigator mounted.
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
          if (i != active && i != outgoing) tab(i),
        if (outgoing != null) tab(outgoing),
        tab(active),
      ],
    );
  }
}

/// Initials for the account, used by the Fold's Profile slot and Profile's own
/// identity block so both read as the same person.
String initialsFor(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '—';
  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first)
      .toUpperCase();
}
