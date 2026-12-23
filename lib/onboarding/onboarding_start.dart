import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../legal/legal_content.dart';
import '../screens/register_screen.dart';
import '../services/subscription_models.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import 'trial_offer.dart';

enum OnboardingExit { createAccount, signIn, startTrial }

/// One account page. Going back to read a chapter keeps the form intact.
class OnboardingStart extends StatefulWidget {
  const OnboardingStart({
    super.key,
    required this.preview,
    required this.checkingOffer,
    required this.onFinish,
  });

  final bool preview;
  final bool checkingOffer;
  final void Function(OnboardingExit, SubmitRegistration) onFinish;

  @override
  State<OnboardingStart> createState() => _OnboardingStartState();
}

class _OnboardingStartState extends State<OnboardingStart>
    with AutomaticKeepAliveClientMixin {
  bool _trialSelected = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final gutter = AppSpace.gutterOf(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ContentWidth(
          maxWidth: 512,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpace.s21),
            child: widget.preview
                ? _account(context)
                : ListenableBuilder(
                    listenable: SubscriptionService.instance,
                    builder: (context, _) => _account(
                      context,
                      store: SubscriptionService.instance,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _account(BuildContext context, {SubscriptionService? store}) {
    final t = context.tokens;
    final checking = !widget.preview &&
        (widget.checkingOffer || store?.operation == SubscriptionOperation.loadingPlans);
    final offer = store == null || checking ? null : eligibleTrial(store);
    final showTrial = widget.preview || offer != null;
    final retry = !checking && store != null && !store.busy && store.plans.isEmpty
        ? store.loadPlans
        : null;
    final secondary = TextButton.styleFrom(
      foregroundColor: t.link,
      minimumSize: const Size.square(AppSpace.minTarget),
      textStyle: AppTypo.rowLabel(t),
    );

    final description = widget.preview
        ? 'Preview only. No account or trial will be created.'
        : showTrial
        ? 'Try current stock recommendations for free. Weekly reports '
            'stay free after your trial.'
        : 'Get weekly reports for free. A subscription adds current '
            'stock recommendations.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Create your account',
            style: AppTypo.pageTitle(t).copyWith(fontSize: 30),
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Text(description, style: AppTypo.body(t, color: t.foregroundMuted)),
        const SizedBox(height: AppSpace.s21),
        RegisterScreen.inline(
          preview: widget.preview,
          actions: (busy, submit) {
            void createFreeAccount() {
              _trialSelected = false;
              widget.onFinish(OnboardingExit.createAccount, submit);
            }

            void startTrial() {
              if (store != null) {
                // Don't accept a new price or a different plan on a stale tap.
                final current = eligibleTrial(store);
                if (current == null ||
                    current.selectionId != offer?.selectionId ||
                    current.offer != offer?.offer ||
                    current.billingCycles != offer?.billingCycles) {
                  return;
                }
              }
              _trialSelected = true;
              widget.onFinish(OnboardingExit.startTrial, submit);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showTrial) ...[
                  if (offer != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (offer.title.trim().isNotEmpty)
                            Text(
                              offer.title,
                              style: AppTypo.hint(t, color: t.accentInk),
                            ),
                          Text(offer.offer, style: AppTypo.sectionHeading(t)),
                          const SizedBox(height: AppSpace.xxs),
                          Text(
                            'Confirm in the store after sign-up. ${_billingTerms(offer)}',
                            style: AppTypo.hint(t),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                  ],
                  AyreButton(
                    key: ValueKey(('trial', offer?.selectionId)),
                    label: 'Start a Free Trial',
                    busy: busy && _trialSelected,
                    onPressed: busy ? null : startTrial,
                  ),
                  TextButton(
                    style: secondary,
                    onPressed: busy ? null : createFreeAccount,
                    child: Text(
                      busy && !_trialSelected
                          ? 'Creating account…'
                          : 'Create a free account instead',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ] else ...[
                  if (checking || retry != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        checking
                            ? 'Checking for a free trial…'
                            : 'Trial offers couldn’t load. You can still join for free.',
                        style: AppTypo.hint(t),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                  ],
                  AyreButton(
                    key: const ValueKey('free-account'),
                    label: 'Create a free account',
                    busy: busy,
                    onPressed: busy ? null : createFreeAccount,
                  ),
                  if (retry != null)
                    TextButton(
                      style: secondary,
                      onPressed: busy ? null : retry,
                      child: const Text('Check again'),
                    ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.sm),
        Text(kResearchDisclosure, style: AppTypo.meta(t)),
      ],
    );
  }

  String _billingTerms(SubscriptionPlan plan) {
    if (plan.billingCycles == 1) return 'This prepaid plan doesn’t renew.';
    if (plan.billingCycles != null) {
      return 'Billing ends after ${plan.billingCycles} paid periods.';
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS =>
        'Renews automatically. Cancel in Apple subscriptions at least '
            '24 hours before the trial ends to avoid a charge.',
      TargetPlatform.android =>
        'Renews automatically. Cancel in Google Play before the trial ends '
            'to avoid a charge.',
      _ => 'Renews automatically. Cancel in your store account before '
          'the trial ends to avoid a charge.',
    };
  }
}
