import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/screens/register_screen.dart';
import 'package:ayre_scanner/features/legal/legal_content.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_service.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'onboarding_plans.dart';

enum OnboardingExit { createAccount, signIn, restore }

/// The fourth page opens on the comparison. Registration is a reversible
/// detail view of that choice, with its own scroll position and focus scope.
class OnboardingStart extends StatefulWidget {
  const OnboardingStart({
    super.key,
    required this.preview,
    required this.checkingOffer,
    required this.accountOpen,
    required this.onContinue,
    this.onRestore,
    required this.onBack,
    required this.onRegister,
  });

  final bool preview;
  final bool checkingOffer;
  final bool accountOpen;
  final VoidCallback onContinue;
  final VoidCallback? onRestore;
  final VoidCallback onBack;
  final void Function(SubmitRegistration, PlanChoice?, bool) onRegister;

  @override
  State<OnboardingStart> createState() => _OnboardingStartState();
}

class _OnboardingStartState extends State<OnboardingStart>
    with AutomaticKeepAliveClientMixin {
  final _summary = GlobalKey();
  PlanChoice? _choice; // Free until the user explicitly selects a paid offer.
  bool _visitedAccount = false;
  bool _alerts = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(OnboardingStart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountOpen) _visitedAccount = true;
  }

  void _select(PlanChoice? next) {
    if (!widget.preview) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.accountOpen || _choice != next) return;
        final anchor = _summary.currentContext;
        if (anchor == null) return;
        // Reveal just enough to read the terms and the next action together.
        // On short displays start at the terms, never jump past them.
        // The pinned Free action already sits outside the comparison list.
        final scroll = Scrollable.maybeOf(
          anchor,
          axis: Axis.vertical,
        )?.position;
        if (scroll == null) return;
        final fits = anchor.size!.height <= scroll.viewportDimension;
        scroll.ensureVisible(
          anchor.findRenderObject()!,
          alignment: fits ? 1 : 0,
          alignmentPolicy: fits
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.explicit,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.controlChange,
          curve: AppMotion.ease,
        );
      });
    }
    if (_choice == next) {
      // Re-selecting the current offer still needs a frame to reveal it.
      if (!widget.preview) WidgetsBinding.instance.scheduleFrame();
      return;
    }
    AppHaptics.selection(context);
    setState(() {
      _choice = next;
      if (next == null) _alerts = false;
    });
  }

  void _setAlerts(bool value) {
    if (_alerts == value) return;
    AppHaptics.selection(context);
    setState(() => _alerts = value);
  }

  void _register(SubmitRegistration submit, PlanChoice? choice) {
    // The store can refresh between the form's last build and the tap.
    if (_choice != choice) return;
    if (!widget.preview && choice != null) {
      final store = SubscriptionService.instance;
      if (store.busy || matchChoice(store.plans, choice) == null) {
        widget.onBack();
        return;
      }
    }
    widget.onRegister(submit, choice, choice != null && _alerts);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.preview) return _content(context, OnboardingPlans.previewPlans);
    final store = SubscriptionService.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => _content(context, store.plans, store: store),
    );
  }

  Widget _content(
    BuildContext context,
    List<SubscriptionPlan> plans, {
    SubscriptionService? store,
  }) {
    final loading = widget.checkingOffer || store?.busy == true;
    final choice = _choice;
    final selected = choice == null ? null : matchChoice(plans, choice);
    final offers = {
      for (final term in PlanTerm.values)
        term: term.from(plans, preferred: selected),
    };
    final changed =
        choice != null &&
        selected == null &&
        offers.values.any((plan) => plan != null);
    final canProceed = choice == null || (selected != null && !loading);
    final reveal =
        widget.accountOpen && !MediaQuery.disableAnimationsOf(context);
    final direction = Directionality.of(context) == TextDirection.ltr
        ? 1.0
        : -1.0;

    // Do not build any fields until Continue. Retain the draft in memory
    // when the user returns to compare terms or reread a chapter.
    return IndexedStack(
      index: widget.accountOpen ? 1 : 0,
      sizing: StackFit.expand,
      children: [
        TickerMode(
          enabled: !widget.accountOpen,
          child: ExcludeFocus(
            excluding: widget.accountOpen,
            child: OnboardingPlans(
              summaryKey: _summary,
              offers: offers,
              selected: choice?.term,
              changed: changed,
              loading: loading,
              preview: widget.preview,
              onRetry: store?.loadPlans,
              onSelected: _select,
              onContinue: canProceed ? widget.onContinue : null,
              onContinueFree: widget.onContinue,
              onRestore: widget.preview ? null : widget.onRestore,
            ),
          ),
        ),
        if (widget.accountOpen || _visitedAccount)
          TickerMode(
            enabled: widget.accountOpen,
            child: ExcludeFocus(
              excluding: !widget.accountOpen,
              // A small inset suggests the detail step without fading the
              // form or retaining two visible, interactive layers.
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 10, end: widget.accountOpen ? 0 : 10),
                curve: AppMotion.ease,
                duration: reveal ? AppMotion.controlChange : Duration.zero,
                builder: (context, dx, child) => Transform.translate(
                  offset: Offset(reveal ? direction * dx : 0, 0),
                  child: child,
                ),
                child: _account(
                  context,
                  canProceed,
                  selected,
                  loading: loading,
                  changed: changed,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _account(
    BuildContext context,
    bool canProceed,
    SubscriptionPlan? selected, {
    required bool loading,
    required bool changed,
  }) {
    final t = context.tokens;
    final choice = _choice;
    final gutter = AppSpace.gutterOf(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: t.mast.fill,
              child: ContentWidth(
                maxWidth: 512,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpace.s8, gutter, AppSpace.md),
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Create your account',
                      style: AppTypo.pageTitle(t, color: t.mast.ink).copyWith(
                        fontSize: MediaQuery.sizeOf(context).width < 360 ? 26 : 29,
                        height: 1.17,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ContentWidth(
              maxWidth: 512,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: gutter,
                  vertical: AppSpace.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s13,
                        vertical: AppSpace.s8,
                      ),
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: AppShape.field,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OverflowBar(
                            alignment: MainAxisAlignment.spaceBetween,
                            overflowAlignment: OverflowBarAlignment.start,
                            spacing: AppSpace.s8,
                            children: [
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  choice == null
                                      ? 'Free · No payment required'
                                      : loading
                                      ? 'Checking store prices…'
                                      : changed
                                      ? 'Your offer changed. Review the new terms before signing up.'
                                      : selected == null
                                      ? 'Store prices unavailable. Use Change plan to retry or join for free.'
                                      : '${choice.term.title} · ${choice.offer}',
                                  style: AppTypo.rowLabel(t),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: t.link,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(48, 48),
                                  textStyle: AppTypo.rowLabel(
                                    t,
                                  ).copyWith(decoration: TextDecoration.underline),
                                ),
                                onPressed: widget.onBack,
                                child: const Text('Change plan'),
                              ),
                            ],
                          ),
                          if (widget.preview || selected != null && canProceed) ...[
                            const SizedBox(height: AppSpace.xxs),
                            Text(
                              widget.preview
                                  ? 'Preview only. No account or purchase will be made.'
                                  : selected?.trial != null
                                  ? 'Your trial starts when you confirm in the store. '
                                        'Billing starts after the trial.'
                                  : 'You’ll review the plan and confirm separately in the store.',
                              style: AppTypo.hint(t),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.s13),
                    RegisterScreen.inline(
                      preview: widget.preview,
                      actions: (busy, submit) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (choice != null) ...[
                            MergeSemantics(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                excludeFromSemantics: true,
                                onTap: busy ? null : () => _setAlerts(!_alerts),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Get recommendation alerts when subscribed',
                                        style: AppTypo.rowLabel(t),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.sm),
                                    AyreSwitch(
                                      value: _alerts,
                                      onChanged: busy ? null : _setAlerts,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!widget.preview)
                              Text(
                                'We’ll ask for phone notification permission after you subscribe. '
                                'Manage saved alerts separately in Settings.',
                                style: AppTypo.hint(t),
                              ),
                            const SizedBox(height: AppSpace.sm),
                          ],
                          if (changed && !loading && !busy) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                'Please check the latest terms in Change plan.',
                                style: AppTypo.hint(t),
                              ),
                            ),
                            const SizedBox(height: AppSpace.sm),
                          ],
                          AyreButton(
                            label: widget.preview
                                ? 'Close preview'
                                : choice == null
                                ? 'Create free account'
                                : 'Create account and review plan',
                            busy: busy,
                            onPressed: busy || !canProceed
                                ? null
                                : () => _register(submit, choice),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Text(kResearchDisclosure, style: AppTypo.meta(t)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
