import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/features/authentication/widgets/verification_banner.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/notifications_screen.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendation_access.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendations_gate.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/recommendations/board/opening_signals.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_avatar.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart'
    show singleLineTextWidth;
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Home shows the account greeting and published recommendations.
///
/// Nothing on this screen is sourced from an exchange or market-data feed.
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.marketData,
    required this.accountName,
    this.onOpenProfile,
    this.onOpenReports,
    this.active = true,
    this.signalsFocusToken = 0,
    this.signalKey,
    this.fromAlert = false,
    this.openingSignals,
    this.scrollController,
  });

  final MarketDataService marketData;
  final String accountName;
  final VoidCallback? onOpenProfile;

  /// Switches the shell to the Reports tab (the locked Recommendations area
  /// links to the Weekly Report).
  final VoidCallback? onOpenReports;

  /// Whether this tab is the one currently showing in the shell's
  /// [IndexedStack]. The tab stays mounted (and its state preserved) while on
  /// another tab; the Recommendations section uses this to skip reloads while
  /// off screen.
  final bool active;

  /// Changes whenever something (a signal notification) asks Home to bring the
  /// Signals section into view. Zero means no request.
  final int signalsFocusToken;
  final String? signalKey;

  /// When Home already has a page open, keep it beneath a focused board.
  final bool fromAlert;
  final OpeningSignals? openingSignals;

  /// Optional controller for the tab's scroll view (A2: re-tap scrolls to
  /// top). Null keeps the previous behaviour.
  final ScrollController? scrollController;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // The signals section owns its own fetch (see [SignalsSection]); Home only
  // tracks initial progress and requests reloads through the controller.
  late final _signalsController =
      SignalsSectionController(opening: widget.openingSignals);
  final GlobalKey _signalsKey = GlobalKey();
  // True from a focus request until the page has finished loading, so a layout
  // shift above the Signals section re-anchors it.
  bool _focusPending = false;

  @override
  void initState() {
    super.initState();
    _signalsController.addListener(_onSignalsLoaded);
    if (widget.signalsFocusToken > 0) _requestSignalsFocus();
  }

  void _onSignalsLoaded() {
    if (_focusPending) _requestSignalsFocus();
  }

  @override
  void didUpdateWidget(HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.signalsFocusToken != widget.signalsFocusToken &&
        widget.signalsFocusToken > 0) {
      // Activating Home already requests the feed. Only refresh explicitly
      // when a tap lands on a board that was already active.
      if (oldWidget.active && widget.active && !_signalsController.loading) {
        unawaited(_refreshAndFocus(widget.signalsFocusToken));
      } else {
        if (oldWidget.active && widget.active &&
            _signalsController.readPredatesAlert) {
          // The first reply could predate the tapped pick. Keep the existing
          // initial-load focus listener and replace only that older request.
          unawaited(_signalsController.reload(silent: true));
        }
        _requestSignalsFocus();
      }
    }
  }

  Future<void> _refreshAndFocus(int token) async {
    await _signalsController.reload(silent: true);
    if (mounted && widget.active && widget.signalsFocusToken == token) {
      _requestSignalsFocus();
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  Future<void> _focusPick(String key, int token) async {
    final found = await _signalsController.focusSignal(key);
    if (!mounted || !widget.active || token != widget.signalsFocusToken ||
        !RecommendationAccess.instance.isUnlocked || found) {
      return;
    }
    final heading = _signalsKey.currentContext;
    if (heading != null && heading.mounted) {
      await Scrollable.ensureVisible(heading);
    }
    if (!mounted || !widget.active) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This pick is unavailable on the current board.')),
    );
  }

  void _requestSignalsFocus() {
    _focusPending = true;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToSignals(retry: true),
    );
  }

  /// Brings the Signals section into view. Safe to call repeatedly. If the
  /// section isn't built yet it retries once on the next frame, then gives up
  /// silently.
  void _scrollToSignals({bool retry = false}) {
    if (!mounted || !_focusPending || !widget.active) return;
    final target = _signalsKey.currentContext;
    if (target == null) {
      if (retry) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSignals());
      }
      return;
    }
    // A notification may arrive before the board's first response.
    _focusPending =
        !RecommendationAccess.instance.isLocked && _signalsController.loading;
    final key = widget.signalKey;
    if (!_focusPending && key != null && RecommendationAccess.instance.isUnlocked) {
      unawaited(_focusPick(key, widget.signalsFocusToken));
      return;
    }
    Scrollable.ensureVisible(
      target,
      // The Home mast scrolls away, leaving the heading at the top.
      alignment: 0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.pageTransition,
      curve: AppMotion.ease,
    );
  }

  @override
  void dispose() {
    _signalsController.removeListener(_onSignalsLoaded);
    _signalsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scroll = AyreTabScroll(
      controller: widget.scrollController,
      header: widget.fromAlert ? null : AyreMasthead.tab(
        tone: AyreMastTone.home,
        height: AppShape.mastHome,
        child: ListenableBuilder(
          listenable: AppLifecycleService.instance,
          builder: (context, _) => _Header(
            name: widget.accountName,
            onOpenProfile: widget.onOpenProfile,
          ),
        ),
      ),
      onRefresh: () {
        final store = SubscriptionService.instance;
        // Retry missing plan prices without delaying the recommendations fetch.
        if (RecommendationAccess.instance.isLocked &&
            store.entitlement == EntitlementState.inactive &&
            store.hasUser &&
            store.plans.isEmpty &&
            !store.busy) {
          unawaited(store.loadPlans());
        }
        return Future.wait([
          _signalsController.reload(silent: true),
          store.refresh().catchError((Object _) {}),
        ]);
      },
      leadingSlivers: (wrap) => [
        SliverToBoxAdapter(
          child: wrap(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.s13),
              if (!widget.fromAlert) const HomeVerificationBanner(),
              // Keep this destination mounted even far down the lazy list.
              SizedBox(key: _signalsKey, height: 0),
            ],
          )),
        ),
        RecommendationsGate(
          marketData: widget.marketData,
          active: widget.active,
          controller: _signalsController,
          onlySignalKey: widget.fromAlert ? widget.signalKey : null,
          forceColumns: 1,
          sliverWrap: wrap,
          onOpenReports: widget.onOpenReports,
        ),
      ],
      children: const [],
    );
    final access = RecommendationAccess.instance;
    final store = SubscriptionService.instance;
    final board = ColoredBox(
      color: context.tokens.background,
      child: ListenableBuilder(
        listenable: Listenable.merge([access, _signalsController, store]),
        child: scroll,
        builder: (context, child) => AyreLoadingFrame(
          loading:
              widget.active &&
              (access.isResolving ||
                  (access.isLocked &&
                      store.operation == SubscriptionOperation.loadingPlans) ||
                  (access.isUnlocked && _signalsController.loading)),
          semanticsLabel: 'Updating Home',
          child: child!,
        ),
      ),
    );
    if (!widget.fromAlert) return board;
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AyrePageHeader(title: 'Stock update'),
            Expanded(child: board),
          ],
        ),
      ),
    );
  }
}

// ─── Header ────────────────────────────────────────────────────────────────

/// Time-of-day salutation from the device clock. Local time, three buckets —
/// there's no server-side notion of the user's morning to defer to.
String _greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.onOpenProfile});

  final String name;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final mast = t.mastHome;
    final resolved = name.trim();
    final now = DateTime.now();
    final date = formatDisplayDate(now);
    const brand = 'investee';
    const brandMarkWidth = 23.0;
    final brandStyle = AppTypo.display(
      fontSize: 22,
      height: 1,
      color: mast.ink,
    );
    final wordmark = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/brand/investee_mark_on_dark.png',
          width: brandMarkWidth,
          height: 17,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: AppSpace.s8),
        Flexible(
          child: Text(brand, semanticsLabel: 'Investee', style: brandStyle),
        ),
      ],
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListenableBuilder(
          listenable: NotificationLog.instance,
          builder: (context, _) {
            final unread = NotificationLog.instance.hasUnread;
            return MastIconButton(
              key: const ValueKey<String>('tutorial-home-alerts'),
              tone: AyreMastTone.home,
              filled: true,
              semanticLabel: unread ? 'Alert history, unread' : 'Alert history',
              onTap: () {
                Navigator.of(context).push(
                  terminalRoute(builder: (_) => const NotificationsScreen()),
                );
              },
              child: SizedBox.expand(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const AyreIcon(AyreGlyph.bell, size: 20, filled: true),
                    if (unread)
                      PositionedDirectional(
                        top: 9,
                        end: 10,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.highlight,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox.square(dimension: 9),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(width: AppSpace.xxs),
        _AccountControl(name: resolved, onTap: onOpenProfile),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final brandWidth =
                brandMarkWidth +
                AppSpace.s8 +
                singleLineTextWidth(context, brand, brandStyle);
            const controlsWidth = 2 * AppSpace.minTarget + AppSpace.xxs;
            if (brandWidth + AppSpace.s8 + controlsWidth <=
                constraints.maxWidth) {
              return Row(
                children: [
                  Expanded(child: wordmark),
                  const SizedBox(width: AppSpace.s8),
                  controls,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                wordmark,
                const SizedBox(height: AppSpace.xxs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: controls,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.s8),
        Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greetingFor(now),
                style: AppTypo.subtitle(t, color: mast.muted),
              ),
              if (resolved.isNotEmpty) ...[
                const SizedBox(height: 3),
                AyreText(resolved, style: AppTypo.homeName(t, color: mast.ink)),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xxs),
        AyreText(
          date,
          textAlign: TextAlign.start,
          style: AppTypo.ui(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: mast.muted,
          ),
        ),
      ],
    );
  }
}

class _AccountControl extends StatelessWidget {
  const _AccountControl({required this.name, required this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Profile',
      onTap: onTap,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        borderRadius: AppRadius.circle,
        focusColor: context.tokens.mastHome.ink,
        child: SizedBox.square(
          dimension: AppSpace.minTarget,
          child: Center(
            child: AyreAvatar(initials: initialsFor(name), home: true),
          ),
        ),
      ),
    );
  }
}
