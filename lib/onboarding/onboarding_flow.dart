import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/onboarding_progress.dart';
import '../widgets/responsive.dart';
import 'onboarding_pages.dart';
import 'onboarding_start.dart';

export 'onboarding_start.dart' show OnboardingExit;

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required void Function(OnboardingExit, bool) this.onFinished,
  }) : preview = false;

  const OnboardingFlow.replay({super.key}) : onFinished = null, preview = false;

  /// The Help preview shows the full design even on a device without a store.
  /// It cannot load plans, start authentication or change first-run settings.
  const OnboardingFlow.preview({super.key}) : onFinished = null, preview = true;

  final void Function(OnboardingExit exit, bool notificationsIntent)? onFinished;
  final bool preview;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _pages = PageController(keepPage: false);
  bool get _replay => widget.onFinished == null && !widget.preview;
  int get _total => _replay ? 3 : 4;
  int _index = 0;
  bool _notifications = false;
  bool _moving = false;
  bool _finished = false;
  double _drag = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _changePage(int page) {
    setState(() => _index = page);
    if (page == 3 && widget.onFinished != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _index != 3) return;
        final store = SubscriptionService.instance;
        if (!store.busy && store.plans.isEmpty) unawaited(store.loadPlans());
      });
    }
  }

  Future<void> _go(int page) async {
    if (_moving ||
        !_pages.hasClients ||
        _finished ||
        page < 0 ||
        page >= _total ||
        page == _index) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context) || (_index - page).abs() > 1) {
      // Skip goes straight to the comparison without announcing extra pages.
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

  void _finish(OnboardingExit exit) {
    if (_finished || _moving || _index != 3 ||
        (_pages.hasClients && _pages.position.isScrollingNotifier.value)) {
      return;
    }
    _finished = true;
    final finish = widget.onFinished;
    if (finish == null) {
      Navigator.of(context).pop();
    } else {
      finish(exit, _notifications);
    }
  }

  void _skip() {
    if (_moving || _finished) return;
    if (_replay) {
      _finished = true;
      Navigator.of(context).pop();
    } else {
      _go(3);
    }
  }

  void _next() {
    if (_replay && _index == 2) {
      _skip();
    } else {
      _go(_index + 1);
    }
  }

  void _reducedMotionSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_drag.abs() < 40 && velocity.abs() < 400) return;
    final left = (_drag.abs() >= 40 ? _drag : velocity) < 0;
    final forward = left == (Directionality.of(context) == TextDirection.ltr);
    _go(_index + (forward ? 1 : -1));
  }

  Widget _actions(int page) => page == 3
      ? OnboardingStart(
          preview: widget.preview,
          onFinish: _finish,
        )
      : _StoryActions(
          page: page,
          total: _total,
          onNext: _next,
        );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _go(_index - 1);
      },
      child: Scaffold(
        backgroundColor: t.background,
        body: CallbackShortcuts(
          bindings: {
            SingleActivator(rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight):
                () => _go(_index + 1),
            SingleActivator(rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft):
                () => _go(_index - 1),
            if (widget.onFinished == null)
              const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(),
          },
          child: FocusScope(
            autofocus: true,
            child: LayoutBuilder(
              builder: (context, viewport) {
                // Keep a single reading order and scroll area when a fixed
                // footer would leave too little room for the introduction.
                final inline = viewport.maxHeight < 620 ||
                    MediaQuery.textScalerOf(context).scale(15) > 21;
                return Column(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: reduced ? (_) => _drag = 0 : null,
                        onHorizontalDragUpdate: reduced
                            ? (event) => _drag += event.delta.dx
                            : null,
                        onHorizontalDragEnd: reduced ? _reducedMotionSwipe : null,
                        child: PageView.builder(
                          controller: _pages,
                          physics: reduced
                              ? const NeverScrollableScrollPhysics()
                              : const ClampingScrollPhysics(),
                          itemCount: _total,
                          onPageChanged: _changePage,
                          itemBuilder: (context, page) => OnboardingPage(
                            index: page,
                            total: _total,
                            active: page == _index,
                            notifications: _notifications,
                            onNotificationsChanged: (value) {
                              setState(() => _notifications = value);
                            },
                            onBack: () => _go(page - 1),
                            onSkip: _skip,
                            onSignIn: () => _finish(OnboardingExit.signIn),
                            footer: inline ? _actions(page) : null,
                          ),
                        ),
                      ),
                    ),
                    if (!inline)
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: viewport.maxHeight * .48),
                        child: SingleChildScrollView(
                          primary: false,
                          child: reduced
                              ? _actions(_index)
                              : AnimatedSize(
                                  duration: AppMotion.expand,
                                  curve: AppMotion.easeInOut,
                                  alignment: Alignment.bottomCenter,
                                  child: _actions(_index),
                                ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StoryActions extends StatelessWidget {
  const _StoryActions({
    required this.page,
    required this.total,
    required this.onNext,
  });

  final int page;
  final int total;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final done = page == total - 1;
    final label = done ? 'Done' : page == 2 ? 'Get started' : 'Next';
    final progress = OnboardingProgress(page: page, total: total);
    return SafeArea(
      top: false,
      child: ContentWidth(
        maxWidth: 512,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpace.gutterOf(context),
            vertical: AppSpace.md,
          ),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final step = '${page + 1} of $total';
              final stepWidth = singleLineTextWidth(context, step, AppTypo.meta(t));
              final indicatorWidth = stepWidth > progress.width ? stepWidth : progress.width;
              final labelWidth = singleLineTextWidth(context, label, AppTypo.button(t));
              // Account for the button's padding, outline and leading glyph.
              final buttonWidth = 2 * AppSpace.s21 + 2 + labelWidth + AppSpace.sm + 18;
              final stack = bounds.maxWidth < indicatorWidth + AppSpace.s26 + buttonWidth;
              final button = AyreButton(
                label: label,
                glyph: done ? AyreGlyph.check : AyreGlyph.forward,
                onPressed: onNext,
              );
              final indicator = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: AyreText(step, style: AppTypo.meta(t)),
                  ),
                  const SizedBox(height: AppSpace.s8),
                  FittedBox(fit: BoxFit.scaleDown, child: progress),
                ],
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [indicator, const SizedBox(height: AppSpace.md), button],
                );
              }
              return Row(
                children: [
                  indicator,
                  const SizedBox(width: AppSpace.s26),
                  Expanded(child: button),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
