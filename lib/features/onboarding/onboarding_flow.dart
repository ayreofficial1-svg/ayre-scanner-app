import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/features/authentication/screens/register_screen.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_logo.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'onboarding_pages.dart';
import 'onboarding_start.dart';
import 'onboarding_store.dart';

export 'onboarding_start.dart' show OnboardingExit;

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required void Function(OnboardingExit, bool, PlanChoice?) this.onFinished,
  }) : preview = false;

  const OnboardingFlow.replay({super.key}) : onFinished = null, preview = false;

  /// Full design without loading plans, authenticating or changing settings.
  const OnboardingFlow.preview({super.key}) : onFinished = null, preview = true;

  final void Function(OnboardingExit, bool, PlanChoice?)? onFinished;
  final bool preview;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _pages = PageController(keepPage: false);
  bool get _replay => widget.onFinished == null && !widget.preview;
  int get _total => _replay ? 3 : 4;
  int _index = 0;
  bool _accountOpen = false;
  int? _destination;
  bool get _moving => _destination != null;
  bool _finished = false;
  bool _registering = false;
  bool _requestedOffer = false;
  bool _checkingOffer = true;
  double _drag = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) || !_pages.hasClients) return;
    // Finish a button transition or settle a drag if the setting changes
    // while the pages are in motion. Jump after PageView updates its physics.
    final destination = _destination ?? _index;
    if (!_moving && !_pages.position.isScrollingNotifier.value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients && MediaQuery.disableAnimationsOf(context)) {
        _pages.jumpToPage(destination);
      }
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _changePage(int page) {
    if (_index == 3) FocusScope.of(context).unfocus();
    setState(() => _index = page);
    // Start the store lookup while the sample report is on screen. Skip
    // still works from either earlier page, even when prices cannot load.
    if (page < 2 || widget.onFinished == null || _requestedOffer) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _index < 2 || _finished || _requestedOffer) return;
      unawaited(_prepareOffer());
    });
  }

  // A page can be visible during a swipe before onPageChanged fires.
  // Until the first response, an empty catalogue is not a failed lookup.
  Future<void> _prepareOffer() async {
    _requestedOffer = true;
    final store = SubscriptionService.instance;
    try {
      if (!store.busy && store.plans.isEmpty) await store.loadPlans();
    } finally {
      if (mounted) setState(() => _checkingOffer = false);
    }
  }

  Future<void> _go(int page) async {
    if (_destination == page ||
        _registering ||
        !_pages.hasClients ||
        _finished ||
        page < 0 ||
        page >= _total ||
        (page == _index && !_moving)) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context) || (_index - page).abs() > 1) {
      // Skip goes straight to plans without announcing extra pages.
      _destination = null;
      _pages.jumpToPage(page);
      return;
    }
    // Back and Skip can redirect an in-flight transition. An interrupted
    // animation completes its Future too, so only clear its own destination.
    _destination = page;
    try {
      await _pages.animateToPage(
        page,
        duration: AppMotion.pageTransition,
        curve: AppMotion.easeInOut,
      );
    } finally {
      if (_destination == page) _destination = null;
    }
  }

  void _reducedMotionSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_drag.abs() < 40 && velocity.abs() < 400) return;
    final left = (_drag.abs() >= 40 ? _drag : velocity) < 0;
    final forward = left == (Directionality.of(context) == TextDirection.ltr);
    _go(_index + (forward ? 1 : -1));
  }

  void _close() {
    if (_finished || widget.onFinished != null) return;
    _finished = true;
    Navigator.of(context).pop();
  }

  void _showAccount() {
    if (_index != 3 ||
        _finished ||
        _moving ||
        _pages.position.isScrollingNotifier.value) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _accountOpen = true);
  }

  void _back() {
    if (_registering) return;
    if (_accountOpen) {
      FocusScope.of(context).unfocus();
      setState(() => _accountOpen = false);
    } else {
      _go(_index - 1);
    }
  }

  Future<void> _finish({
    SubmitRegistration? submit,
    PlanChoice? plan,
    bool notifications = false,
    bool restore = false,
  }) async {
    if (_finished ||
        _registering ||
        _moving ||
        (_index != 3 && (submit != null || restore || _index != 0)) ||
        (_pages.hasClients && _pages.position.isScrollingNotifier.value)) {
      return;
    }
    final finish = widget.onFinished;
    if (finish == null) {
      _close();
      return;
    }
    if (submit == null) {
      _finished = true;
      finish(
        restore ? OnboardingExit.restore : OnboardingExit.signIn,
        false,
        null,
      );
      return;
    }
    try {
      await submit(() {
        setState(() => _registering = true);
        finish(OnboardingExit.createAccount, notifications, plan);
      });
    } finally {
      if (_registering) {
        // Successful sign-in has consumed the selection. A failed request
        // must leave no plan intent behind for the next attempt.
        OnboardingStore.instance.endRegistration();
        if (mounted) setState(() => _registering = false);
      }
    }
  }

  Widget _actions(int page) {
    final done = _replay && page == 2;
    final label = done
        ? 'Done'
        : page == 2
        ? 'Compare plans'
        : 'Next';
    return SafeArea(
      top: false,
      child: ContentWidth(
        maxWidth: 512,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.gutterOf(context),
            AppSpace.sm,
            AppSpace.gutterOf(context),
            AppSpace.md,
          ),
          child: AyreButton(label: label, onPressed: done ? _close : () => _go(page + 1)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final handleSwipe = reduced && !_accountOpen;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlayStyleOver(t.mast.fill, Theme.of(context).brightness),
        child: Scaffold(
          backgroundColor: t.background,
          body: CallbackShortcuts(
            bindings: {
              // Leave arrow keys to the text fields on the account page.
              if (!_accountOpen) ...{
                SingleActivator(
                  rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
                ): () =>
                    _go(_index + 1),
                SingleActivator(
                  rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
                ): () =>
                    _go(_index - 1),
              },
              if (_accountOpen)
                const SingleActivator(LogicalKeyboardKey.escape): _back
              else if (widget.onFinished == null)
                const SingleActivator(LogicalKeyboardKey.escape): _close,
            },
            child: FocusScope(
              autofocus: true,
              child: Column(
                children: [
                  _Navigation(
                    page: _index,
                    total: _total,
                    pages: reduced ? null : _pages,
                    onBack: _back,
                    onSignIn: widget.onFinished == null ? null : () => _finish(),
                    onAction: _index == 3
                        ? () => _finish()
                        : _replay
                        ? _close
                        : () => _go(3),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: handleSwipe ? (_) => _drag = 0 : null,
                      onHorizontalDragUpdate: handleSwipe
                          ? (event) => _drag += event.delta.dx
                          : null,
                      onHorizontalDragEnd: handleSwipe ? _reducedMotionSwipe : null,
                      child: PageView.builder(
                        controller: _pages,
                        physics: reduced || _accountOpen
                            ? const NeverScrollableScrollPhysics()
                            : const ClampingScrollPhysics(),
                        itemCount: _total,
                        onPageChanged: _changePage,
                        itemBuilder: (context, page) => ExcludeFocus(
                          excluding: page != _index,
                          child: page == 3
                              ? OnboardingStart(
                                  preview: widget.preview,
                                  checkingOffer: !widget.preview && _checkingOffer,
                                  accountOpen: _accountOpen,
                                  onContinue: _showAccount,
                                  onRestore: () => _finish(restore: true),
                                  onBack: _back,
                                  onRegister: (submit, plan, notifications) => _finish(
                                    submit: submit,
                                    plan: plan,
                                    notifications: notifications,
                                  ),
                                )
                              : OnboardingPage(
                                  index: page,
                                  active: page == _index,
                                  footer: _actions(page),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The brand and escape controls stay still while the story moves underneath.
class _Navigation extends StatelessWidget {
  const _Navigation({
    required this.page,
    required this.total,
    required this.pages,
    required this.onBack,
    required this.onSignIn,
    required this.onAction,
  });

  final int page;
  final int total;
  final PageController? pages;
  final VoidCallback onBack;
  final VoidCallback? onSignIn;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ink = t.mast.ink;
    final action = page == 3
        ? 'Sign in'
        : total == 3
        ? 'Close'
        : onSignIn == null
        ? 'Skip'
        : 'Skip to plans';
    return Material(
      color: t.mast.fill,
      child: SafeArea(
        bottom: false,
        child: ContentWidth(
          maxWidth: 920,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.gutterOf(context),
              AppSpace.xs,
              AppSpace.gutterOf(context),
              0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: const Size.fromHeight(3),
                      painter: _StepTrack(
                        pages, page, total, t, Directionality.of(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: page == 0
                            ? onSignIn == null
                                ? const SizedBox.shrink()
                                : TextButton(
                                    key: const ValueKey('onboarding-sign-in'),
                                    onPressed: onSignIn,
                                    style: TextButton.styleFrom(
                                      foregroundColor: ink,
                                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
                                      minimumSize: const Size.square(AppSpace.minTarget),
                                    ),
                                    child: Text(
                                      'Sign in',
                                      style: AppTypo.rowLabel(t, color: ink),
                                      textAlign: TextAlign.center,
                                    ),
                                  )
                            : IconButton(
                                tooltip: 'Back',
                                onPressed: onBack,
                                style: IconButton.styleFrom(
                                  backgroundColor: t.mast.glass,
                                  minimumSize: const Size.square(AppSpace.minTarget),
                                ),
                                icon: AyreIcon(AyreGlyph.back, color: ink, size: 20),
                              ),
                      ),
                    ),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (MediaQuery.sizeOf(context).height >= 500)
                            LogoMark(
                              placement: LogoPlacement.header,
                              color: ink,
                            ),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              'Step ${page + 1} of $total',
                              textAlign: TextAlign.center,
                              style: AppTypo.hint(t, color: ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: ink,
                            overlayColor: ink,
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
                            minimumSize: const Size.square(AppSpace.minTarget),
                          ),
                          onPressed: onAction,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Keep the same tap area across chapter changes.
                              ExcludeSemantics(
                                child: Opacity(
                                  opacity: 0,
                                  child: Text(
                                    'Sign in',
                                    style: AppTypo.rowLabel(t),
                                  ),
                                ),
                              ),
                              Text(
                                action,
                                textAlign: TextAlign.center,
                                style: AppTypo.rowLabel(t, color: ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The notch follows the actual drag, including a reversal before release.
/// Only this thin strip repaints. Semantics stays on the current whole page.
class _StepTrack extends CustomPainter {
  _StepTrack(this.pages, this.page, this.total, this.t, this.direction)
      : super(repaint: pages);

  final PageController? pages;
  final int page;
  final int total;
  final AppThemeTokens t;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = AppSpace.xxs;
    final width = (size.width - gap * (total - 1)) / total;
    if (width <= 0) return;
    final controller = pages;
    final position = controller != null && controller.positions.length == 1
        ? controller.page ?? page.toDouble()
        : page.toDouble();
    final done = t.mast.ink.withValues(alpha: .88);
    final upcoming = t.mast.ink.withValues(alpha: .24);
    final paint = Paint();
    RRect segment(double index) {
      final slot = direction == TextDirection.ltr ? index : total - 1.0 - index;
      final rect = Rect.fromLTWH(slot * (width + gap), 0, width, size.height);
      return RRect.fromRectAndRadius(rect, const Radius.circular(1.5));
    }

    // The travelling segment covers the background at each handoff.
    for (var i = 0; i < total; i++) {
      if (i == position) continue;
      canvas.drawRRect(segment(i.toDouble()), paint..color = i < position ? done : upcoming);
    }
    canvas.drawRRect(segment(position), paint..color = t.notch);
  }

  @override
  bool shouldRepaint(_StepTrack old) =>
      pages != old.pages || page != old.page || total != old.total ||
      t != old.t || direction != old.direction;
}
