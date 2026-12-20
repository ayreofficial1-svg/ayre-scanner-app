import 'dart:async';

import 'package:flutter/material.dart';

import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/onboarding_progress.dart';
import '../widgets/responsive.dart';
import 'onboarding_pages.dart';

enum OnboardingExit { createAccount, signIn }

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required void Function(OnboardingExit, bool) onFinished,
  }) : onFinished = onFinished;

  const OnboardingFlow.replay({super.key}) : onFinished = null;

  final void Function(OnboardingExit exit, bool notificationsIntent)? onFinished;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow>
    with SingleTickerProviderStateMixin {
  final _pages = PageController(keepPage: false);
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.entranceStagger * 3 + AppMotion.rangeDraw,
  );

  bool get _replay => widget.onFinished == null;
  int get _total => _replay ? 3 : 4;
  bool _started = false;
  bool _notifications = false;
  int _index = 0;
  double _drag = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else if (!_started) {
      _reveal.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _pages.dispose();
    _reveal.dispose();
    super.dispose();
  }

  void _changePage(int page) {
    setState(() => _index = page);
    if (page == 3) {
      final store = SubscriptionService.instance;
      if (store.plans.isEmpty) unawaited(store.loadPlans());
    }
  }

  void _go(int page) {
    if (!_pages.hasClients || page < 0 || page >= _total) return;
    if (MediaQuery.disableAnimationsOf(context) || (_index - page).abs() > 1) {
      // Skip never announces the intervening pages.
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: AppMotion.pageTransition,
        curve: AppMotion.easeInOut,
      );
    }
  }

  void _swipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_drag.abs() < 40 && velocity.abs() < 400) return;
    final left = (_drag.abs() >= 40 ? _drag : velocity) < 0;
    final forward = left == (Directionality.of(context) == TextDirection.ltr);
    _go(_index + (forward ? 1 : -1));
  }

  void _closeReplay() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _go(_index - 1);
      },
      child: Scaffold(
        backgroundColor: t.background,
        body: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // A committed swipe has the same duration as Continue. With
                  // reduced motion both switch pages without any sliding.
                  onHorizontalDragStart: (_) => _drag = 0,
                  onHorizontalDragUpdate: (event) => _drag += event.delta.dx,
                  onHorizontalDragEnd: _swipe,
                  child: PageView.builder(
                    controller: _pages,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: _changePage,
                    itemCount: _total,
                    itemBuilder: (context, page) => OnboardingPage(
                      index: page,
                      total: _total,
                      controller: _pages,
                      reveal: _reveal,
                      notifications: _notifications,
                      onNotificationsChanged: (value) {
                        setState(() => _notifications = value);
                      },
                      onBack: () => _go(page - 1),
                      onSkip: _replay ? _closeReplay : () => _go(3),
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                // Leave room for scrollable copy even in short landscape
                // windows when both app and system text sizes are enlarged.
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * .7,
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
                    child: ContentWidth(
                      maxWidth: 480,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpace.gutterOf(context),
                        ),
                        child: _bottomBar(context),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final t = context.tokens;
    final progress = OnboardingProgress(page: _index, total: _total);
    if (_index == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(alignment: AlignmentDirectional.centerStart, child: progress),
          const SizedBox(height: AppSpace.s13),
          AyreButton(
            label: 'Create account',
            onPressed: () => widget.onFinished!(
              OnboardingExit.createAccount,
              _notifications,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: t.accentInk,
              minimumSize: const Size.square(AppSpace.minTarget),
            ),
            onPressed: () => widget.onFinished!(
              OnboardingExit.signIn,
              _notifications,
            ),
            child: const Text(
              'I already have an account',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }
    final done = _replay && _index == _total - 1;
    final label = done ? 'Done' : 'Continue';
    final button = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 144),
      child: AyreButton(
        label: label,
        expand: false,
        onPressed: done ? _closeReplay : () => _go(_index + 1),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth =
            singleLineTextWidth(context, label, AppTypo.button(t)) +
            2 * AppSpace.s21 +
            2;
        final space = constraints.maxWidth - progress.width - AppSpace.s13;
        if (space < 144 || space < buttonWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              progress,
              const SizedBox(height: AppSpace.s8),
              Align(alignment: AlignmentDirectional.centerEnd, child: button),
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [progress, button],
        );
      },
    );
  }
}
