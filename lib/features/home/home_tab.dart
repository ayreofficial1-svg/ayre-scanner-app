import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/notifications/notifications_screen.dart';
import 'package:ayre_scanner/features/onboarding/first_use_tip.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendation_access.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendations_gate.dart';
import 'package:ayre_scanner/features/recommendations/board/ayre_signals_section.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_avatar.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart'
    show singleLineTextWidth;
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'ayre_insight_carousel.dart';
import 'insight_note_screen.dart';

/// Home.
///
/// Order: masthead with the account greeting →
/// **Recommendations** (the analyst's published signals) → **Market Insight
/// carousel** (the analyst's hand-written desk notes). Sections are separated
/// by `sectionGap` alone. The Weekly Report has its own Reports tab.
///
/// Nothing on this screen is sourced from an exchange or market-data feed.
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.marketData,
    this.onAccountResolved,
    this.onOpenProfile,
    this.onOpenReports,
    this.active = true,
    this.signalsFocusToken = 0,
    this.scrollController,
  });

  final MarketDataService marketData;
  final ValueChanged<String>? onAccountResolved;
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

  /// Optional controller for the tab's scroll view (A2: re-tap scrolls to
  /// top). Null keeps the previous behaviour.
  final ScrollController? scrollController;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // The Market Insight carousel's source: the admin-curated desk notes
  // (`/api/insights`). Editorial content that changes a few times a day at
  // most, so it loads in `_load` and on resume after a long absence.
  DataResult<List<InsightNote>>? _notes;
  int _notesRequest = 0;
  // The signals section owns its own fetch (see [SignalsSection]); Home only
  // tracks initial progress and requests reloads through the controller.
  final SignalsSectionController _signalsController =
      SignalsSectionController();
  final GlobalKey _signalsKey = GlobalKey();
  // True from a focus request until the page has finished loading, so a layout
  // shift above the Signals section re-anchors it.
  bool _focusPending = false;
  String _accountName = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.signalsFocusToken > 0) _requestSignalsFocus();
    AppLifecycleService.instance.addListener(_onAppResumed);
  }

  /// Fired once, shortly after the app returns to the foreground. If the app
  /// was away long enough, the desk notes are reloaded.
  void _onAppResumed() {
    if (!mounted || !widget.active) return;
    if (AppLifecycleService.instance.lastAway > const Duration(minutes: 5)) {
      _load();
    }
  }

  @override
  void didUpdateWidget(HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.signalsFocusToken != widget.signalsFocusToken &&
        widget.signalsFocusToken > 0) {
      // A push can arrive with Home already mounted and no resume event.
      // If the section mounts later it makes its own initial request.
      unawaited(_signalsController.reload(silent: true));
      _requestSignalsFocus();
    }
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
    // Keep the request alive until loading has finished, then stop.
    if (!_loading) _focusPending = false;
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
    AppLifecycleService.instance.removeListener(_onAppResumed);
    _signalsController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_notesRequest;
    if (!_loading && _notes?.isFailed == true) {
      setState(() => _loading = true);
    }
    final source = _notes != null
        ? widget.marketData
        : widget.marketData.withPreview<List<InsightNote>>((saved) {
            if (!mounted || request != _notesRequest || _notes != null) return;
            // Like the recommendations above, a preview is still refreshing.
            setState(() => _notes = saved);
          });
    final notes = await source.getInsightNotes();
    if (!mounted || request != _notesRequest) return;

    final name = AuthService.instance.currentUser?.shownName ?? '';

    setState(() {
      _accountName = name;
      _notes = notes.keepingLastGood(_notes);
      _loading = false;
    });
    widget.onAccountResolved?.call(name);
    // The page above Signals has settled; re-anchor a pending focus request.
    if (_focusPending) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSignals());
    }
    // A5: no completion haptic after a refresh.
  }

  @override
  Widget build(BuildContext context) {
    final displayName =
        AuthService.instance.currentUser?.shownName ?? _accountName;

    final scroll = AyreTabScroll(
      controller: widget.scrollController,
      header: AyreMasthead.tab(
        tone: AyreMastTone.home,
        height: AppShape.mastHome,
        child: _Header(name: displayName, onOpenProfile: widget.onOpenProfile),
      ),
      onRefresh: () {
        final store = SubscriptionService.instance;
        // Retry missing prices without making public content wait for billing.
        if (RecommendationAccess.instance.isLocked &&
            store.entitlement == EntitlementState.inactive &&
            store.hasUser &&
            store.plans.isEmpty &&
            !store.busy) {
          unawaited(store.loadPlans());
        }
        return Future.wait([
          _load(),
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
              // Keep the first-use tip for when real picks are available.
              ListenableBuilder(
                listenable: RecommendationAccess.instance,
                builder: (context, _) => RecommendationAccess.instance.isUnlocked
                    ? const FirstUseTip.home()
                    : const SizedBox.shrink(),
              ),
              // Keep this destination mounted even far down the lazy list.
              SizedBox(key: _signalsKey, height: 0),
            ],
          )),
        ),
        RecommendationsGate(
          marketData: widget.marketData,
          active: widget.active,
          controller: _signalsController,
          forceColumns: 1,
          sliverWrap: wrap,
          onOpenReports: widget.onOpenReports,
        ),
      ],
      children: [
        // An empty desk omits the card *and* its gap, so Home doesn't end
        // in a hole; loading and failed still show their own states.
        if (_showsInsights) ...[
          const SizedBox(height: AppSpace.sectionGap),
          // This lazy row can remount on every visit to the bottom of Home.
          // Keep it steady while scrolling, including the loading placeholder.
          _InsightSection(
            result: _notes,
            loading: _loading,
            onReadMore: _openInsight,
            onRetry: _load,
          ),
        ],
      ],
    );
    final access = RecommendationAccess.instance;
    final store = SubscriptionService.instance;
    return ColoredBox(
      color: context.tokens.background,
      child: ListenableBuilder(
        listenable: Listenable.merge([access, _signalsController, store]),
        child: scroll,
        builder: (context, child) => AyreLoadingFrame(
          loading:
              widget.active &&
              (_loading ||
                  access.isResolving ||
                  (access.isLocked &&
                      store.operation == SubscriptionOperation.loadingPlans) ||
                  (access.isUnlocked && _signalsController.loading)),
          semanticsLabel: 'Updating Home',
          child: child!,
        ),
      ),
    );
  }

  /// False only when the desk answered with nothing to show.
  bool get _showsInsights {
    if (_loading) return true;
    final notes = _notes;
    if (notes == null || notes.isFailed) return true;
    return notes.isReady && notes.value!.isNotEmpty;
  }

  void _openInsight(InsightNote note) {
    Navigator.of(
      context,
    ).push(terminalRoute(builder: (_) => InsightNoteScreen(note: note)));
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

// ─── Market Insight ────────────────────────────────────────────────────────

/// The carousel's loading / failed / ready states. An empty desk never gets
/// here — `HomeTab` omits the whole section instead.
class _InsightSection extends StatelessWidget {
  const _InsightSection({
    required this.result,
    required this.loading,
    required this.onReadMore,
    required this.onRetry,
  });

  final DataResult<List<InsightNote>>? result;
  final bool loading;
  final ValueChanged<InsightNote> onReadMore;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final r = result;
    if (r == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel(label: 'Market insight'),
          Semantics(
            label: 'Loading market insights',
            liveRegion: true,
            child: const AyreInsightSkeleton(),
          ),
        ],
      );
    }

    if (r.isFailed) {
      return StatePanel.failed(
        headline: 'Couldn’t load Market insight',
        message: 'Pull down to try again.',
        compact: true,
        onRetry: onRetry,
        retrying: loading,
      );
    }

    final notes = r.value;
    if (notes == null || notes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(label: 'Market insight'),
        if (!loading && r.stale) ...[
          Text(
            'Showing saved insights. Pull down to refresh.',
            style: AppTypo.hint(context.tokens, color: context.tokens.neutralText),
          ),
          const SizedBox(height: AppSpace.s8),
        ],
        AyreInsightCarousel(notes: notes, onReadMore: onReadMore),
      ],
    );
  }
}
