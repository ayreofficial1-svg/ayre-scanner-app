import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../screens/register_screen.dart';
import '../services/onboarding_store.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_logo.dart';
import 'onboarding_pages.dart';
import 'onboarding_start.dart';
import 'plan_choice.dart';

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
  bool _moving = false;
  bool _finished = false;
  bool _registering = false;
  bool _requestedOffer = false;
  bool _checkingOffer = true;
  double _drag = 0;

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
    if (_moving ||
        _registering ||
        !_pages.hasClients ||
        _finished ||
        page < 0 ||
        page >= _total ||
        page == _index) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context) || (_index - page).abs() > 1) {
      // Skip goes straight to plans without announcing extra pages.
      _pages.jumpToPage(page);
      return;
    }
    _moving = true;
    try {
      await _pages.animateToPage(
        page,
        duration: AppMotion.pageTransition,
        curve: AppMotion.easeInOut,
      );
    } finally {
      _moving = false;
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
  }) async {
    if (_finished ||
        _registering ||
        _moving ||
        _index != 3 ||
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
      finish(OnboardingExit.signIn, false, null);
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
    final label = switch (page) {
      0 => 'See an example',
      1 => 'See the weekly report',
      _ => done ? 'Finish introduction' : 'Compare plans',
    };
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
          child: AyreButton(
            label: label,
            glyph: done ? AyreGlyph.check : AyreGlyph.forward,
            onPressed: done ? _close : () => _go(page + 1),
          ),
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
                    onBack: _back,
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
    required this.onBack,
    required this.onAction,
  });

  final int page;
  final int total;
  final VoidCallback onBack;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ink = t.mast.ink;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.controlChange;
    final action = page == 3
        ? 'Sign in'
        : total == 3
        ? 'Close'
        : 'Skip';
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
                Semantics(
                  label: 'Step ${page + 1} of $total',
                  child: Row(
                    spacing: AppSpace.xxs,
                    children: [
                      for (var i = 0; i < total; i++)
                        Expanded(
                          child: AnimatedContainer(
                            curve: AppMotion.ease,
                            duration: duration,
                            height: 3,
                            decoration: BoxDecoration(
                              color: i == page
                                  ? t.notch
                                  : ink.withValues(alpha: i < page ? .88 : .24),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: page == 0
                            ? const SizedBox.shrink()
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
                    LogoMark(placement: LogoPlacement.header, color: ink),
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
                          child: Text(
                            action,
                            textAlign: TextAlign.center,
                            style: AppTypo.rowLabel(t, color: ink),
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
